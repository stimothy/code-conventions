#!/bin/sh
# test-build-seed.sh: test of scripts/build-seed.sh and its --check mode.
#
# Usage: scripts/test-build-seed.sh
#
# It copies the generator of this repository into throwaway folders, each with
# small made-up conventions, a scope list and a pointer rule of its own, all
# under one folder from mktemp -d, with HOME set to a folder under it for the
# whole run, and removes that folder at the end. It never touches the
# repository's own conventions or seed.
#
# The generator runs under the shell named by BUILD_SEED_TEST_SHELL (default
# sh), so `BUILD_SEED_TEST_SHELL=dash dash scripts/test-build-seed.sh` runs both
# the test and the generator under dash.
#
# Exit status: 0 when every case passes, 1 otherwise.

set -u

LC_ALL=C
export LC_ALL
unset CDPATH GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR \
  GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE GIT_PREFIX

SH=${BUILD_SEED_TEST_SHELL:-sh}
REPO=$(cd -P -- "$(dirname -- "$0")/.." && pwd -P) || exit 1
GENERATOR=$REPO/scripts/build-seed.sh
RULES=seed/rules/code-conventions

TMP=$(mktemp -d "${TMPDIR:-/tmp}/build-seed-test.XXXXXX") || exit 1
TMP=$(cd -P -- "$TMP" && pwd -P) || exit 1
trap 'rm -rf "$TMP"' EXIT
trap 'exit 1' HUP INT TERM

mkdir "$TMP/home" "$TMP/xdg"
HOME=$TMP/home
XDG_CONFIG_HOME=$TMP/xdg
GIT_CONFIG_NOSYSTEM=1
GIT_AUTHOR_NAME="test"
GIT_AUTHOR_EMAIL=test@example.invalid
GIT_COMMITTER_NAME="test"
GIT_COMMITTER_EMAIL=test@example.invalid
export HOME XDG_CONFIG_HOME GIT_CONFIG_NOSYSTEM GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL \
  GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL

PASSED=0
FAILED=0
OUT=$TMP/out
RC=0

pass() {
  PASSED=$((PASSED + 1))
  echo "PASS: $*"
}

fail() {
  FAILED=$((FAILED + 1))
  echo "FAIL: $*"
  if [ -f "$OUT" ]; then
    echo "  generator exit status $RC; its output was:"
    sed 's/^/  | /' "$OUT"
  fi
}

# check DESCRIPTION COMMAND...: pass when COMMAND succeeds.
check() {
  _desc=$1
  shift
  if "$@"; then pass "$_desc"; else fail "$_desc"; fi
}

out_has() { grep -F -q -- "$1" "$OUT"; }
rc_is() { [ "$RC" -eq "$1" ]; }

# run DIR ARGS...: run the generator copied into DIR.
run() {
  _dir=$1
  shift
  (cd "$_dir" && "$SH" scripts/build-seed.sh "$@") </dev/null >"$OUT" 2>&1
  RC=$?
}

# fails_with DIR TEXT...: run --check in DIR, and succeed when it fails with
# exit status 1 and its output holds every TEXT.
fails_with() {
  _dir=$1
  shift
  run "$_dir" --check
  rc_is 1 || return 1
  for _t in "$@"; do out_has "$_t" || return 1; done
}

# snapshot DIR: print the name and checksum of every file under DIR/seed.
snapshot() {
  (cd "$1" && find seed -type f -exec cksum {} \; | sort)
}

