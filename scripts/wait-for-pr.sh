#!/usr/bin/env bash
# Wait for a condition on a pull request, polling GitHub with exponential backoff.
#
# Usage: scripts/wait-for-pr.sh <pr-number> <mode> [timeout-seconds]
#
# Modes:
#   coderabbit  Wait until CodeRabbit has posted a comment or review on the PR. Its notice that
#               it skipped the PR, such as "Draft PR not reviewed", does not count: CodeRabbit
#               edits that comment when it starts a review. Prints "rate-limited" when a comment
#               is CodeRabbit's rate-limit notice and it has submitted no review, otherwise
#               "reviewing". Default timeout: 1800 seconds.
#   checks      Wait until no check is pending. Prints "pass", or "fail" and the names
#               of the failing checks. A skipped check counts as passed, except release-label
#               on a PR that is not a draft: that skip is left over from the draft, and the
#               check has yet to run, so it counts as pending. Default timeout: 3600 seconds.
#   answered    Wait until every review thread that CodeRabbit opened is answered: the
#               thread is resolved, or its last comment is by CodeRabbit, or its last
#               comment has a reaction by CodeRabbit. Prints "answered" and the counts.
#               Run it after replying to the threads. Default timeout: 3600 seconds.
#   approved    Wait until CodeRabbit's latest approving or change-requesting review on the PR
#               is APPROVED. A plain comment review from CodeRabbit does not change that.
#               Prints "approved". Use it after posting `@coderabbitai approve`.
#               Default timeout: 3600 seconds.
#   ready       Wait until the PR passes the merge gate: no unresolved review threads,
#               review decision not CHANGES_REQUESTED, all checks passing, as in the checks
#               mode, and merge state CLEAN. Prints "ready". Default timeout: 3600 seconds.
#
# Polling starts at 5 seconds, doubles after each poll and stops growing at 60 seconds.
# A short status line is printed to stderr on every poll; the result goes to stdout.
# Run it in the background so that other work can continue while it waits.
#
# A failed lookup is retried on the next poll. After 3 failed lookups in a row the script
# prints the error and exits 1. A successful lookup resets the count.
#
# The poller does not paginate. It reads the first 100 comments, reviews and
# review threads of the PR, and the first 50 reactions on the last comment of a thread. If a
# list that the mode depends on has more, it prints
# "error: PR #N has more than 100 <items>; the poller does not paginate" to stderr
# (50 for reactions) and exits 1.
#
# Exit codes:
#   0  The awaited condition was met (checks: all pass, or are skipped as described above).
#   1  A check failed or was cancelled (checks, ready); or the usage, the PR or the lookups
#      were invalid; or a list was too long to read.
#   2  The timeout elapsed first. Prints "timeout". If the most recent lookup had failed, it
#      prints that error and exits 1 instead, so a failing lookup is never read as a result.
#   3  The branch is behind master (ready). Prints "behind". Rebase it; waiting cannot fix it.
#
# Requires only the GitHub CLI (`gh`), authenticated, plus POSIX utilities.

set -u

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "usage: $0 <pr-number> <coderabbit|checks|answered|approved|ready> [timeout-seconds]" >&2
  exit 1
fi

PR=$1
MODE=$2
case $PR in
  '' | *[!0-9]*) echo "error: PR number must be numeric" >&2; exit 1 ;;
esac
case $MODE in
  coderabbit) DEFAULT_TIMEOUT=1800 ;;
  checks | answered | approved | ready) DEFAULT_TIMEOUT=3600 ;;
  *) echo "error: unknown mode '$MODE'" >&2; exit 1 ;;
esac
TIMEOUT=${3:-$DEFAULT_TIMEOUT}
case $TIMEOUT in
  '' | *[!0-9]*) echo "error: timeout must be a number of seconds" >&2; exit 1 ;;
