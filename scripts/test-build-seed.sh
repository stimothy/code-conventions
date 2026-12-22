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
out_lacks() { ! grep -F -q -- "$1" "$OUT"; }
out_line() { grep -F -x -q -- "$1" "$OUT"; }
rc_is() { [ "$RC" -eq "$1" ]; }

# run DIR ARGS...: run the generator copied into DIR.
run() {
  _dir=$1
  shift
  (cd "$_dir" && "$SH" scripts/build-seed.sh "$@") </dev/null >"$OUT" 2>&1
  RC=$?
}

# run_path BIN DIR ARGS...: run the generator copied into DIR with the folder
# BIN first on PATH.
run_path() {
  _bin=$1
  _dir=$2
  shift 2
  (cd "$_dir" && PATH="$_bin:$PATH" "$SH" scripts/build-seed.sh "$@") </dev/null >"$OUT" 2>&1
  RC=$?
}

# refused_with DIR TEXT...: run the generator in DIR, and succeed when it
# fails with exit status 1, its output holds every TEXT and it changed nothing
# under DIR/seed.
refused_with() {
  _dir=$1
  shift
  snapshot "$_dir" >"$TMP/refused.before"
  run "$_dir"
  snapshot "$_dir" >"$TMP/refused.after"
  rc_is 1 || return 1
  cmp -s "$TMP/refused.before" "$TMP/refused.after" || return 1
  for _t in "$@"; do out_has "$_t" || return 1; done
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

# snapshot DIR: print the name and checksum of every file under DIR/seed, if
# there is one.
snapshot() {
  if [ -d "$1/seed" ]; then
    (cd "$1" && find seed -type f -exec cksum {} \; | sort)
  fi
}

# fixture: make a new folder with the generator, made-up sources and the
# guide seed/code-conventions/README.md, print its path, and leave seed/rules/
# out.
fixture() {
  _f=$(mktemp -d "$TMP/case.XXXXXX") || return 1
  mkdir -p "$_f/scripts" "$_f/conventions/general" "$_f/conventions/web" \
    "$_f/conventions/data" "$_f/seed-sources" "$_f/seed/code-conventions"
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
  cat >"$_f/seed/code-conventions/README.md" <<'EOF'
# Guide

The guide that the installer copies into a project.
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
check "a missing seed/rules/ fails the check" \
  fails_with "$F" "seed/rules/code-conventions/general/always.md is missing"

nl='
'
F=$(built)
mkdir "$TMP/victim-dir" && echo keep >"$TMP/victim-dir/precious.txt"
mkdir -p "$F/seed/rules/q${nl}../rules/zz/victim-dir"
echo bait >"$F/seed/rules/q${nl}../rules/zz/victim-dir/precious.txt"
ln -s ../../.. "$F/seed/rules/zz"
check "a name with a newline and a symbolic link in the seed are refused, and nothing is removed" \
  refused_with "$F" "seed/rules/zz" "holds a symbolic link, something that is neither a file nor a folder, or a name with a character"
check "a file outside the repository that such a name points at survives" test -f "$TMP/victim-dir/precious.txt"
check "the check refuses them too" fails_with "$F" "holds a symbolic link, something that is neither a file nor a folder, or a name with a character"

F=$(built)
echo x >"$F/$RULES/general/always.md${nl}x"
check "a name with a newline that repeats a rule file's name is refused" \
  refused_with "$F" "holds a symbolic link, something that is neither a file nor a folder, or a name with a character"
check "the rule file it repeats survives" cmp -s "$F/conventions/general/always.md" "$F/$RULES/general/always.md"

F=$(built)
rm "$F/$RULES/general/always.md"
ln -s ../../../../conventions/general/always.md "$F/$RULES/general/always.md"
check "a symbolic link in the seed is refused and named" \
  refused_with "$F" "build-seed: seed/rules/code-conventions/general/always.md" "holds a symbolic link"

F=$(built)
mv "$F/seed" "$F/seed.real" && ln -s seed.real "$F/seed"
check "seed/ as a symbolic link is refused" fails_with "$F" "seed/ or seed/rules/ is a symbolic link"

F=$(built)
mv "$F/seed/rules" "$F/seed/rules.real" && ln -s rules.real "$F/seed/rules"
check "seed/rules/ as a symbolic link is refused" fails_with "$F" "seed/ or seed/rules/ is a symbolic link"

F=$(built)
rm -r "$F/seed/rules" && echo x >"$F/seed/rules"
check "seed/rules as a file is refused" fails_with "$F" "seed/rules is not a folder"

# A FIFO is not a file the installer ships. It sits where no rule file goes,
# so that a generator without the guard reports a stray file rather than
# waiting on the FIFO for ever.
F=$(built)
mkfifo "$F/$RULES/web/pipe.md"
check "a FIFO in the seed is refused and named" \
  refused_with "$F" "build-seed: seed/rules/code-conventions/web/pipe.md" "something that is neither a file nor a folder"
check "the check refuses a FIFO too" fails_with "$F" "something that is neither a file nor a folder"

# A rule file that the generator writes is never a hard link, so a file
# outside the seed that shares its content is not written through.
F=$(built)
echo "# Outside" >"$TMP/hard-outside.md"
rm "$F/$RULES/web/other.md" && ln "$TMP/hard-outside.md" "$F/$RULES/web/other.md"
run "$F"
check "a rule file that is a hard link is written with the generated text" \
  cmp -s "$F/conventions/web/other.md" "$F/$RULES/web/other.md"
check "the file outside the seed that it was linked to keeps its own text" \
  test "$(cat "$TMP/hard-outside.md")" = "# Outside"

CR=$(printf '\r')
F=$(built)
sed "s/\$/$CR/" "$F/$RULES/web/kind.md" >"$TMP/crlf-kind" && cat "$TMP/crlf-kind" >"$F/$RULES/web/kind.md"
check "a rule file with carriage returns, which the installer refuses, fails the check and says why" \
  fails_with "$F" "seed/rules/code-conventions/web/kind.md is not current: it holds a carriage return"
run "$F"
check "the generator writes it again with Unix line endings" \
  test -z "$(grep -l "$CR" "$F/$RULES/web/kind.md")"
run "$F" --check
check "the seed then passes the check" rc_is 0

# The guide is not generated, but the installer copies it too. Each case edits
# a convention, so that a generator that went on would write a rule file.
guide_case() {
  _g=$(built)
  printf '\nAn edit.\n' >>"$_g/conventions/general/always.md"
  echo "$_g"
}

F=$(guide_case)
rm "$F/seed/code-conventions/README.md"
check "a missing guide is refused, and nothing is written" \
  refused_with "$F" "seed/code-conventions/README.md is missing or is not a plain file" "Put it back as a plain file"
check "the check refuses a missing guide too" fails_with "$F" "seed/code-conventions/README.md is missing or is not a plain file"

F=$(guide_case)
mv "$F/seed/code-conventions/README.md" "$F/guide.md"
ln -s ../../guide.md "$F/seed/code-conventions/README.md"
check "a guide that is a symbolic link is refused" \
  refused_with "$F" "seed/code-conventions/README.md is missing or is not a plain file"

F=$(guide_case)
mv "$F/seed/code-conventions" "$F/seed/guide-folder"
ln -s guide-folder "$F/seed/code-conventions"
check "a guide folder that is a symbolic link is refused" \
  refused_with "$F" "seed/code-conventions is a symbolic link" "Make it a folder again"
check "the check refuses a linked guide folder too" fails_with "$F" "seed/code-conventions is a symbolic link"

F=$(guide_case)
printf '# Guide\r\n\r\nText.\r\n' >"$F/seed/code-conventions/README.md"
check "a guide with carriage returns, which the installer refuses, is refused and says how to check it out again" \
  refused_with "$F" "seed/code-conventions/README.md holds a carriage return" \
  "'git rm -r -q --cached -- seed && git checkout HEAD -- seed'"
check "the check refuses a guide with carriage returns too" \
  fails_with "$F" "seed/code-conventions/README.md holds a carriage return"

# --- Faults in the sources ------------------------------------------------------

F=$(built)
sed '/^general\/scoped.md/d' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "a convention with no scope line fails and is named" \
  fails_with "$F" "conventions/general/scoped.md has no line in seed-sources/scopes.txt"
snapshot "$F" >"$TMP/before"
run "$F"
snapshot "$F" >"$TMP/after"
check "the generator refuses invalid sources" rc_is 1
check "the generator says that it wrote nothing" out_has "the sources are not valid, so nothing was written"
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
sed 's|^general/scoped.md .*|general/scoped.md **/*.ts always|' "$F/seed-sources/scopes.txt" >"$TMP/scopes" && cp "$TMP/scopes" "$F/seed-sources/scopes.txt"
check "always after globs fails" fails_with "$F" 'general/scoped.md is "always" and also has globs'

F=$(built)
rm "$F/seed-sources/scopes.txt"
check "a missing scope list fails and is named" \
  fails_with "$F" "the scope list seed-sources/scopes.txt is missing"

F=$(built)
rm -r "$F/conventions"
check "a missing conventions/ fails and is named" fails_with "$F" "conventions/ is missing"

F=$(built)
snapshot "$F" >"$TMP/before"
(cd "$F" && TMPDIR="$TMP/no-such-folder" "$SH" scripts/build-seed.sh) </dev/null >"$OUT" 2>&1
RC=$?
snapshot "$F" >"$TMP/after"
check "a temporary folder that cannot be made stops the generator" \
  out_has "cannot make a temporary folder"
check "the generator then exits 1" rc_is 1
check "the generator then leaves the seed as it was" cmp -s "$TMP/before" "$TMP/after"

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
echo "See [the guide](../README.md)." >>"$F/conventions/general/always.md"
check "a link after a closed code block is still checked" \
  fails_with "$F" "conventions/general/always.md:10: the link to ../README.md does not lead to a convention"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

Write ``[guide](../README.md)`` and `` a`[guide](../README.md)`b `` in prose.
END
run "$F"
check "a link inside a code span of two backticks is not checked" rc_is 0

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

A \` and [queries](../data/queries.md) and `.
END
check "an escaped backtick opens no code span, so the link after it is checked" \
  fails_with "$F" "conventions/web/other.md:5: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

A `` [queries](../data/queries.md) ` here.
END
check "backtick runs of different lengths open no code span, so the link is checked" \
  fails_with "$F" "conventions/web/other.md:5: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

``` info`string
[queries](../data/queries.md)
END
check "a backtick fence whose info string holds a backtick is no fence, so the link is checked" \
  fails_with "$F" "conventions/web/other.md:6: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

Text
    ```
    [queries](../data/queries.md)
    ```
END
check "a fence line indented four spaces is no fence, so the link after it is checked" \
  fails_with "$F" "conventions/web/other.md:7: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

A ` [queries](../data/queries.md) `` here.
END
check "a backtick run closes only on a run of the same length, so the link is checked" \
  fails_with "$F" "conventions/web/other.md:5: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

  ```text
  code
```

See [queries](../data/queries.md).
END
check "a fence opened at two spaces and closed at column 0 is closed, so a link after it is checked" \
  fails_with "$F" "conventions/web/other.md:9: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

  ~~~text
  code
~~~

See [queries](../data/queries.md).
END
check "a tilde fence opened at two spaces and closed at column 0 is closed, so a link after it is checked" \
  fails_with "$F" "conventions/web/other.md:9: the link to ../data/queries.md goes into the subject data"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

  ```text
     ```
  ```

See [queries](../data/queries.md).
END
check "a fence line five spaces deep does not close a fence, so a link after the real closing line is checked" \
  fails_with "$F" "conventions/web/other.md:9: the link to ../data/queries.md goes into the subject data"

# A fence line anywhere but at the start of the line is refused, because the
# check follows fences only as top-level lines.
NESTED="opens or closes a code fence after indentation or the marker of a list item or a quote"
TAB=$(printf '\t')
F=$(built)
cat >>"$F/conventions/web/other.md" <<END

- \`\`\`text
1. ~~~a\`b
2) \`\`\`
> \`\`\`
>\`\`\`
> - \`\`\`
${TAB}\`\`\`
    \`\`\`
* \`\`\`
+${TAB}~~~
10. \`\`\`
3.${TAB}\`\`\`
-${TAB}\`\`\`
- \`\`\`\`text
END
check "a fence line after a list marker of each kind, followed by a space or a tab, a quote marker, a tab or four spaces is refused, also a tilde fence whose info string holds a backtick" \
  refused_with "$F" "conventions/web/other.md:5: $NESTED" "conventions/web/other.md:6: $NESTED" \
  "conventions/web/other.md:7: $NESTED" "conventions/web/other.md:8: $NESTED" \
  "conventions/web/other.md:9: $NESTED" "conventions/web/other.md:10: $NESTED" \
  "conventions/web/other.md:11: $NESTED" "conventions/web/other.md:12: $NESTED" \
  "conventions/web/other.md:13: $NESTED" "conventions/web/other.md:14: $NESTED" \
  "conventions/web/other.md:15: $NESTED" "conventions/web/other.md:16: $NESTED" \
  "conventions/web/other.md:17: $NESTED" "conventions/web/other.md:18: $NESTED"
check "the check refuses it too" fails_with "$F" "conventions/web/other.md:5: $NESTED"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

- An item:

  ```text
  [example](../README.md)
  ```

See [queries](../data/queries.md).
END
check "a fence opened after indentation, as in a list item, is refused, and the links after it are still checked" \
  refused_with "$F" "conventions/web/other.md:7: $NESTED" \
  "conventions/web/other.md:11: the link to ../data/queries.md goes into the subject data"
check "the check refuses it too" fails_with "$F" "conventions/web/other.md:7: $NESTED"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

```text
code
   ```
END
check "a fence closed after indentation is refused" \
  refused_with "$F" "conventions/web/other.md:7: $NESTED"
check "the line that opened it at the start of the line is not" out_lacks "conventions/web/other.md:5:"
check "the check refuses it too" fails_with "$F" "conventions/web/other.md:7: $NESTED"

F=$(built)
cat >>"$F/conventions/web/other.md" <<'END'

````markdown
- ```text
  [example](../README.md)
  ```
> ~~~
````

- ```a`b``` is a code span, not a fence.
- ````a`b
END
run "$F"
check "fence lines inside a top-level fence are code, and a backtick run with a backtick after it opens no fence, so neither is refused" rc_is 0

F=$(built)
cat >"$F/seed-sources/overview.md" <<'END'
# Pointer

> ```text
> Read the conventions.
> ```
END
check "a fence line in a quote in the pointer rule is refused" \
  refused_with "$F" "seed-sources/overview.md:3: $NESTED" "seed-sources/overview.md:5: $NESTED"
check "the check refuses it too" fails_with "$F" "seed-sources/overview.md:3: $NESTED"

# The pointer rule is not a convention, so its front matter and its links are
# not checked.
F=$(built)
cat >"$F/seed-sources/overview.md" <<'END'
---
note: the pointer rule
---

# Pointer

Read [a](general/always.md).
END
run "$F"
check "a pointer rule with front matter and a relative link is written" rc_is 0
run "$F" --check
check "the check accepts it too" rc_is 0

F=$(built)
echo "See [always](/general/always.md)." >>"$F/conventions/web/other.md"
check "an absolute link fails" fails_with "$F" "the link to /general/always.md is an absolute path"

F=$(built)
echo "See [a site](//example.com/always.md)." >>"$F/conventions/web/other.md"
run "$F"
check "a link that begins with // leads to another site and is not checked" rc_is 0

F=$(built)
printf '\n[queries]: <../data/queries.md>\n' >>"$F/conventions/web/other.md"
check "the target of a reference definition in angle brackets is checked without them" \
  fails_with "$F" "conventions/web/other.md:5: the link to ../data/queries.md goes into the subject data"

F=$(built)
echo "See [kind](../web/kind.md)." >>"$F/conventions/general/scoped.md"
check "a link from general into another subject fails" \
  fails_with "$F" "goes into the subject web, which a project can leave out; link only within general"
check "the message for general does not offer general as another subject" out_lacks "within general or into general"

F=$(built)
{ printf '%s\n' '---' 'paths:' '  - "**/*.never"' '---' ''; cat "$F/conventions/general/always.md"; } >"$TMP/fm"
cp "$TMP/fm" "$F/conventions/general/always.md"
check "a convention with front matter of its own fails" \
  fails_with "$F" "conventions/general/always.md:1: starts with front matter"

F=$(built)
rm "$F/seed-sources/overview.md"
check "a missing pointer rule fails and is named" fails_with "$F" "the pointer rule seed-sources/overview.md is missing"

F=$(built)
mv "$F/seed-sources/overview.md" "$F/seed-sources/real.md" && ln -s real.md "$F/seed-sources/overview.md"
check "a pointer rule that is a symbolic link fails" \
  fails_with "$F" "seed-sources/overview.md is a symbolic link"

F=$(built)
mv "$F/seed-sources/scopes.txt" "$F/seed-sources/real.txt" && ln -s real.txt "$F/seed-sources/scopes.txt"
check "a scope list that is a symbolic link fails" fails_with "$F" "seed-sources/scopes.txt is a symbolic link"

F=$(built)
mv "$F/seed-sources" "$F/real-sources" && ln -s real-sources "$F/seed-sources"
check "seed-sources/ as a symbolic link fails" fails_with "$F" "seed-sources is a symbolic link"

F=$(built)
mv "$F/conventions" "$F/real-conventions" && ln -s real-conventions "$F/conventions"
check "conventions/ as a symbolic link fails" fails_with "$F" "conventions is a symbolic link"

F=$(built)
mkdir "$TMP/outside" && printf '# Secret notes\n\nSee [the target](../secret-target.md).\n' >"$TMP/outside/notes.md"
ln -s "$TMP/outside" "$F/conventions/evil"
echo "evil/notes.md always" >>"$F/seed-sources/scopes.txt"
check "a subject folder that is a symbolic link fails, and its text is not copied" \
  refused_with "$F" "conventions/evil is a symbolic link"
check "the files in that folder are not read, so the check names no link from them" \
  out_lacks "secret-target"

F=$(built)
ln -s always.md "$F/conventions/general/linked.md"
echo "general/linked.md always" >>"$F/seed-sources/scopes.txt"
check "a convention that is a symbolic link fails" fails_with "$F" "conventions/general/linked.md is not a plain file"

F=$(built)
mkdir "$F/conventions/general/folder.md"
check "a convention that is a folder fails" fails_with "$F" "conventions/general/folder.md is not a plain file"

F=$(built)
echo "# Bad" >"$F/conventions/general/bad name.md"
check "a convention whose name holds a space fails" \
  fails_with "$F" "conventions/general/bad name.md: its name holds a character other than"

F=$(built)
rm "$F"/conventions/*/*.md
check "conventions/ with no convention fails" fails_with "$F" "conventions/ holds no convention"
check "the pattern that then matches nothing is not taken for a convention" out_lacks "*/*.md"

F=$(built)
ln -s missing.md "$F/conventions/general/dangling.md"
check "a convention that is a symbolic link to nothing is refused" \
  refused_with "$F" "conventions/general/dangling.md is not a plain file"
check "the check refuses it too" fails_with "$F" "conventions/general/dangling.md is not a plain file"

F=$(built)
mkdir "$F/conventions/3d"
echo "# Three" >"$F/conventions/3d/x.md"
echo "3d/x.md always" >>"$F/seed-sources/scopes.txt"
run "$F"
check "a subject whose name starts with a digit is accepted and written" \
  test "$RC" -eq 0 -a -f "$F/$RULES/3d/x.md"
run "$F" --check
check "the seed with that subject then passes the check" rc_is 0

F=$(built)
mkdir "$F/conventions/overview.md"
echo "# Pointer" >"$F/conventions/overview.md/x.md"
echo "overview.md/x.md always" >>"$F/seed-sources/scopes.txt"
check "a subject named overview.md, the pointer rule's name, is refused and named" \
  refused_with "$F" "conventions/overview.md/x.md: its subject folder overview.md and the pointer rule overview.md are the same name"
check "the check refuses it too" fails_with "$F" "its subject folder overview.md and the pointer rule overview.md"

F=$(built)
mkdir "$F/conventions/Overview.MD"
echo "# Pointer" >"$F/conventions/Overview.MD/x.md"
echo "Overview.MD/x.md always" >>"$F/seed-sources/scopes.txt"
check "a subject named like the pointer rule in another letter case is refused, and both are named" \
  refused_with "$F" "conventions/Overview.MD/x.md: its subject folder Overview.MD and the pointer rule overview.md are the same name once letter case is ignored"
check "the check refuses it too" fails_with "$F" "its subject folder Overview.MD and the pointer rule overview.md"

# Two names that differ only in letter case can be made only on a file
# system that tells them apart, such as Linux's, where CI runs.
mkdir "$TMP/case-probe"
: >"$TMP/case-probe/x"
if [ -e "$TMP/case-probe/X" ]; then
  echo "SKIP: two conventions, or two subjects, whose names differ only in letter case (this file system ignores case)"
else
  F=$(built)
  echo "# Kind" >"$F/conventions/web/Kind.md"
  echo "web/Kind.md always" >>"$F/seed-sources/scopes.txt"
  check "two conventions whose names differ only in letter case are refused, and both are named" \
    refused_with "$F" "conventions/web/Kind.md and conventions/web/kind.md differ only in letter case"
  check "the check refuses them too" fails_with "$F" "conventions/web/Kind.md and conventions/web/kind.md differ only in letter case"

  F=$(built)
  mkdir "$F/conventions/Web"
  echo "# Upper" >"$F/conventions/Web/upper.md"
  echo "Web/upper.md always" >>"$F/seed-sources/scopes.txt"
  check "two subjects whose names differ only in letter case are refused, and both are named" \
    refused_with "$F" "conventions/Web/ and conventions/web/ differ only in letter case"
  check "the check refuses them too" fails_with "$F" "conventions/Web/ and conventions/web/ differ only in letter case"
fi

F=$(built)
printf '\r---\npaths:\n  - "**/*.never"\n---\n\n# Always\n' >"$F/conventions/general/always.md"
check "a carriage return that hides front matter on the first line is refused" \
  refused_with "$F" "conventions/general/always.md:1: holds a carriage return that does not end a line"
check "the check refuses it too" fails_with "$F" "conventions/general/always.md:1: holds a carriage return that does not end a line"

F=$(built)
printf '\nSee [out]\r(../../../../outside.md).\n\n~~~text\nA\rB\n~~~\n' >>"$F/conventions/web/other.md"
check "a carriage return inside a line is refused, before a link and in a code block alike" \
  refused_with "$F" "conventions/web/other.md:5: holds a carriage return that does not end a line" \
  "conventions/web/other.md:8: holds a carriage return that does not end a line"
check "the check refuses it too" fails_with "$F" "conventions/web/other.md:5: holds a carriage return that does not end a line"

F=$(built)
printf '# Pointer\r\n\r\nRead\rthe conventions.\r\n' >"$F/seed-sources/overview.md"
check "a pointer rule with a carriage return inside a line is refused" \
  refused_with "$F" "seed-sources/overview.md:3: holds a carriage return that does not end a line"
check "the check refuses it too" fails_with "$F" "seed-sources/overview.md:3: holds a carriage return that does not end a line"

# The awk of macOS stops reading a line at a NUL byte, so the link after it
# would pass there, while the rule file holds it.
F=$(built)
printf '\nSee\000 [out](../../../../out.md).\n' >>"$F/conventions/web/other.md"
check "a convention with a NUL byte is refused" \
  refused_with "$F" "conventions/web/other.md holds a NUL byte, at which the awk of some systems stops reading a line"
check "the check refuses it too" fails_with "$F" "conventions/web/other.md holds a NUL byte"

F=$(built)
printf '# Pointer\n\nRead\000 the conventions.\n' >"$F/seed-sources/overview.md"
check "a pointer rule with a NUL byte is refused" \
  refused_with "$F" "seed-sources/overview.md holds a NUL byte, at which the awk of some systems stops reading a line"
check "the check refuses it too" fails_with "$F" "seed-sources/overview.md holds a NUL byte"

F=$(built)
printf '# A comment\000 **/*.x\n' >>"$F/seed-sources/scopes.txt"
check "a scope list with a NUL byte is refused" \
  refused_with "$F" "seed-sources/scopes.txt holds a NUL byte, at which the awk of some systems stops reading a line"
check "the check refuses it too" fails_with "$F" "seed-sources/scopes.txt holds a NUL byte"

# Whether every awk splits fields at a vertical tab or a form feed is not
# known, so the scope list holds no control character but a tab and a newline.
F=$(built)
printf '# A\013comment\014here\n' >>"$F/seed-sources/scopes.txt"
check "a scope list with another control character than a tab is refused" \
  refused_with "$F" "seed-sources/scopes.txt holds a control character other than a tab"
check "the check refuses it too" fails_with "$F" "seed-sources/scopes.txt holds a control character other than a tab"

F=$(built)
mkdir "$F/conventions/_shared" "$F/conventions/-dash"
echo "# Shared" >"$F/conventions/_shared/rule.md"
echo "# Dash" >"$F/conventions/-dash/rule.md"
printf '%s\n' "_shared/rule.md always" "-dash/rule.md always" >>"$F/seed-sources/scopes.txt"
check "a subject whose name starts with _ or -, which the installer refuses, is refused and named" \
  refused_with "$F" "conventions/_shared/rule.md: the name of its subject _shared starts with a character other than a letter or a digit" \
  "conventions/-dash/rule.md: the name of its subject -dash starts with"
check "the check refuses such a subject too" fails_with "$F" "the name of its subject _shared starts with"

F=$(built)
mkdir "$F/conventions/overview.md.tmp" "$F/conventions/Notes.TmP"
echo "# Pointer" >"$F/conventions/overview.md.tmp/rule.md"
echo "# Notes" >"$F/conventions/Notes.TmP/rule.md"
printf '%s\n' "overview.md.tmp/rule.md always" "Notes.TmP/rule.md always" >>"$F/seed-sources/scopes.txt"
check "a subject whose name ends in .tmp, in any letter case, is refused and named" \
  refused_with "$F" "conventions/overview.md.tmp/rule.md: the name of its subject overview.md.tmp ends in .tmp" \
  "conventions/Notes.TmP/rule.md: the name of its subject Notes.TmP ends in .tmp"
check "the check refuses such a subject too" fails_with "$F" "the name of its subject overview.md.tmp ends in .tmp"

F=$(built)
echo "define empty" >>"$F/seed-sources/scopes.txt"
check "a definition with no glob fails" fails_with "$F" "a definition needs a name and at least one glob"

F=$(built)
echo "define Bad_Name **/*.x" >>"$F/seed-sources/scopes.txt"
check "a definition name that is not kebab-case fails" \
  fails_with "$F" 'the name "Bad_Name" is not in lower-case kebab-case'

F=$(built)
echo "define source **/*.x" >>"$F/seed-sources/scopes.txt"
check "a name defined twice fails" fails_with "$F" 'the name "source" is defined twice'

# A failing awk must stop the generator, not let it write rule files with empty
# front matter. The fake awk fails always, or only for the link check.
REAL_AWK=$(command -v awk)
mkdir "$TMP/awk-fails" "$TMP/awk-fails-links" "$TMP/awk-fails-case"
printf '#!/bin/sh\necho "awk: broken" >&2\nexit 2\n' >"$TMP/awk-fails/awk"
printf '#!/bin/sh\ncase "$*" in *src=*) echo "awk: broken" >&2; exit 2 ;; esac\nexec "%s" "$@"\n' \
  "$REAL_AWK" >"$TMP/awk-fails-links/awk"
printf '#!/bin/sh\ncase "$*" in *"differ only in letter case"*) echo "awk: broken" >&2; exit 2 ;; esac\nexec "%s" "$@"\n' \
  "$REAL_AWK" >"$TMP/awk-fails-case/awk"
chmod +x "$TMP/awk-fails/awk" "$TMP/awk-fails-links/awk" "$TMP/awk-fails-case/awk"

awk_fails() {
  _f=$(built)
  printf '\nAn edit.\n' >>"$_f/conventions/general/scoped.md"
  snapshot "$_f" >"$TMP/before"
  run_path "$1" "$_f"
  snapshot "$_f" >"$TMP/after"
  rc_is 1 && out_has "$2" && cmp -s "$TMP/before" "$TMP/after"
}
check "a failing awk stops the generator before it writes anything" \
  awk_fails "$TMP/awk-fails" "awk failed while reading the scope list"
check "an awk that fails only in the link check stops the generator too" \
  awk_fails "$TMP/awk-fails-links" "awk failed while reading conventions/"
check "an awk that fails only while comparing the names stops the generator too" \
  awk_fails "$TMP/awk-fails-case" "awk failed while comparing the names of the conventions"

# --- Printed names --------------------------------------------------------------

# A name or a link target from the repository is printed on one line, with
# each character that does not print as '?' and '##[', which the runner of
# GitHub Actions takes for a command anywhere in a line, as '#?['.
ESC=$(printf '\033')
F=$(built)
echo "# Bad" >"$F/conventions/general/x${ESC}[31m##[warning].md"
echo "# Bad" >"$F/conventions/general/a${nl}b.md"
printf '\nSee [x](a%s[1m##[error]b.md).\n' "$ESC" >>"$F/conventions/web/other.md"
printf 'define odd **/*.ht%sml\n' "$ESC" >>"$F/seed-sources/scopes.txt"
check "the names of conventions, link targets and globs are printed cleaned" \
  refused_with "$F" "build-seed: conventions/general/x?[31m#?[warning].md: its name holds a character other than" \
  "build-seed: conventions/general/a?b.md: its name holds a character other than" \
  "build-seed: conventions/web/other.md:5: the link to a?[1m#?[error]b.md does not lead to a convention" \
  'the glob "**/*.ht?ml" holds a character a glob does not need'
check "no character that does not print reaches the output" out_lacks "$ESC"
check "no ##[ reaches the output" out_lacks "##["
check "the check prints them cleaned too" fails_with "$F" "build-seed: conventions/general/a?b.md: its name holds"

F=$(built)
echo x >"$F/$RULES/web/x${ESC}##[warning]${nl}y.md"
check "a name in the seed that is refused is printed cleaned" \
  refused_with "$F" "build-seed: seed/rules/code-conventions/web/x?#?[warning]?y.md"
check "the name is printed on one line" out_line "build-seed: seed/rules/code-conventions/web/x?#?[warning]?y.md"
check "no character that does not print reaches the output" out_lacks "$ESC"
check "the check prints it cleaned too" fails_with "$F" "build-seed: seed/rules/code-conventions/web/x?#?[warning]?y.md"

# --- Usage --------------------------------------------------------------------

F=$(built)
run "$F" --nope
check "an unknown argument is a usage error" rc_is 2
run "$F" "x${ESC}[1m${nl}y"
check "an unknown argument is printed cleaned, on one line" out_has "build-seed: unknown argument: x?[1m?y"
run "$F" --check --check
check "two arguments are a usage error" rc_is 2
run "$F" --help
check "--help succeeds" rc_is 0

# --- Line endings -------------------------------------------------------------

# crlf_clone SRC DEST: make SRC a Git repository with one commit, and clone
# it to DEST with core.autocrlf=true, as Git on Windows often is.
crlf_clone() {
  git -c init.defaultBranch=main init -q "$1" &&
    git -C "$1" add -A &&
    git -C "$1" -c commit.gpgsign=false commit -q -m test &&
    git -c core.autocrlf=true clone -q "$1" "$2" &&
    git -C "$2" config core.autocrlf true
}

# The conventions are checked out with Windows line endings, and .gitattributes
# keeps the seed at Unix line endings. The generator writes rule files with
# Unix line endings from them, so the seed is current.
line_endings() {
  crlf_clone "$(built)" "$TMP/crlf" || return 1
  grep -q "$CR\$" "$TMP/crlf/conventions/web/kind.md" || {
    echo "  the clone's conventions have no carriage returns, so the case tests nothing"
    return 1
  }
  run "$TMP/crlf" --check
  rc_is 0 || return 1
  run "$TMP/crlf"
  rc_is 0 || return 1
  out_has "nothing was written" || return 1
  [ -z "$(git -C "$TMP/crlf" status --porcelain)" ] || return 1
  # A new convention written with Windows line endings gets a rule file with
  # Unix line endings.
  printf '# New\r\n\r\nText.\r\n' >"$TMP/crlf/conventions/web/new.md"
  printf 'web/new.md **/*.new\r\n' >>"$TMP/crlf/seed-sources/scopes.txt"
  run "$TMP/crlf"
  rc_is 0 || return 1
  printf -- '---\npaths:\n  - "**/*.new"\n---\n\n# New\n\nText.\n' >"$TMP/expected"
  cmp -s "$TMP/expected" "$TMP/crlf/$RULES/web/new.md" || return 1
  run "$TMP/crlf" --check
  rc_is 0
}
check "a checkout with core.autocrlf=true of a current seed passes, and a regeneration there writes Unix line endings" line_endings

# A clone made before .gitattributes kept seed/ at Unix line endings has its
# seed checked out with Windows line endings. The installer refuses it, so the
# check fails too, and says how to check the seed out again.
old_line_endings() {
  _src=$(built)
  grep -v '^seed/' "$_src/.gitattributes" >"$TMP/gitattributes" &&
    cat "$TMP/gitattributes" >"$_src/.gitattributes" || return 1
  crlf_clone "$_src" "$TMP/crlf-old" || return 1
  grep -q "$CR\$" "$TMP/crlf-old/$RULES/web/kind.md" || {
    echo "  the clone's seed has no carriage returns, so the case tests nothing"
    return 1
  }
  fails_with "$TMP/crlf-old" "seed/code-conventions/README.md holds a carriage return" \
    "'git rm -r -q --cached -- seed && git checkout HEAD -- seed'"
}
check "an older checkout whose seed Git gave Windows line endings fails the check" old_line_endings

rm -f "$OUT"
echo
echo "$PASSED passed, $FAILED failed"
[ "$FAILED" -eq 0 ]
