#!/usr/bin/env bash
# Release a commit of the default branch, with the version its pull request's label asks for.
#
# Usage: scripts/release.sh <commit-sha>
#
# The release workflow runs this script after every merge. It refuses to run anywhere else,
# because releases are never made by hand. To try it out, put a stub `gh` first on PATH, run it
# in a clone of a scratch repository, and set GITHUB_ACTIONS=true and GITHUB_REPOSITORY.
#
# It releases every merge after the highest vX.Y.Z tag, oldest first, up to and including the
# given commit. Normally that is the one commit. A merge whose own run failed, was cancelled or
# comes later is thus released here, in order, and its own run then finds its tag and does nothing.
# With no vX.Y.Z tag yet, only the given commit is released, counting up from v0.0.0.
#
# For each commit:
#   - It finds the merged pull request. GitHub can take a moment to link the two, so it tries 5
#     times, over about 30 seconds.
#   - A pull request opened by Dependabot creates no release.
#   - Any other must have exactly one of release:major, release:minor and release:patch.
#   - It creates the tag, then the GitHub release with generated notes. Creating a tag that exists
#     fails, so two runs can never take the same version. A tag left without its release by a run
#     that broke off gets the release.
#
# Exit codes:
#   0  Every commit is released or needs no release.
#   1  A commit could not be released, or a lookup failed. Nothing after that commit was released.
#      Fix the cause, such as the label on the merged pull request, and re-run the workflow run.
#
# Requires git, a full clone whose `origin` can be read, and the GitHub CLI (`gh`), authenticated.

set -uo pipefail

die() {
  echo "::error::$*" >&2
  exit 1
}

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <commit-sha>" >&2
  exit 1
fi
[ "${GITHUB_ACTIONS:-}" = "true" ] || die "releases are made by the release workflow, never by hand"
[ -n "${GITHUB_REPOSITORY:-}" ] || die "GITHUB_REPOSITORY is not set"

API="repos/$GITHUB_REPOSITORY"
TARGET=$(git rev-parse --verify --quiet "$1^{commit}") || die "commit $1 not found"

# Reads tag names on stdin and prints the plain vX.Y.Z ones, lowest version first.
plain_versions() {
  { grep -E '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' || [ "$?" -eq 1 ]; } \
    | sort -t. -k1.2,1n -k2,2n -k3,3n
}

# Fetch the tags and set HIGHEST to the highest version, or to nothing when there is none.
fetch_tags() {
  git fetch --quiet --force --tags origin || die "could not fetch the tags"
  HIGHEST=$(git tag --list | plain_versions | tail -n 1) || die "could not list the tags"
}

# Set TAG to the version tag on commit $1, or to nothing when it has none.
find_tag() {
  TAG=$(git tag --points-at "$1" | plain_versions | tail -n 1) || die "could not list the tags on $1"
}

# Succeed when commit $1 is in the history of commit $2.
is_ancestor() {
  git merge-base --is-ancestor "$1" "$2"
  case $? in
    0) return 0 ;;
    1) return 1 ;;
    *) die "could not compare $1 with $2" ;;
  esac
}

# Succeed when tag $1 has a release. A lookup that fails for another reason than 404 is fatal.
has_release() {
  err=$(gh api "$API/releases/tags/$1" --silent 2>&1) && return 0
  case $err in
    *"HTTP 404"*) return 1 ;;
    *) die "could not look up the release $1: $err" ;;
  esac
}

# Create the release of tag $1, unless it exists. HIGHEST must be current.
# The request names no target_commitish. The tag exists, so it would be unused, and GitHub refuses
# the workflow's token when that commit's workflow files differ from the default branch's.
ensure_release() {
  if has_release "$1"; then
    echo "$1 is already released."
    return 0
  fi
  latest=false
  [ "$1" = "$HIGHEST" ] && latest=true
  commit=$(git rev-parse --verify "$1^{commit}") || die "could not read the tag $1"
  if err=$(gh api "$API/releases" --method POST --silent -f tag_name="$1" -f name="$1" \
    -F generate_release_notes=true -f make_latest="$latest" 2>&1); then
    echo "Released $1 on $commit."
  elif has_release "$1"; then
    echo "$1 was released by another run."
  else
    die "could not create the release $1 (its tag exists; re-run to complete it): $err"
  fi
}