esac
# Force base 10, so that a value such as 010 is not read as octal.
TIMEOUT=$((10#$TIMEOUT))

NWO=$(gh repo view --json nameWithOwner --jq .nameWithOwner) || exit 1
OWNER=${NWO%%/*}
REPO=${NWO#*/}

if ! gh pr view "$PR" --repo "$NWO" --json number >/dev/null 2>&1; then
  echo "error: PR #$PR not found in $NWO" >&2
  exit 1
fi

# shellcheck disable=SC2016  # The $ names are GraphQL and jq variables, not shell ones.
# One query serves every mode. The page sizes keep the query under GitHub's node limit.
QUERY='query($owner:String!,$repo:String!,$pr:Int!){
  repository(owner:$owner,name:$repo){
    pullRequest(number:$pr){
      reviewDecision
      mergeStateStatus
      comments(first:100){pageInfo{hasNextPage} nodes{author{login} body}}
      reviews(first:100){pageInfo{hasNextPage} nodes{author{login} body state}}
      reviewThreads(first:100){
        pageInfo{hasNextPage}
        nodes{
          isResolved
          opener:comments(first:1){nodes{author{login}}}
          latest:comments(last:1){nodes{author{login} reactions(first:50){pageInfo{hasNextPage} nodes{user{login}}}}}
        }
      }
    }
  }
}'

# Every result starts with four flags: whether the comments, the reviews and the review
# threads have more than one page, and whether the reactions on the last comment
# of any unanswered thread do. The mode's own jq expression follows them.
FLAGS_JQ='"\(.comments.pageInfo.hasNextPage) \(.reviews.pageInfo.hasNextPage) \(.reviewThreads.pageInfo.hasNextPage) \([.reviewThreads.nodes[] | select(.isResolved | not) | select(.latest.nodes[0].author.login != "coderabbitai") | .latest.nodes[0].reactions.pageInfo.hasNextPage] | any) "'

# Prints "<number of CodeRabbit comments and reviews, without skip notices> <1 if rate-limited, else 0>".
# CodeRabbit starts each notice with an HTML comment on a line of its own that names its kind.
# Matching the whole line keeps a comment that only mentions a rate limit from counting as a
# notice. The fallback, for a notice without that line, is the notice's quoted heading in a
# comment that holds no walkthrough. A submitted review always outweighs a notice.
# shellcheck disable=SC2016
CODERABBIT_JQ='
  def marked($kind): test("(^|\n)<!-- This is an auto-generated comment: " + $kind + " by coderabbit\\.ai -->");
  def limited: marked("rate limited")
    or (test("(^|\n)> #+ [^a-z\n]*(rate limit|review limit reached)"; "i") and (contains("<!-- walkthrough_start -->") | not));
  [.reviews.nodes[] | select(.author.login == "coderabbitai")] as $reviews
  | [.comments.nodes[] | select(.author.login == "coderabbitai") | (.body // "") | select(marked("skip review") | not)] as $comments
  | "\(($reviews | length) + ($comments | length)) \(if ($reviews | length) == 0 and any($comments[]; limited) then 1 else 0 end)"'

# Prints "<CodeRabbit threads> <threads not yet answered>".
# GitHub names CodeRabbit "coderabbitai" as an author but "coderabbitai[bot]" on a reaction.
# shellcheck disable=SC2016
ANSWERED_JQ='
  [.reviewThreads.nodes[] | select(.opener.nodes[0].author.login == "coderabbitai")] as $mine
  | [$mine[] | select(.isResolved | not)
      | select((.latest.nodes[0].author.login == "coderabbitai") | not)
      | select(([.latest.nodes[0].reactions.nodes[] | select(.user.login == "coderabbitai" or .user.login == "coderabbitai[bot]")] | length) == 0)] as $open
  | "\($mine | length) \($open | length)"'

# Prints the state of CodeRabbit's latest approving or change-requesting review, or NONE.
# A plain comment review does not change the approval, so it is skipped.
APPROVED_JQ='([.reviews.nodes[] | select(.author.login == "coderabbitai" and .state != "COMMENTED") | .state] | last // "NONE")'

# Prints "<unresolved threads> <review decision> <merge state>".
GATE_JQ='"\([.reviewThreads.nodes[] | select(.isResolved | not)] | length) \(.reviewDecision // "NONE") \(.mergeStateStatus)"'

# The fetch functions set RAW (the mode's values) or CHK and return 1 when the lookup failed.

# Fetch the pull request data. $1 is the jq expression for the mode's values.
fetch_pr() {
  out=$(gh api graphql -f query="$QUERY" -f owner="$OWNER" -f repo="$REPO" -F pr="$PR" \
    --jq ".data.repository.pullRequest | $FLAGS_JQ + ($1)" 2>/dev/null) || return 1
  case $out in
    "true "* | "false "*) ;;
    *) return 1 ;;
  esac
  FLAG_COMMENTS=${out%% *}
  out=${out#* }
  FLAG_REVIEWS=${out%% *}
  out=${out#* }
  FLAG_THREADS=${out%% *}
  out=${out#* }
  FLAG_REACTIONS=${out%% *}
  RAW=${out#* }
  return 0
}

# Exit 1 when a list that the mode depends on is truncated. Arguments: items to check.
require_complete() {
  for item in "$@"; do
    case $item in
      comments) flag=$FLAG_COMMENTS ;;
      reviews) flag=$FLAG_REVIEWS ;;
      reactions) flag=$FLAG_REACTIONS; item="reactions on a comment" ;;
      *) flag=$FLAG_THREADS; item="review threads" ;;
    esac
    limit=100
    [ "$item" = "reactions on a comment" ] && limit=50
    if [ "$flag" = "true" ]; then
      echo "error: PR #$PR has more than $limit $item; the poller does not paginate" >&2
      exit 1
    fi
  done
}

# Fetch the check state into CHK: "<pending count> <fail count> <names of failing checks>".
# `gh pr checks` exits 8 while checks are pending, so valid output counts as success.
# The release label workflow skips drafts, so its skipped check is pending once the PR is ready.
fetch_checks() {
  draft=$(gh pr view "$PR" --repo "$NWO" --json isDraft --jq .isDraft 2>/dev/null) || return 1
  out=$(gh pr checks "$PR" --repo "$NWO" --json name,bucket --jq '
    map(if .name == "release-label" and .bucket == "skipping" and ('"$draft"' | not) then .bucket = "pending" else . end)
    | "\([.[] | select(.bucket == "pending")] | length) \([.[] | select(.bucket == "fail" or .bucket == "cancel")] | length) \([.[] | select(.bucket == "fail" or .bucket == "cancel") | .name] | join(","))"' 2>&1)
  first=${out%% *}
  case $first in
    '' | *[!0-9]*)
      case $out in
        *"no checks reported"*) CHK="1 0 "; return 0 ;;
      esac
      return 1
      ;;
  esac
  CHK=$out
  return 0
}