# fixture: make a new folder with the generator and made-up sources, print
# its path, and leave seed/ out.
fixture() {
  _f=$(mktemp -d "$TMP/case.XXXXXX") || return 1
  mkdir -p "$_f/scripts" "$_f/conventions/general" "$_f/conventions/web" \
    "$_f/conventions/data" "$_f/seed-sources"
  cp "$GENERATOR" "$_f/scripts/build-seed.sh"
  cp "$REPO/.gitattributes" "$_f/.gitattributes"
  cat >"$_f/conventions/README.md" <<'EOF'
# Conventions

The guide, which is not a convention. See [Always](general/always.md).
EOF
  cat >"$_f/conventions/general/always.md" <<'EOF'
# Always

Loads in every session. See [Scoped](scoped.md#a-rule), [itself](#always), [a site](https://example.com/a.md) and [mail](mailto:someone@example.com).

```markdown
A link in a code block is not a link: [guide](../README.md).
```

A code span is not a link either: `[guide](../README.md)`.
EOF
  cat >"$_f/conventions/general/scoped.md" <<'EOF'
# Scoped

Loads for source files. See [Always](./always.md).

## A rule

Text.
EOF
  cat >"$_f/conventions/web/kind.md" <<'EOF'
# Kind

Loads for one kind of file. See [Always](../general/always.md "Always") and [Other](other.md).
EOF
  cat >"$_f/conventions/web/other.md" <<'EOF'
# Other

Loads in every session.
EOF
  cat >"$_f/conventions/data/queries.md" <<'EOF'
# Queries

See [Scoped](<../general/scoped.md>) and [Queries][self].

[self]: queries.md
EOF
  cat >"$_f/seed-sources/scopes.txt" <<'EOF'
# A comment.

define source **/*.{ts,js} **/*.py
general/always.md always
general/scoped.md @source
web/kind.md **/*.html	**/components/**
web/other.md always
data/queries.md @source **/*.sql
EOF
  cat >"$_f/seed-sources/overview.md" <<'EOF'
# Pointer

Read the conventions.
EOF
  echo "$_f"
}

# built: a fixture with its seed generated.
built() {
  _b=$(fixture)
  (cd "$_b" && "$SH" scripts/build-seed.sh) >/dev/null 2>&1 || echo "FAIL: setup of $_b" >&2
  echo "$_b"
}

# --- Generating ---------------------------------------------------------------

F=$(fixture)
run "$F"
check "a first run succeeds" rc_is 0
check "a first run writes every rule file" test -f "$F/$RULES/general/always.md" -a \
  -f "$F/$RULES/general/scoped.md" -a -f "$F/$RULES/web/kind.md" -a \
  -f "$F/$RULES/web/other.md" -a -f "$F/$RULES/data/queries.md"
check "the guide to the conventions is not copied" test ! -e "$F/$RULES/README.md"
check "the pointer rule is copied unchanged" cmp -s "$F/seed-sources/overview.md" "$F/$RULES/overview.md"
check "an unscoped rule file equals its convention" cmp -s "$F/conventions/general/always.md" "$F/$RULES/general/always.md"
check "a second unscoped rule file equals its convention" cmp -s "$F/conventions/web/other.md" "$F/$RULES/web/other.md"

expect_scoped() {
  {
    printf '%s\n' '---' 'paths:' '  - "**/*.{ts,js}"' '  - "**/*.py"' '---' ''
    cat "$F/conventions/general/scoped.md"
  } >"$TMP/expected"
  cmp -s "$TMP/expected" "$F/$RULES/general/scoped.md"
}
check "a scoped rule has exactly the expected front matter, from a definition" expect_scoped

expect_kind() {
  {
    printf '%s\n' '---' 'paths:' '  - "**/*.html"' '  - "**/components/**"' '---' ''
    cat "$F/conventions/web/kind.md"
  } >"$TMP/expected"
  cmp -s "$TMP/expected" "$F/$RULES/web/kind.md"
}
check "a scoped rule with its own globs has exactly the expected front matter" expect_kind

expect_mixed() {
  {
    printf '%s\n' '---' 'paths:' '  - "**/*.{ts,js}"' '  - "**/*.py"' '  - "**/*.sql"' '---' ''
    cat "$F/conventions/data/queries.md"
  } >"$TMP/expected"
  cmp -s "$TMP/expected" "$F/$RULES/data/queries.md"
}
check "a definition and globs of its own combine in order" expect_mixed

run "$F" --check
check "a current seed passes the check, with the pointer rule and no scope line for it" rc_is 0

snapshot "$F" >"$TMP/before"
run "$F"
snapshot "$F" >"$TMP/after"
check "a second run succeeds" rc_is 0
check "a second run changes nothing" cmp -s "$TMP/before" "$TMP/after"
check "a second run says nothing was written" out_has "nothing was written"

# --- Faults in the seed ---------------------------------------------------------

F=$(built)
printf '\nAn edit.\n' >>"$F/conventions/general/always.md"
snapshot "$F" >"$TMP/before"
check "an edited convention fails the check and names the stale file" \
  fails_with "$F" "seed/rules/code-conventions/general/always.md is not current"
snapshot "$F" >"$TMP/after"
check "the check writes nothing" cmp -s "$TMP/before" "$TMP/after"
run "$F"
check "the generator brings the edit into the seed" cmp -s "$F/conventions/general/always.md" "$F/$RULES/general/always.md"

F=$(built)
printf 'Hand edit.\n' >>"$F/$RULES/web/kind.md"
check "a seed file edited by hand fails the check" \
  fails_with "$F" "seed/rules/code-conventions/web/kind.md is not current"

F=$(built)
echo "# Edited pointer" >"$F/seed-sources/overview.md"
check "an edited pointer rule fails the check" \
  fails_with "$F" "seed/rules/code-conventions/overview.md is not current"

F=$(built)
echo "# Stray" >"$F/$RULES/web/stray.md"
echo "# Stray" >"$F/seed/rules/elsewhere.md"
check "a stray file in the seed fails the check and is named" \
  fails_with "$F" "seed/rules/code-conventions/web/stray.md has no source" \
  "seed/rules/elsewhere.md has no source"
run "$F"
check "the generator removes stray files" test ! -e "$F/$RULES/web/stray.md" -a ! -e "$F/seed/rules/elsewhere.md"

F=$(built)
rm "$F/$RULES/web/other.md"
check "a missing seed file fails the check" \
  fails_with "$F" "seed/rules/code-conventions/web/other.md is missing"

F=$(built)
rm "$F/conventions/data/queries.md"
sed '/^data\/queries.md/d' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a removed convention leaves a stray rule file" \
  fails_with "$F" "seed/rules/code-conventions/data/queries.md has no source"
run "$F"
check "the generator removes the rule file of a removed convention, and its empty folder" \
  test ! -e "$F/$RULES/data"

F=$(fixture)
check "a missing seed fails the check" \
  fails_with "$F" "seed/rules/code-conventions/general/always.md is missing"

# --- Faults in the sources ------------------------------------------------------

F=$(built)
sed '/^general\/scoped.md/d' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a convention with no scope line fails and is named" \
  fails_with "$F" "conventions/general/scoped.md has no line in seed-sources/scopes.txt"
snapshot "$F" >"$TMP/before"
run "$F"
snapshot "$F" >"$TMP/after"
check "the generator refuses invalid sources" rc_is 1
check "the generator writes nothing when the sources are invalid" cmp -s "$TMP/before" "$TMP/after"

F=$(built)
echo "general/missing.md always" >>"$F/seed-sources/scopes.txt"
check "a scope line that names no convention fails and is named" \
  fails_with "$F" '"general/missing.md" names no convention'

F=$(built)
echo "overview.md always" >>"$F/seed-sources/scopes.txt"
check "a scope line for the pointer rule fails, because it names no convention" \
  fails_with "$F" '"overview.md" names no convention'

F=$(built)
echo "general/always.md always" >>"$F/seed-sources/scopes.txt"
check "a second line for a convention fails" fails_with "$F" "general/always.md has a second line"

F=$(built)
sed 's|^web/kind.md .*|web/kind.md **/*.html"|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a glob with a quote fails and is named" \
  fails_with "$F" 'the glob "**/*.html"" of web/kind.md holds a character a glob does not need'

F=$(built)
sed 's|^define source .*|define source **/*.ts;x|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a bad glob in a definition fails and is named" \
  fails_with "$F" 'the glob "**/*.ts;x" holds a character a glob does not need'

F=$(built)
sed 's|^general/scoped.md .*|general/scoped.md @sources|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a name that is not defined fails" fails_with "$F" "general/scoped.md uses @sources, which is not defined"

F=$(built)
sed 's|^general/scoped.md .*|general/scoped.md|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a scope line with no scope fails" fails_with "$F" 'general/scoped.md has no scope'

F=$(built)
sed 's|^general/always.md .*|general/always.md always **/*.ts|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "always together with globs fails" fails_with "$F" 'general/always.md is "always" and also has globs'

F=$(built)
echo "See [the guide](../README.md)." >>"$F/conventions/general/scoped.md"
check "a link to the guide to the conventions fails and is named" \
  fails_with "$F" "conventions/general/scoped.md:8: the link to ../README.md does not lead to a convention"

F=$(built)
echo "See [nothing](missing.md#a)." >>"$F/conventions/web/other.md"
check "a link to a file that does not exist fails" \
  fails_with "$F" "conventions/web/other.md:4: the link to missing.md#a does not lead to a convention"

F=$(built)
echo "See [the docs](../../docs/README.md)." >>"$F/conventions/web/other.md"
check "a link that leads out of the conventions fails" \
  fails_with "$F" "the link to ../../docs/README.md leads out of the conventions"

F=$(built)
echo "See [queries](../data/queries.md)." >>"$F/conventions/web/other.md"
check "a link into another subject fails and is named" \
  fails_with "$F" "conventions/web/other.md:4: the link to ../data/queries.md goes into the subject data"

F=$(built)
printf '[ref]: ../web/kind.md\n' >>"$F/conventions/data/queries.md"
check "a reference link into another subject fails and names the subject" \
  fails_with "$F" "the link to ../web/kind.md goes into the subject web"

F=$(built)
rm "$F/seed-sources/overview.md"
run "$F" --check
check "a missing pointer rule fails" rc_is 1

# --- Usage --------------------------------------------------------------------

F=$(built)
run "$F" --nope
check "an unknown argument is a usage error" rc_is 2
run "$F" --check --check
check "two arguments are a usage error" rc_is 2
run "$F" --help
check "--help succeeds" rc_is 0

# --- Line endings -------------------------------------------------------------

line_endings() {
  _src=$(built)
  git -c init.defaultBranch=main init -q "$_src" &&
    git -C "$_src" add -A &&
    git -C "$_src" -c commit.gpgsign=false commit -q -m test &&
    git -c core.autocrlf=true clone -q "$_src" "$TMP/crlf" || return 1
  git -C "$TMP/crlf" config core.autocrlf true
  _cr=$(printf '\r')
  grep -q "$_cr\$" "$TMP/crlf/$RULES/web/kind.md" || {
    echo "  the clone has no carriage returns, so the case tests nothing"
    return 1
  }
  run "$TMP/crlf" --check
  rc_is 0 || return 1
  run "$TMP/crlf"
  rc_is 0 || return 1
  out_has "nothing was written" || return 1
  [ -z "$(git -C "$TMP/crlf" status --porcelain)" ] || return 1
  # A new convention written with Windows line endings gets front matter with
  # the same line endings, and Git then sees no change once it is committed.
  printf '# New\r\n\r\nText.\r\n' >"$TMP/crlf/conventions/web/new.md"
  printf 'web/new.md **/*.new\r\n' >>"$TMP/crlf/seed-sources/scopes.txt"
  run "$TMP/crlf"
  rc_is 0 || return 1
  printf -- '---\r\npaths:\r\n  - "**/*.new"\r\n---\r\n\r\n# New\r\n\r\nText.\r\n' >"$TMP/expected"
  cmp -s "$TMP/expected" "$TMP/crlf/$RULES/web/new.md" || return 1
  run "$TMP/crlf" --check
  rc_is 0
}
check "a checkout with core.autocrlf=true of a current seed passes, and a regeneration there changes nothing" line_endings

rm -f "$OUT"
echo
echo "$PASSED passed, $FAILED failed"
[ "$FAILED" -eq 0 ]