# Set PR to the pull request whose merge made commit $1.
find_pr() {
  delay=2
  for try in 1 2 3 4 5; do
    problem="no merged pull request found"
    if PR=$(gh api "$API/commits/$1/pulls?per_page=100" \
      --jq ".[] | select(.merged_at != null and .merge_commit_sha == \"$1\") | .number"); then
      case $PR in
        '') ;;
        *[!0-9]*) die "more than one merged pull request found for $1" ;;
        *) return 0 ;;
      esac
    else
      problem="could not look up the pull request"
    fi
    [ "$try" -eq 5 ] && break
    echo "$problem for $1, trying again in $delay seconds" >&2
    sleep "$delay"
    delay=$(( delay * 2 ))
  done
  die "$problem for $1; nothing was released for it"
}

# Set BUMP to the part of the version that commit $1 raises, or to "none" for Dependabot.
find_bump() {
  find_pr "$1"
  # shellcheck disable=SC2016  # The $ names are jq variables, not shell ones.
  facts=$(gh api "$API/pulls/$PR" --jq '
    [.labels[].name | select(IN("release:major", "release:minor", "release:patch"))] as $labels
    | "\(.user.login) \($labels | length) \($labels | join(" "))"') || die "could not read pull request #$PR"
  read -r author count labels <<<"$facts"
  if [ "$author" = "dependabot[bot]" ]; then
    BUMP=none
    echo "Dependabot opened #$PR, so $1 creates no release."
  elif [ "$count" = "1" ]; then
    BUMP=${labels#release:}
  else
    die "#$PR must have exactly one release label and has ${labels:-none}; nothing was released for $1. Correct the label, then re-run this workflow run"
  fi
}

# Set NEXT to the version after HIGHEST for BUMP.
next_version() {
  IFS=. read -r major minor patch <<<"${HIGHEST:-v0.0.0}"
  major=${major#v}
  case $BUMP in
    major) NEXT="v$(( major + 1 )).0.0" ;;
    minor) NEXT="v$major.$(( minor + 1 )).0" ;;
    patch) NEXT="v$major.$minor.$(( patch + 1 ))" ;;
    *) die "unknown release label '$BUMP'" ;;
  esac
}

release_commit() {
  find_bump "$1"
  [ "$BUMP" = "none" ] && return 0
  for try in 1 2 3; do
    fetch_tags
    find_tag "$1"
    if [ -n "$TAG" ]; then
      ensure_release "$TAG"
      return 0
    fi
    if [ -n "$HIGHEST" ] && ! is_ancestor "$HIGHEST" "$1"; then
      die "$1 has no release, and $HIGHEST is not an earlier commit"
    fi
    next_version
    if err=$(gh api "$API/git/refs" --method POST --silent -f ref="refs/tags/$NEXT" -f sha="$1" 2>&1); then
      fetch_tags
      ensure_release "$NEXT"
      return 0
    fi
    echo "could not create the tag $NEXT: $err" >&2
    [ "$try" -lt 3 ] && sleep 2
  done
  die "could not create the tag $NEXT for $1; nothing was released for it"
}

fetch_tags
find_tag "$TARGET"
if [ -n "$TAG" ]; then
  ensure_release "$TAG"
  exit 0
fi

COMMITS=$TARGET
if [ -n "$HIGHEST" ]; then
  if is_ancestor "$HIGHEST" "$TARGET"; then
    ensure_release "$HIGHEST"
    COMMITS=$(git rev-list --reverse --first-parent "$HIGHEST..$TARGET") || die "could not list the commits after $HIGHEST"
  elif is_ancestor "$TARGET" "$HIGHEST"; then
    # Only Dependabot's commits are passed over, and those before the first release.
    find_bump "$TARGET"
    [ "$BUMP" = "none" ] && exit 0
    die "$TARGET has no release of its own, but $HIGHEST already contains it"
  else
    die "$HIGHEST is not in the history of $TARGET"
  fi
fi

for commit_sha in $COMMITS; do
  release_commit "$commit_sha"
done