DELAY=5
START=$SECONDS
FAILS=0
LAST_FAILED=0

log() {
  echo "[$(( SECONDS - START ))s] PR #$PR $MODE: $*" >&2
}

# Record the outcome of a poll's lookups. Exit 1 after 3 failures in a row.
lookup_ok() { FAILS=0; LAST_FAILED=0; }
lookup_failed() {
  FAILS=$(( FAILS + 1 ))
  LAST_FAILED=1
  log "lookup failed ($FAILS of 3)"
  if [ "$FAILS" -ge 3 ]; then
    echo "error: 3 lookups of PR #$PR failed in a row" >&2
    exit 1
  fi
}

# Sleep for the current delay (at most the time left), then grow the delay up to 60 seconds.
# Returns 1 when the timeout has elapsed.
wait_next() {
  left=$(( TIMEOUT - (SECONDS - START) ))
  if [ "$left" -le 0 ]; then
    if [ "$LAST_FAILED" = "1" ]; then
      echo "error: the timeout elapsed and the last lookup of PR #$PR had failed" >&2
      exit 1
    fi
    echo "timeout"
    return 1
  fi
  nap=$DELAY
  [ "$nap" -gt "$left" ] && nap=$left
  sleep "$nap"
  DELAY=$(( DELAY * 2 ))
  [ "$DELAY" -gt 60 ] && DELAY=60
  return 0
}

case $MODE in
  coderabbit)
    while :; do
      if fetch_pr "$CODERABBIT_JQ"; then
        lookup_ok
        require_complete comments reviews
        if [ "${RAW%% *}" -gt 0 ]; then
          if [ "${RAW#* }" = "1" ]; then
            echo "rate-limited"
          else
            echo "reviewing"
          fi
          exit 0
        fi
        log "no CodeRabbit comment yet, other than a skip notice"
      else
        lookup_failed
      fi
      wait_next || exit 2
    done
    ;;
  checks)
    while :; do
      if fetch_checks; then
        lookup_ok
        if [ "${CHK%% *}" = "0" ]; then
          rest=${CHK#* }
          if [ "${rest%% *}" != "0" ]; then
            echo "fail"
            echo "${rest#* }"
            exit 1
          fi
          echo "pass"
          exit 0
        fi
        log "checks pending"
      else
        lookup_failed
      fi
      wait_next || exit 2
    done
    ;;
  answered)
    while :; do
      if fetch_pr "$ANSWERED_JQ"; then
        lookup_ok
        require_complete threads reactions
        total=${RAW%% *}
        open=${RAW#* }
        if [ "$open" = "0" ]; then
          echo "answered"
          echo "coderabbit-threads=$total unanswered=0"
          exit 0
        fi
        log "coderabbit-threads=$total unanswered=$open"
      else
        lookup_failed
      fi
      wait_next || exit 2
    done
    ;;
  approved)
    while :; do
      if fetch_pr "$APPROVED_JQ"; then
        lookup_ok
        require_complete reviews
        if [ "$RAW" = "APPROVED" ]; then
          echo "approved"
          exit 0
        fi
        log "CodeRabbit's latest approval state: $RAW"
      else
        lookup_failed
      fi
      wait_next || exit 2
    done
    ;;
  ready)
    while :; do
      if fetch_pr "$GATE_JQ" && fetch_checks; then
        lookup_ok
        require_complete threads
        threads=${RAW%% *}
        rest=${RAW#* }
        decision=${rest%% *}
        merge_state=${rest#* }
        pending=${CHK%% *}
        crest=${CHK#* }
        fails=${crest%% *}
        if [ "$merge_state" = "BEHIND" ]; then
          echo "behind"
          exit 3
        fi
        if [ "$fails" != "0" ]; then
          echo "fail"
          echo "${crest#* }"
          exit 1
        fi
        if [ "$threads" = "0" ] && [ "$decision" != "CHANGES_REQUESTED" ] \
          && [ "$pending" = "0" ] && [ "$merge_state" = "CLEAN" ]; then
          echo "ready"
          exit 0
        fi
        log "unresolved-threads=$threads review-decision=$decision pending-checks=$pending merge-state=$merge_state"
      else
        lookup_failed
      fi
      wait_next || exit 2
    done
    ;;
esac
