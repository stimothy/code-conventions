#!/bin/sh
# test-installer.sh: end-to-end test of bin/code-conventions.
#
# Usage: scripts/test-installer.sh
#
# It runs the installer of this repository against throwaway git
# repositories, all made under one folder from mktemp -d, with HOME set to a
# folder under it for the whole run, and removes that folder at the end. It
# never touches a real project or the real home directory. The installer runs
# with no terminal, from a snapshot of this checkout: a git repository made
# under that folder at the start, holding the installer, the generator, the
# sources and the seed as they are in the working tree. So other work in the
# checkout while the test runs, such as a git rm, cannot change the version
# the installer records between two runs of a case. Cases that need another
# version of the conventions copy the snapshot's installer, generator and
# sources into a throwaway clone and change them there.
#
# The installer runs under the shell named by CODE_CONVENTIONS_TEST_SHELL
# (default sh), so `CODE_CONVENTIONS_TEST_SHELL=dash dash
# scripts/test-installer.sh` runs both the test and the installer under dash.
#
# Exit status: 0 when every case passes, 1 otherwise.

set -u

LC_ALL=C
export LC_ALL
unset CDPATH GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR \
  GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_NAMESPACE GIT_PREFIX \
  GIT_ICASE_PATHSPECS

SH=${CODE_CONVENTIONS_TEST_SHELL:-sh}
SOURCE=$(cd -P -- "$(dirname -- "$0")/.." && pwd -P) || exit 1
RULES=.claude/rules/code-conventions
REC=.claude/code-conventions/installed.txt
GUIDE=.claude/code-conventions/README.md

TMP=$(mktemp -d "${TMPDIR:-/tmp}/code-conventions-test.XXXXXX") || exit 1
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

# CLONE is the snapshot of this checkout that the installer runs from. The
# installer records whether its clone has changes, so a checkout that other
# work changes during the run would make two runs of a case record different
# versions.
CLONE=$TMP/clone
if ! { mkdir "$CLONE" &&
  cp -R "$SOURCE/bin" "$SOURCE/scripts" "$SOURCE/seed" "$SOURCE/seed-sources" \
    "$SOURCE/conventions" "$SOURCE/.gitattributes" "$CLONE/" &&
  git -c init.defaultBranch=main init -q "$CLONE" && git -C "$CLONE" add -A &&
  git -C "$CLONE" -c commit.gpgsign=false commit -q -m snapshot; }; then
  echo "test-installer.sh: cannot make the snapshot of $SOURCE in $CLONE" >&2
  exit 1
fi
INSTALLER=$CLONE/bin/code-conventions

PASSED=0
FAILED=0
OUT=$TMP/out
RC=0
nl='
'

# owned_of CLONE: print the project paths that CLONE ships, one per line.
owned_of() {
  (cd "$1/seed/rules/code-conventions" && find . -type f | sed "s|^\./|$RULES/|")
  echo "$GUIDE"
}
OWNED=$(owned_of "$CLONE" | sort)

# src_of PATH [CLONE]: print the clone file that the project path PATH comes
# from.
src_of() { echo "${2:-$CLONE}/seed/${1#.claude/}"; }

pass() {
  PASSED=$((PASSED + 1))
  echo "PASS: $*"
}

fail() {
  FAILED=$((FAILED + 1))
  echo "FAIL: $*"
  if [ -f "$OUT" ]; then
    echo "  installer exit status $RC; its output was:"
    sed 's/^/  | /' "$OUT"
  fi
}

# check DESCRIPTION COMMAND...: pass when COMMAND succeeds.
check() {
  _desc=$1
  shift
  if "$@"; then pass "$_desc"; else fail "$_desc"; fi
}

newrepo() {
  git -c init.defaultBranch=main init -q "$1" && commit_all "$1"
}

commit_all() {
  git -C "$1" add -A && git -C "$1" -c commit.gpgsign=false commit -q --allow-empty -m test
}

# make_clone DIR: copy what the installer needs of the snapshot into DIR,
# which is not a git repository.
make_clone() {
  mkdir -p "$1"
  cp -R "$CLONE/bin" "$CLONE/scripts" "$CLONE/seed" "$CLONE/seed-sources" "$CLONE/conventions" "$1/"
}

# regenerate CLONE: run the generator in CLONE, so that its seed is current.
regenerate() { sh "$1/scripts/build-seed.sh" >/dev/null; }

is_clean() { [ -z "$(git -C "$1" status --porcelain)" ]; }
out_has() { grep -F -q -- "$1" "$OUT"; }
out_lacks() { ! grep -F -q -- "$1" "$OUT"; }
rc_is() { [ "$RC" -eq "$1" ]; }
rc_fails() { [ "$RC" -ne 0 ]; }

# run DIR ARGS...: run the installer in DIR with no terminal.
run() {
  _dir=$1
  shift
  (cd "$_dir" && "$SH" "$INSTALLER" "$@") </dev/null >"$OUT" 2>&1
  RC=$?
}

# run_input INPUT DIR ARGS...: run the installer in DIR with INPUT on its
# standard input, which is still not a terminal.
run_input() {
  _in=$1
  _dir=$2
  shift 2
  (cd "$_dir" && printf '%s' "$_in" | "$SH" "$INSTALLER" "$@") >"$OUT" 2>&1
  RC=$?
}

# run_with INSTALLER DIR ARGS...: run another copy of the installer.
run_with() {
  _inst=$1
  _dir=$2
  shift 2
  (cd "$_dir" && "$SH" "$_inst" "$@") </dev/null >"$OUT" 2>&1
  RC=$?
}

# all_owned_installed DIR [CLONE]: every file CLONE ships is in DIR, as it is
# in CLONE, and recorded.
all_owned_installed() {
  for _p in $(owned_of "${2:-$CLONE}"); do
    cmp -s "$(src_of "$_p" "${2:-}")" "$1/$_p" || return 1
    grep -q "^owned [0-9a-f]* $_p\$" "$1/$REC" || return 1
  done
}

# others_installed DIR SUBJECT [CLONE]: every file CLONE ships outside
# SUBJECT is in DIR, as it is in CLONE, and recorded.
others_installed() {
  for _p in $(owned_of "${3:-$CLONE}"); do
    case $_p in
      "$RULES/$2"/*) ;;
      *)
        cmp -s "$(src_of "$_p" "${3:-}")" "$1/$_p" || return 1
        grep -q "^owned [0-9a-f]* $_p\$" "$1/$REC" || return 1
        ;;
    esac
  done
}

recorded_hash() { sed -n "s|^owned \([0-9a-f]*\) $2\$|\1|p" "$1/$REC"; }
# recorded_all DIR PATH...: every PATH has an owned line in DIR's record.
recorded_all() {
  _d=$1
  shift
  for _p in "$@"; do
    grep -q " $_p\$" "$_d/$REC" || return 1
  done
}
# owned_in_order RECORD: the owned lines of RECORD are in order of path.
owned_in_order() { grep '^owned ' "$1" | sort -c -k 3; }
# out_lacks_line -e PATTERN...: no line of the output matches a PATTERN.
out_lacks_line() { ! grep "$@" "$OUT"; }
not_recorded() { ! grep -q " $2\$" "$1/$REC"; }
# tree_sum DIR: print a checksum of every file and link in DIR outside .git.
# find hands each name to the checksum itself, so a name that holds a newline
# is never split; the sort only has to give the same order on the same tree.
tree_sum() {
  (cd "$1" && find . -path ./.git -prune -o \
    -type f -exec sh -c 'for f; do printf "%s " "$f"; cksum <"$f"; done' sh {} + -o \
    -type l -exec sh -c 'for f; do printf "%s -> %s\n" "$f" "$(readlink "$f")"; done' sh {} +) |
    LC_ALL=C sort
}
# installed_files DIR: print every file under DIR/.claude, sorted.
installed_files() { (cd "$1" && find .claude -type f | sed 's|^\./||' | LC_ALL=C sort); }

# 1. A first install.
R=$TMP/r1
newrepo "$R"
run "$R" "$R"
check "1. a first install exits 0" rc_is 0
check "1. a first install writes every rule file and the guide, and records each" all_owned_installed "$R"
check "1. a first install writes the pointer rule" test -f "$R/$RULES/overview.md"
check "1. a first install writes only the shipped files and the record" test "$(installed_files "$R")" = "$(printf '%s\n%s\n' "$OWNED" "$REC" | LC_ALL=C sort)"
check "1. the record names the repository" grep -q '^# github.com/stimothy/code-conventions\. Do not edit it\.$' "$R/$REC"
check "1. the record names the clone's commit" grep -q "^commit $(git -C "$CLONE" rev-parse HEAD)\$" "$R/$REC"
check "1. the record has a version line" grep -q '^version [A-Za-z0-9._+-]*$' "$R/$REC"
check "1. the record holds only comments, version, commit and owned lines" test -z "$(grep -v -e '^#' -e '^version ' -e '^commit ' -e '^owned ' "$R/$REC")"
check "1. the plan says it is a first install" out_has "this is a first install"
check "1. a first install leaves no temporary record behind" test ! -e "$R/$REC.tmp"
check "1. a first install announces each subject but general" out_has "new      subject databases, installed by default; leave it out with --without databases"
check "1. ... with the globs of its rules" out_has "             databases/queries.md loads for **/*.{ts,"
check "1. ... and each other subject" out_has "new      subject web-apps, installed by default; leave it out with --without web-apps"
check "1. ... but not general, which cannot be left out" out_lacks "new      subject general"
check "1. the record leaves no subject out" test -z "$(grep '^without' "$R/$REC")"

# 2. A second run changes nothing.
commit_all "$R"
run "$R" "$R"
check "2. a second run exits 0" rc_is 0
check "2. a second run leaves git status clean" is_clean "$R"
check "2. a second run says there is nothing to do" out_has "nothing to do"
check "2. a second run does not rewrite the record" out_lacks "record   $REC"
check "2. a second run says that nothing changed" out_has "Done. Nothing changed."
check "2. a second run announces no subject, as the record owns files of each" out_lacks "new      subject"

# 3. An update after a convention changed, one was removed and a subject was
# removed, from a clone that is not a git checkout.
C2=$TMP/clone2
make_clone "$C2"
R=$TMP/r3a
R2=$TMP/r3b
newrepo "$R"
newrepo "$R2"
run_with "$C2/bin/code-conventions" "$R" "$R"
check "3. a clone that is not a git checkout records the version unknown" grep -q '^version unknown$' "$R/$REC"
check "3. ... and the commit unknown" grep -q '^commit unknown$' "$R/$REC"
commit_all "$R"
run_with "$C2/bin/code-conventions" "$R2" "$R2"
echo "A local edit." >>"$R2/$RULES/web-apps/theming.md"
commit_all "$R2"
before=$(recorded_hash "$R" "$RULES/general/naming.md")
echo "A change in the newer version." >>"$C2/conventions/general/naming.md"
echo "A change in the newer version." >>"$C2/conventions/general/directories.md"
rm "$C2/conventions/web-apps/theming.md" "$C2/conventions/databases/queries.md"
rmdir "$C2/conventions/databases"
grep -v -e '^web-apps/theming\.md ' -e '^databases/queries\.md ' "$C2/seed-sources/scopes.txt" >"$TMP/scopes" &&
  cat "$TMP/scopes" >"$C2/seed-sources/scopes.txt"
regenerate "$C2"
cp "$C2/seed/rules/code-conventions/general/directories.md" "$R/$RULES/general/directories.md"
commit_all "$R"
run_with "$C2/bin/code-conventions" "$R" "$R"
check "3. an update exits 0" rc_is 0
check "3. a rule file as installed is updated to the newer version" cmp -s "$C2/seed/rules/code-conventions/general/naming.md" "$R/$RULES/general/naming.md"
check "3. ... the plan says so" out_has "update   $RULES/general/naming.md (unchanged since it was installed)"
check "3. ... and its recorded hash changes" test "$(recorded_hash "$R" "$RULES/general/naming.md")" != "$before"
check "3. a file already identical to the newer version is adopted" out_has "adopt    $RULES/general/directories.md"
check "3. ... and nothing is reported as kept" out_lacks "Kept, not overwritten"
check "3. a removed convention's rule file is deleted" test ! -e "$R/$RULES/web-apps/theming.md"
check "3. ... the plan says so" out_has "delete   $RULES/web-apps/theming.md"
check "3. ... and it leaves the record" not_recorded "$R" "$RULES/web-apps/theming.md"
check "3. a removed subject's rule file is deleted" test ! -e "$R/$RULES/databases/queries.md"
check "3. ... and its folder, now empty, is removed" test ! -e "$R/$RULES/databases"
check "3. a folder that still holds rule files stays" test -f "$R/$RULES/web-apps/components.md"
check "3. the project then holds exactly the newer version" all_owned_installed "$R" "$C2"
commit_all "$R"
run_with "$C2/bin/code-conventions" "$R" "$R"
check "3. a run after the update has nothing to do" out_has "nothing to do"
run_with "$C2/bin/code-conventions" "$R2" "$R2"
check "3. a removed rule file that was edited is kept" grep -q '^A local edit.$' "$R2/$RULES/web-apps/theming.md"
check "3. ... and reported" out_has "keep     $RULES/web-apps/theming.md (no longer shipped, but edited"
check "3. ... and not also as a file the installer never wrote" out_lacks "leave    $RULES/web-apps/theming.md"
check "3. ... and the report says it is still recorded" out_has "Kept, though code-conventions no longer installs them, because they were edited"
check "3. ... and it stays in the record" grep -q "^owned [0-9a-f]* $RULES/web-apps/theming.md\$" "$R2/$REC"
check "3. ... and the record's owned lines stay in order of path" owned_in_order "$R2/$REC"
check "3. ... and its folder stays" test -d "$R2/$RULES/web-apps"

# 4. An edited installed file is kept and reported, now and on the next run.
R=$TMP/r4
newrepo "$R"
run "$R" "$R"
commit_all "$R"
before=$(recorded_hash "$R" "$RULES/general/naming.md")
echo "A local edit." >>"$R/$RULES/general/naming.md"
run "$R" "$R"
check "4. an edited file: exits 0" rc_is 0
check "4. an edited file is kept" grep -q '^A local edit.$' "$R/$RULES/general/naming.md"
check "4. an edited file is reported" out_has "ask      $RULES/general/naming.md (edited since it was installed"
check "4. an edited file keeps its old hash in the record" test "$(recorded_hash "$R" "$RULES/general/naming.md")" = "$before"
check "4. the report names the file to compare with" out_has "$RULES/general/naming.md (this version: $CLONE/seed/rules/code-conventions/general/naming.md)"
check "4. the report points to a rule file of the project's own" out_has "outside $RULES/"
run "$R" "$R"
check "4. an edited file is still kept on the next run" grep -q '^A local edit.$' "$R/$RULES/general/naming.md"
check "4. an edited file is still reported on the next run" out_has "Kept, not overwritten"
run_input 'y
y
y
' "$R" "$R"
check "4. with no terminal, a y on the input does not overwrite an edited file" grep -q '^A local edit.$' "$R/$RULES/general/naming.md"

# 5. Files in the installed folders that the installer never wrote.
R=$TMP/r5
newrepo "$R"
mkdir -p "$R/$RULES/general" "$R/.claude/code-conventions"
echo "The project's own naming rule." >"$R/$RULES/general/naming.md"
echo "The project's own rule." >"$R/$RULES/general/my-rule.md"
echo "The project's own notes." >"$R/.claude/code-conventions/notes.md"
commit_all "$R"
run "$R" "$R"
check "5. files never installed: exits 0" rc_is 0
check "5. a file at a shipped path that was never installed is kept" grep -q "^The project's own naming rule.\$" "$R/$RULES/general/naming.md"
check "5. ... and reported" out_has "ask      $RULES/general/naming.md (code-conventions did not install it"
check "5. ... and not recorded" not_recorded "$R" "$RULES/general/naming.md"
check "5. ... and not also reported as a file the installer does not ship" out_lacks "leave    $RULES/general/naming.md"
check "5. a file in the rules folder that is not shipped is left as it is" grep -q "^The project's own rule.\$" "$R/$RULES/general/my-rule.md"
check "5. ... and reported in the plan" out_has "leave    $RULES/general/my-rule.md"
check "5. ... and in the report, which says where a rule of the project's own goes" out_has ".claude/rules/code-conventions-local.md"
check "5. ... and not recorded" not_recorded "$R" "$RULES/general/my-rule.md"
check "5. a file in the guide's folder that is not shipped is left as it is" grep -q "^The project's own notes.\$" "$R/.claude/code-conventions/notes.md"
check "5. ... and reported" out_has "leave    .claude/code-conventions/notes.md"
check "5. the other files are installed" cmp -s "$(src_of "$RULES/general/types.md")" "$R/$RULES/general/types.md"
commit_all "$R"
run "$R" "$R"
check "5. on the next run, the file not shipped is still left and reported" out_has "leave    $RULES/general/my-rule.md"
check "5. ... and the run changes nothing" is_clean "$R"

# 6. A project's own rule file beside the installed folder is never touched.
R=$TMP/r6
newrepo "$R"
mkdir -p "$R/.claude/rules"
echo "The project's own deviations." >"$R/.claude/rules/code-conventions-local.md"
commit_all "$R"
run "$R" "$R"
check "6. a project's own file beside the folder: exits 0" rc_is 0
check "6. ... it is left as it was" grep -q "^The project's own deviations.\$" "$R/.claude/rules/code-conventions-local.md"
check "6. ... it is not recorded" not_recorded "$R" .claude/rules/code-conventions-local.md
check "6. ... it is not reported" out_lacks "code-conventions-local.md"
commit_all "$R"
run "$R" "$R"
check "6. ... and a second run changes nothing" is_clean "$R"

# 7. A folder copied by hand before the first run.
R=$TMP/r7a
newrepo "$R"
mkdir -p "$R/.claude/rules"
cp -R "$CLONE/seed/rules/code-conventions" "$R/.claude/rules/"
commit_all "$R"
run "$R" "$R"
check "7. a current copy by hand: exits 0" rc_is 0
check "7. ... every copied file is adopted" out_has "adopt    $RULES/general/naming.md (already identical"
check "7. ... nothing is reported as kept" out_lacks "Kept, not overwritten"
check "7. ... the guide is written" out_has "write    $GUIDE"
check "7. ... and everything is installed and recorded" all_owned_installed "$R"
R=$TMP/r7b
newrepo "$R"
mkdir -p "$R/.claude/rules"
cp -R "$CLONE/seed/rules/code-conventions" "$R/.claude/rules/"
echo "An older wording." >>"$R/$RULES/general/naming.md"
echo "A convention an older version had." >"$R/$RULES/general/old-topic.md"
commit_all "$R"
run "$R" "$R"
check "7. an older copy by hand: exits 0" rc_is 0
check "7. ... an identical file is adopted" out_has "adopt    $RULES/general/types.md"
check "7. ... a file that differs is kept" grep -q '^An older wording.$' "$R/$RULES/general/naming.md"
check "7. ... and reported as not installed" out_has "ask      $RULES/general/naming.md (code-conventions did not install it"
check "7. ... an extra file is left and reported" out_has "leave    $RULES/general/old-topic.md"
check "7. ... and is still there" test -f "$R/$RULES/general/old-topic.md"
rm -rf "${R:?}/$RULES"
run "$R" "$R"
check "7. once the copy is deleted, a run installs everything" all_owned_installed "$R"

# 8. A stale seed is refused.
C3=$TMP/clone3
make_clone "$C3"
R=$TMP/r8
newrepo "$R"
run_with "$C3/bin/code-conventions" "$R" "$R"
commit_all "$R"
echo "A change not carried into the seed." >>"$C3/conventions/general/naming.md"
before=$(tree_sum "$R")
run_with "$C3/bin/code-conventions" "$R" "$R"
check "8. a stale seed stops the run" rc_is 1
check "8. ... and says why" out_has "the generator's check failed in the clone, for the reason above"
check "8. ... and to regenerate the seed when the check says it is not current" out_has "If the check says that the seed is not current or that the sources are not valid, update the clone to a release, or run scripts/build-seed.sh there and commit seed/."
check "8. ... with the generator's own words" out_has "seed/rules/code-conventions/general/naming.md is not current"
check "8. ... and nothing is written" test "$(tree_sum "$R")" = "$before"
run_with "$C3/bin/code-conventions" "$R" --dry-run "$R"
check "8. ... and --dry-run stops too" rc_is 1
R=$TMP/r8b
newrepo "$R"
run_with "$C3/bin/code-conventions" "$R" "$R"
check "8. a stale seed stops a first install" rc_is 1
check "8. ... and nothing is written" test ! -e "$R/.claude"
regenerate "$C3"
echo "web-apps/extra.md always" >>"$C3/seed-sources/scopes.txt"
run_with "$C3/bin/code-conventions" "$R" "$R"
check "8. sources the generator finds not valid stop the run" rc_is 1
check "8. ... and nothing is written" test ! -e "$R/.claude"
# A check that fails for a reason outside the seed is not taken for a stale
# seed.
(cd "$R" && TMPDIR=$TMP/no-such-folder "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "8. a generator's check that cannot make its temporary folder stops the run" rc_is 1
check "8. ... with the generator's reason" out_has "cannot make a temporary folder"
check "8. ... and says that the check failed, for that reason" out_has "the generator's check failed in the clone, for the reason above"
check "8. ... and not that the seed is stale" out_lacks "seed is stale"
check "8. ... and nothing is written" test ! -e "$R/.claude"

# 9. An invalid or tampered record stops the run before anything is written or
# deleted.
R=$TMP/r9
newrepo "$R"
echo "A file of the project." >"$R/README.md"
echo "Outside." >"$TMP/sentinel.md"
mkdir -p "$R/.claude/rules" "$R/.claude/code-conventions"
echo "The project's own deviations." >"$R/.claude/rules/code-conventions-local.md"
echo "The War Table's rule." >"$R/.claude/rules/documentation.md"
echo "Notes." >"$R/.claude/code-conventions/notes.md"
echo '{}' >"$R/.claude/settings.json"
run "$R" "$R"
commit_all "$R"
cp "$R/$REC" "$TMP/good-record"
h_of() { git -C "$R" hash-object --no-filters "$1"; }
h_sentinel=$(h_of "$TMP/sentinel.md")
h_readme=$(h_of "$R/README.md")
h_local=$(h_of "$R/.claude/rules/code-conventions-local.md")
h_doc=$(h_of "$R/.claude/rules/documentation.md")
h_notes=$(h_of "$R/.claude/code-conventions/notes.md")
h_settings=$(h_of "$R/.claude/settings.json")
# bad_record LABEL LINE: add LINE to the good record and check the run stops.
bad_record() {
  { cat "$TMP/good-record" && printf '%s\n' "$2"; } >"$R/$REC"
  rm "$R/$RULES/general/naming.md"
  run "$R" "$R"
  check "9. a record holding $1 stops the run" rc_is 1
  check "9. ... and says the record is not valid" out_has "is not valid"
  check "9. ... and nothing is written: a missing rule file stays missing" test ! -e "$R/$RULES/general/naming.md"
  check "9. ... and nothing is deleted" test -f "$TMP/sentinel.md" -a -f "$R/README.md" -a -f "$R/.claude/rules/code-conventions-local.md" -a -f "$R/.claude/rules/documentation.md" -a -f "$R/.claude/code-conventions/notes.md" -a -f "$R/.claude/settings.json"
  git -C "$R" checkout -q -- .
}
bad_record "an absolute owned path" "owned $h_sentinel $TMP/sentinel.md"
bad_record "an owned path with .." "owned $h_sentinel $RULES/../../../../sentinel.md"
bad_record "an owned path with ." "owned $h_local $RULES/./x.md"
bad_record "an owned path with a double slash, which would name a shipped file" "owned $(grep "^owned .* $RULES/general/types.md\$" "$TMP/good-record" | cut -d' ' -f2) $RULES//general/types.md"
bad_record "an owned path outside .claude/" "owned $h_readme README.md"
bad_record "a project's own file beside the rules folder" "owned $h_local .claude/rules/code-conventions-local.md"
bad_record "the rules folder itself" "owned $h_local $RULES"
bad_record "the rules folder with a trailing slash" "owned $h_local $RULES/"
bad_record "the War Table's rule" "owned $h_doc .claude/rules/documentation.md"
bad_record "another file in the guide's folder" "owned $h_notes .claude/code-conventions/notes.md"
bad_record "the record itself" "owned $h_notes $REC"
bad_record "a settings file" "owned $h_settings .claude/settings.json"
bad_record "a path with a space" "owned $h_local $RULES/general/a b.md"
bad_record "an unknown line" "delete README.md"
check "9. ... and says to update the clone" out_has "update the clone"
bad_record "a without line with no subject" "without "
check "9. ... and says the subject is not a plain name" out_has "the subject is not a plain name"
bad_record "a without line with a path" "without ../general"
bad_record "a without line naming a rule file" "without general/naming.md"
bad_record "a without line with a space" "without data bases"
bad_record "a without line starting with a dot" "without .claude"
bad_record "a without line that leaves general out" "without general"
check "9. ... and says general cannot be left out" out_has "general cannot be left out"
bad_record "a subject left out twice" "without databases${nl}without databases"
check "9. ... and says it is listed twice" out_has "the subject is listed twice"
bad_record "a path of a subject left out that differs from a shipped one only by case" "without databases${nl}owned $h_local $RULES/databases/Queries.md"
bad_record "an empty version" "version "
bad_record "a War Table seed line" "seed docs/README.md"
bad_record "a path listed twice" "$(grep "^owned .* $RULES/general/types.md\$" "$TMP/good-record")"
bad_record "a hash that is not hexadecimal" "owned $(echo "$h_local" | tr 'a-f' 'g-l') $RULES/general/x.md"
bad_record "a hash of the wrong length" "owned abc123 $RULES/general/x.md"
bad_record "an owned line with no path" "owned $h_local"
check "9. ... and says the line needs a path" out_has "an owned line needs a hash and a path"
bad_record "a version that is not a plain word" "version v1 and more"
bad_record "a path that differs from a shipped one only by case" "owned $h_local $RULES/general/Naming.md"
sed 's/$/'"$(printf '\r')"'/' "$TMP/good-record" >"$R/$REC"
run "$R" "$R"
check "9. a record with Windows line endings stops the run" rc_is 1
check "9. ... and names the cause and the remedy" out_has ".claude/** -text"
check "9. ... and the command that checks only the two folders out again" out_has "'git rm -r -q --cached -- $RULES .claude/code-conventions && git checkout HEAD -- $RULES .claude/code-conventions'"
check "9. ... and does not suggest removing the record" out_lacks "remove it"
git -C "$R" checkout -q -- .
run "$R" "$R"
check "9. the good record still works" out_has "Done. Nothing changed."
# A without line for a subject this version does not ship is valid and kept,
# and leaves nothing else out, whatever it names.
for s in old-subject overview.md Databases; do
  { cat "$TMP/good-record" && echo "without $s"; } >"$R/$REC"
  rm "$R/$RULES/general/naming.md"
  run "$R" "$R"
  check "9. a without line for $s, a subject this version does not ship: exits 0" rc_is 0
  check "9. ... it is reported" out_has "without  $s (the record leaves it out; this version has no such subject, and the record keeps it)"
  check "9. ... it stays in the record" grep -q "^without $s\$" "$R/$REC"
  check "9. ... and it leaves nothing out" all_owned_installed "$R"
  check "9. ... and nothing is deleted" test -f "$TMP/sentinel.md" -a -f "$R/README.md" -a -f "$R/.claude/rules/code-conventions-local.md" -a -f "$R/.claude/rules/documentation.md" -a -f "$R/.claude/code-conventions/notes.md" -a -f "$R/.claude/settings.json"
  git -C "$R" checkout -q -- .
done
# A record whose last line has no newline is read whole.
printf '%s' "$(cat "$TMP/good-record")" >"$R/$REC"
run "$R" "$R"
check "9. a record whose last line has no newline: exits 0" rc_is 0
check "9. ... and its last line is read: nothing is adopted" out_lacks "adopt    "
git -C "$R" checkout -q -- .
# A 64-digit hash, as a repository with SHA-256 objects writes, is valid.
sed "s|^owned [0-9a-f]* $RULES/general/types.md\$|owned $(printf '%064d' 0) $RULES/general/types.md|" "$TMP/good-record" >"$R/$REC"
run "$R" "$R"
check "9. a record with a 64-digit hash is valid" rc_is 0
check "9. ... and the file it names is adopted" out_has "adopt    $RULES/general/types.md"
git -C "$R" checkout -q -- .

# 10. Refusals.
mkdir "$TMP/plain"
run "$TMP/plain" "$TMP/plain"
check "10. a folder that is not a git repository is refused" rc_is 1
check "10. ... by name" out_has "is not in a git work tree"
check "10. ... and nothing is written there" test ! -e "$TMP/plain/.claude"
R=$TMP/r10
newrepo "$R"
mkdir "$R/sub"
run "$R/sub"
check "10. a subfolder of a git repository is refused" rc_is 1
check "10. ... by name" out_has "is not the top level of its git work tree"
check "10. ... and nothing is written in the subfolder or the repository" test ! -e "$R/sub/.claude" -a ! -e "$R/.claude"
git -c init.defaultBranch=main init -q "$HOME"
run "$HOME"
check "10. the home directory is refused" rc_is 1
check "10. ... by name" out_has "refusing to install into the home directory"
check "10. ... and nothing is written there" test ! -e "$HOME/.claude"
ln -s "$HOME" "$TMP/home-link"
run "$TMP" "$TMP/home-link"
check "10. a symbolic link to the home directory is refused" out_has "refusing to install into the home directory"
run "$TMP" --dry-run /
check "10. / is refused" rc_is 1
check "10. ... by name" out_has "refusing to install into /"
(unset HOME && cd "$R" && "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "10. with HOME unset, the run stops" rc_is 1
check "10. ... and says why" out_has "HOME is not set"
(cd "$R" && HOME='' "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "10. with HOME empty, the run stops" out_has "HOME is not set"
(cd "$R" && HOME=home "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "10. with HOME relative, the run stops" out_has "HOME is not set"
(cd "$R" && HOME=$TMP/no-such-home "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "10. with HOME not a folder, the run stops" out_has "is not a folder code-conventions can enter"
check "10. ... and nothing is written" test ! -e "$R/.claude"
(cd "$TMP/plain" && GIT_DIR=$R/.git "$SH" "$INSTALLER" "$TMP/plain") </dev/null >"$OUT" 2>&1
RC=$?
check "10. GIT_DIR naming another repository does not make a plain folder one" out_has "is not in a git work tree"
check "10. ... and nothing is written there" test ! -e "$TMP/plain/.claude"
run "$R" "$TMP/no-such-project"
check "10. a project path that does not exist is refused" rc_is 1
check "10. ... by name" out_has "$TMP/no-such-project is not a folder"
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 10. a project folder that cannot be entered (running as root)"
else
  mkdir "$TMP/locked"
  chmod 000 "$TMP/locked"
  run "$R" "$TMP/locked"
  chmod 755 "$TMP/locked"
  check "10. a project folder that cannot be entered is refused" rc_is 1
  check "10. ... by name" out_has "cannot enter $TMP/locked"
fi
C7=$TMP/clone-self
make_clone "$C7"
newrepo "$C7"
run_with "$C7/bin/code-conventions" "$C7"
check "10. the clone itself, as the default project, is refused" rc_is 1
check "10. ... by name" out_has "which is the clone of the code conventions"
check "10. ... and nothing is written there" test ! -e "$C7/.claude"
run_with "$C7/bin/code-conventions" "$TMP" "$C7"
check "10. the clone itself, given by path, is refused" out_has "which is the clone of the code conventions"
check "10. ... and the clone stays clean" is_clean "$C7"
run "$R" --force "$R"
check "10. an unknown option is a usage error" rc_is 2
check "10. ... by name" out_has "unknown option: --force"
run "$R" "$R" "$R"
check "10. a second project is a usage error" rc_is 2
check "10. ... by name" out_has "only one project can be given"
run "$R" ""
check "10. an empty project path is a usage error" rc_is 2
check "10. ... by name" out_has "the project path is empty"
run "$R" --help
check "10. --help exits 0" rc_is 0
check "10. ... and prints the usage" out_has "code-conventions [--dry-run] [--without <subject>]... [--with <subject>]..."
check "10. ... and nothing is written" test ! -e "$R/.claude"
# usage_refused LABEL TEXT ARGS...: a run with ARGS and the project is a usage
# error that says TEXT and writes nothing.
usage_refused() {
  _label=$1
  _text=$2
  shift 2
  run "$R" "$@" "$R"
  check "10. $_label is a usage error" rc_is 2
  check "10. ... and says why" out_has "$_text"
  check "10. ... and nothing is written" test ! -e "$R/.claude"
}
usage_refused "--without general" "general cannot be left out" --without general
usage_refused "--without general with --dry-run" "general cannot be left out" --dry-run --without general
subjects=$(cd "$CLONE/seed/rules/code-conventions" && for d in */; do printf '%s\n' "${d%/}"; done | LC_ALL=C sort | tr '\n' ' ')
usage_refused "--without a subject the clone does not have" "this version of the code conventions has no subject nosuch; its subjects are: ${subjects% }" --without nosuch
usage_refused "--with a subject the clone does not have" "has no subject nosuch" --with nosuch
usage_refused "the same subject given to --without and --with" "databases is given to both --without and --with" --without databases --with databases
usage_refused "the same subject given to --with and --without" "databases is given to both --without and --with" --with databases --without web-apps --without databases
usage_refused "an empty subject" "the subject given to --without is not a plain name" --without ""
usage_refused "a subject with a space" "is not a plain name" --without "data bases"
usage_refused "a subject with a slash" "is not a plain name" --without ../databases
usage_refused "a subject starting with a dot" "is not a plain name" --without .databases
usage_refused "a subject starting with a dash" "is not a plain name" --without -databases
usage_refused "a subject with a newline" "is not a plain name" --without "data${nl}bases"
usage_refused "--with a subject that is not a plain name" "the subject given to --with is not a plain name" --with ../databases
run "$R" --without
check "10. --without with no subject is a usage error" rc_is 2
check "10. ... and says why" out_has "--without needs a subject"
run "$R" "$R" --with
check "10. --with with no subject is a usage error" rc_is 2
check "10. ... and says why" out_has "--with needs a subject"
check "10. ... and nothing is written" test ! -e "$R/.claude"

# 11. A clone the installer will not install from.
C4=$TMP/clone4
make_clone "$C4"
rm "$C4/scripts/build-seed.sh"
R=$TMP/r11
newrepo "$R"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "11. a clone without the generator is refused" out_has "does not look like a clone"
# The other cases stub the generator's check, so that the installer's own
# guards are tested and not the generator's.
printf '#!/bin/sh\nexit 0\n' >"$C4/scripts/build-seed.sh"
mv "$C4/seed/code-conventions/README.md" "$C4/guide.md"
ln -s ../../guide.md "$C4/seed/code-conventions/README.md"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "11. a guide in the clone that is a link is refused" out_has "is missing or is not a regular file"
check "11. ... and nothing is written" test ! -e "$R/.claude"
rm "$C4/seed/code-conventions/README.md"
mv "$C4/guide.md" "$C4/seed/code-conventions/README.md"
# seed_refused LABEL TEXT: the run from C4 stops with TEXT and writes nothing.
seed_refused() {
  run_with "$C4/bin/code-conventions" "$R" "$R"
  check "11. a clone whose seed holds $1 is refused" rc_is 1
  check "11. ... and says why" out_has "$2"
  check "11. ... and nothing is written" test ! -e "$R/.claude"
}
ln -s naming.md "$C4/seed/rules/code-conventions/general/link.md"
seed_refused "a symbolic link" "holds a symbolic link"
check "11. ... and names it" out_has "  seed/rules/code-conventions/general/link.md"
rm "$C4/seed/rules/code-conventions/general/link.md"
echo "A rule." >"$C4/seed/rules/code-conventions/general/a rule.md"
seed_refused "a name with a space" "holds a symbolic link"
rm "$C4/seed/rules/code-conventions/general/a rule.md"
echo "A rule." >"$C4/seed/rules/code-conventions/general/evil${nl}naming.md"
seed_refused "a name with a newline" "holds a symbolic link"
rm "$C4/seed/rules/code-conventions/general/evil${nl}naming.md"
mv "$C4/seed/code-conventions" "$C4/guide-folder"
ln -s ../guide-folder "$C4/seed/code-conventions"
seed_refused "a guide folder that is a link" "the clone's seed/code-conventions is a symbolic link"
rm "$C4/seed/code-conventions"
mv "$C4/guide-folder" "$C4/seed/code-conventions"
mv "$C4/seed/rules/code-conventions" "$C4/rules-folder"
mkdir "$C4/seed/rules/code-conventions"
seed_refused "no rule file" "holds no rule file"
ln -s ../../../README.md "$C4/seed/rules/code-conventions/x.md"
seed_refused "only a symbolic link" "holds a symbolic link"
check "11. ... and names it" out_has "  seed/rules/code-conventions/x.md"
rm "$C4/seed/rules/code-conventions/x.md"
rmdir "$C4/seed/rules/code-conventions"
mv "$C4/rules-folder" "$C4/seed/rules/code-conventions"
mkfifo "$C4/seed/rules/code-conventions/general/pipe.md"
seed_refused "a FIFO" "holds a symbolic link"
rm "$C4/seed/rules/code-conventions/general/pipe.md"
mkdir "$C4/seed/rules/code-conventions/-x"
echo "A rule." >"$C4/seed/rules/code-conventions/-x/rule.md"
seed_refused "a subject whose name starts with a dash" "seed/rules/code-conventions/-x is not a plain subject name"
rm -r "$C4/seed/rules/code-conventions/-x"
# link_seed_folder DIR: replace the clone's DIR with a link to a copy of it,
# check the run is refused, and put DIR back.
link_seed_folder() {
  mv "$C4/$1" "$C4/moved-folder"
  ln -s "$C4/moved-folder" "$C4/$1"
  seed_refused "a $1 that is a link" "the clone's $1 is a symbolic link"
  rm "$C4/$1"
  mv "$C4/moved-folder" "$C4/$1"
}
link_seed_folder seed
link_seed_folder seed/rules
link_seed_folder seed/rules/code-conventions
mv "$C4/seed/rules/code-conventions" "$C4/moved-folder"
echo "Not a folder." >"$C4/seed/rules/code-conventions"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "11. a clone whose seed/rules/code-conventions is a file is refused" out_has "does not look like a clone"
rm "$C4/seed/rules/code-conventions"
mv "$C4/moved-folder" "$C4/seed/rules/code-conventions"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "11. the same clone, repaired, installs" rc_is 0
R=$TMP/r11b
newrepo "$R"
rm -rf "$C4/seed/code-conventions"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "11. a clone with no guide folder is refused" out_has "does not look like a clone"
mkdir "$C4/seed/code-conventions"
cp "$CLONE/seed/code-conventions/README.md" "$C4/seed/code-conventions/"
C10=$TMP/clone-nobin
make_clone "$C10"
mv "$C10/bin" "$C10/tools"
run_with "$C10/tools/code-conventions" "$R" "$R"
check "11. an installer outside bin/ of a clone is refused" out_has "does not look like a clone"
check "11. ... and nothing is written" test ! -e "$R/.claude"
if [ "$(id -u)" -ne 0 ]; then
  chmod 000 "$C4/seed/rules/code-conventions/general"
  run_with "$C4/bin/code-conventions" "$R" "$R"
  chmod 755 "$C4/seed/rules/code-conventions/general"
  check "11. a clone whose rules folder cannot be listed is refused" out_has "cannot list the clone's seed/rules/code-conventions/"
  check "11. ... and nothing is written" test ! -e "$R/.claude"
fi
# Without git on the PATH, the run stops at once. The shell under test is
# linked too, so that the case runs under any shell.
mkdir "$TMP/nogit"
for t in sh dash "$SH" cat sed awk find sort cmp wc ls mkdir cp rm rmdir mv readlink printf tr dirname; do
  [ ! -e "$TMP/nogit/${t##*/}" ] || continue
  if p=$(command -v "$t") && [ -x "$p" ]; then ln -s "$p" "$TMP/nogit/${t##*/}"; fi
done
(cd "$R" && PATH=$TMP/nogit "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "11. without git, the run stops" rc_is 1
check "11. ... and says why" out_has "git is required"
check "11. ... and nothing is written" test ! -e "$R/.claude"

# 12. A symbolic link at one of the installer's folders stops the run, whether
# it leads inside the project or out of it.
for d in .claude .claude/rules $RULES .claude/code-conventions $RULES/general; do
  R=$TMP/r12-$(echo "$d" | tr ./ __)
  newrepo "$R"
  mkdir -p "$R/elsewhere" "$R/$(dirname "$d")"
  echo "A file of the project." >"$R/elsewhere/keep.txt"
  ln -s "$(echo "$d" | sed 's|[^/]*/|../|g; s|[^/]*$||')elsewhere" "$R/$d"
  commit_all "$R"
  before=$(tree_sum "$R")
  run "$R" "$R"
  check "12. a first install with $d linked inside the project stops" rc_is 1
  case $d in
    "$RULES"/*) check "12. ... and says why" out_has "refusing to touch $d/" ;;
    *) check "12. ... and says why" out_has "refusing to install: $d is a symbolic link" ;;
  esac
  check "12. ... and names the link" out_has "$d is a symbolic link"
  check "12. ... and nothing is written" test "$(tree_sum "$R")" = "$before"
  run "$R" --dry-run "$R"
  check "12. ... and --dry-run stops too" rc_is 1
done
# A subject folder linked out of the project, to files identical to the ones
# shipped, is refused before anything is read through it.
R=$TMP/r12-identical
newrepo "$R"
mkdir -p "$R/$RULES" "$TMP/outside-general"
cp "$CLONE"/seed/rules/code-conventions/general/* "$TMP/outside-general/"
ln -s "$TMP/outside-general" "$R/$RULES/general"
commit_all "$R"
run "$R" "$R"
check "12. a subject folder linked to identical files out of the project is refused" rc_is 1
check "12. ... and says why" out_has "$RULES/general is a symbolic link"
check "12. ... and nothing is recorded" test ! -e "$R/$REC"
R=$TMP/r12-out
newrepo "$R"
mkdir "$TMP/outside1"
ln -s "$TMP/outside1" "$R/.claude"
run "$R" "$R"
check "12. a .claude link out of the project is refused" rc_is 1
check "12. ... and nothing is written through it" test -z "$(ls -A "$TMP/outside1")"
R=$TMP/r12-rerun
newrepo "$R"
run "$R" "$R"
commit_all "$R"
mv "$R/$RULES/web-apps" "$R/web-apps-copy"
ln -s ../../../web-apps-copy "$R/$RULES/web-apps"
before=$(tree_sum "$R")
run "$R" "$R"
check "12. a re-run with a subject folder linked inside the project stops" rc_is 1
check "12. ... and nothing is written" test "$(tree_sum "$R")" = "$before"

# A file where a folder of the installer's belongs.
R=$TMP/r12-notdir
newrepo "$R"
mkdir -p "$R/$RULES"
echo "Not a folder." >"$R/$RULES/general"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "12. a file where a subject folder belongs stops the run" rc_is 1
check "12. ... and says why" out_has "$RULES/general is not a folder"
check "12. ... and nothing is written" test "$(tree_sum "$R")" = "$before"
R=$TMP/r12-recdir
newrepo "$R"
mkdir -p "$R/$REC"
echo "Inside." >"$R/$REC/keep.txt"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "12. a folder at the record's path stops the run" rc_is 1
check "12. ... and says why" out_has "refusing to touch $REC: it is not a regular file"
check "12. ... and nothing is written" test "$(tree_sum "$R")" = "$before"

# A tampered record never makes the installer delete through a link: the run
# stops first.
R=$TMP/r12-delete
newrepo "$R"
echo "A file of the project." >"$R/README.md"
run "$R" "$R"
commit_all "$R"
ln -s ../../.. "$R/$RULES/up"
echo "owned $(git -C "$R" hash-object --no-filters "$R/README.md") $RULES/up/README.md" >>"$R/$REC"
commit_all "$R"
run "$R" "$R"
check "12. a record owning a file through a link stops the run" rc_is 1
check "12. ... and says why" out_has "$RULES/up is a symbolic link"
check "12. ... and the file it leads to is never deleted" grep -q '^A file of the project.$' "$R/README.md"

# A tampered record never makes the installer read through a link out of the
# project, even for a file it would only keep.
R=$TMP/r12-read
newrepo "$R"
run "$R" "$R"
commit_all "$R"
mkdir "$TMP/outside5"
echo "Outside." >"$TMP/outside5/x.md"
ln -s "$TMP/outside5" "$R/$RULES/away"
echo "owned 0123456789abcdef0123456789abcdef01234567 $RULES/away/x.md" >>"$R/$REC"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "12. a record owning a file through a link out of the project stops the run" rc_is 1
check "12. ... and says why" out_has "$RULES/away is a symbolic link"
check "12. ... and nothing is written" test "$(tree_sum "$R")" = "$before"

# A file that a version no longer ships and that is now a link is kept.
R=$TMP/r12-retired-link
newrepo "$R"
echo "A file of the project." >"$R/keep.md"
run "$R" "$R"
ln -s ../../../keep.md "$R/$RULES/old.md"
echo "owned $(git -C "$R" hash-object --no-filters "$R/keep.md") $RULES/old.md" >>"$R/$REC"
commit_all "$R"
run "$R" "$R"
check "12. a dropped file that is now a link: the run goes ahead" rc_is 0
check "12. ... the link is kept and reported" out_has "keep     $RULES/old.md (no longer shipped; code-conventions never deletes a link"
check "12. ... the link stays" test -L "$R/$RULES/old.md"
check "12. ... the report says why" out_has "code-conventions never deletes one"
check "12. ... and the record keeps its line" grep -q "^owned [0-9a-f]* $RULES/old.md\$" "$R/$REC"
check "12. ... in order of path, among the shipped files" owned_in_order "$R/$REC"
check "12. ... and the file it leads to stays" grep -q '^A file of the project.$' "$R/keep.md"

# A link at a rule file's own path.
R=$TMP/r12-file
newrepo "$R"
echo "Outside." >"$TMP/outside2.md"
mkdir -p "$R/$RULES/general"
ln -s "$TMP/outside2.md" "$R/$RULES/general/naming.md"
cp "$CLONE/seed/rules/code-conventions/general/types.md" "$R/types-copy.md"
ln -s ../../../../types-copy.md "$R/$RULES/general/types.md"
commit_all "$R"
run "$R" "$R"
check "12. a link at a rule file's path: the install goes ahead" rc_is 0
check "12. ... the link is kept and reported" out_has "keep     $RULES/general/naming.md (not a regular file"
check "12. ... nothing is written through it" grep -q '^Outside.$' "$TMP/outside2.md"
check "12. ... it is not recorded" not_recorded "$R" "$RULES/general/naming.md"
check "12. ... a link to an identical file is never adopted" not_recorded "$R" "$RULES/general/types.md"
check "12. ... and the link stays a link" test -L "$R/$RULES/general/types.md"

# A record, or its temporary file, that is a link.
R=$TMP/r12-record
newrepo "$R"
: >"$TMP/outside3.txt"
mkdir -p "$R/.claude/code-conventions"
ln -s "$TMP/outside3.txt" "$R/$REC"
run "$R" "$R"
check "12. a record that is a link out of the project is refused" rc_is 1
check "12. ... and nothing is written through it" test ! -s "$TMP/outside3.txt"
check "12. ... and nothing else is written" test ! -e "$R/$RULES"
R=$TMP/r12-tmp
newrepo "$R"
run "$R" "$R"
commit_all "$R"
: >"$TMP/outside4.txt"
ln -s "$TMP/outside4.txt" "$R/$REC.tmp"
rm "$R/$RULES/general/naming.md"
run "$R" "$R"
check "12. a temporary record that is a link is refused" rc_is 1
check "12. ... and nothing is written through it" test ! -s "$TMP/outside4.txt"
check "12. ... and nothing else is written" test ! -e "$R/$RULES/general/naming.md"
R=$TMP/r12-hard
newrepo "$R"
run "$R" "$R"
commit_all "$R"
grep -v " $RULES/general/naming.md\$" "$R/$REC" >"$TMP/record-hard"
cat "$TMP/record-hard" >"$R/$REC"
ln "$R/$REC" "$R/$REC.tmp"
run "$R" "$R"
check "12. a temporary record hard-linked to the record: the run goes ahead" rc_is 0
check "12. ... and leaves no temporary record behind" test ! -e "$R/$REC.tmp"
check "12. ... and saves the whole record" grep -q " $RULES/general/naming.md\$" "$R/$REC"
check "12. ... and does not report the temporary record as a file it never wrote" out_lacks "leave    $REC.tmp"

# 13. --dry-run writes nothing.
R=$TMP/r13
newrepo "$R"
run "$R" --dry-run "$R"
check "13. --dry-run exits 0" rc_is 0
check "13. --dry-run prints the plan" out_has "write    $RULES/general/naming.md"
check "13. --dry-run says it asks and writes nothing" out_has "Plan (dry run: nothing will be asked or written):"
check "13. --dry-run says it wrote nothing" out_has "Dry run: nothing was written."
check "13. --dry-run writes nothing" test ! -e "$R/.claude"
run "$R" "$R"
commit_all "$R"
echo "A local edit." >>"$R/$RULES/general/naming.md"
rm "$R/$RULES/general/types.md"
echo "Mine." >"$R/$RULES/general/mine.md"
before=$(tree_sum "$R")
run "$R" --dry-run "$R"
check "13. --dry-run on an installed project shows the plan" out_has "write    $RULES/general/types.md"
check "13. ... and changes nothing" test "$(tree_sum "$R")" = "$before"

# 14. A project that also has the War Table's files.
R=$TMP/r14
newrepo "$R"
mkdir -p "$R/.claude/rules" "$R/.claude/war-table" "$R/.claude/agents"
echo "The War Table's rule." >"$R/.claude/rules/documentation.md"
echo "The project's own documentation rule." >"$R/.claude/rules/documentation-project.md"
echo "The War Table's guide." >"$R/.claude/war-table/README.md"
printf '%s\n' "version v1.0.2" "owned 0123456789abcdef0123456789abcdef01234567 .claude/rules/documentation.md" >"$R/.claude/war-table/installed.txt"
echo "The scout." >"$R/.claude/agents/scout.md"
echo '{}' >"$R/.claude/settings.json"
echo "# Instructions" >"$R/CLAUDE.md"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "14. with the War Table's files: exits 0" rc_is 0
check "14. ... every rule file is installed" all_owned_installed "$R"
check "14. ... the War Table's files and the project's own are untouched" test "$(tree_sum "$R" | grep -v -e "^\./$RULES/" -e "^\./\.claude/code-conventions/")" = "$before"
check "14. ... none of them is recorded" test -z "$(grep -e documentation -e war-table -e agents -e settings -e CLAUDE "$R/$REC" | grep -v '^#')"
check "14. ... none of them is reported" out_lacks "documentation"
commit_all "$R"
run "$R" "$R"
check "14. ... and a second run changes nothing" is_clean "$R"

# 15. The version recorded from a tagged clone, and the mark for changes.
C5=$TMP/clone5
make_clone "$C5"
newrepo "$C5"
git -C "$C5" tag v9.9.9
R=$TMP/r15
newrepo "$R"
run_with "$C5/bin/code-conventions" "$R" "$R"
check "15. a tagged clone records its tag" grep -q '^version v9.9.9$' "$R/$REC"
check "15. ... and its full commit" grep -q "^commit $(git -C "$C5" rev-parse HEAD)\$" "$R/$REC"
commit_all "$R"
echo "An untracked file." >"$C5/untracked.txt"
run_with "$C5/bin/code-conventions" "$R" "$R"
check "15. a clone with uncommitted changes records the -dirty mark" grep -q '^version v9.9.9-dirty$' "$R/$REC"
check "15. ... and a run that changes only the version rewrites the record" out_has "record   $REC"
rm "$C5/untracked.txt"
git -C "$C5" tag -d v9.9.9 >/dev/null
git -C "$C5" tag 'v9#odd'
run_with "$C5/bin/code-conventions" "$R" "$R"
check "15. a version that is not a plain word is recorded as unknown" grep -q '^version unknown$' "$R/$REC"
git -C "$C5" tag -d 'v9#odd' >/dev/null
git -C "$C5" tag v9.9.9
git -C "$C5" config status.showUntrackedFiles no
echo "An untracked file." >"$C5/untracked.txt"
run_with "$C5/bin/code-conventions" "$R" "$R"
check "15. the -dirty mark, even when the clone's git hides untracked files" grep -q '^version v9.9.9-dirty$' "$R/$REC"
rm "$C5/untracked.txt"
# A copy of the clone inside another repository records no version of it.
O=$TMP/outer
newrepo "$O"
git -C "$O" tag v0.0.1-outer
make_clone "$O/vendor/cc"
R=$TMP/r15b
newrepo "$R"
run_with "$O/vendor/cc/bin/code-conventions" "$R" "$R"
check "15. a copy of the clone inside another repository records the version unknown" grep -q '^version unknown$' "$R/$REC"
check "15. ... and the commit unknown" grep -q '^commit unknown$' "$R/$REC"
# A clone with no commit yet records no version either.
C9=$TMP/clone-nocommit
make_clone "$C9"
git -c init.defaultBranch=main init -q "$C9"
R=$TMP/r15c
newrepo "$R"
run_with "$C9/bin/code-conventions" "$R" "$R"
check "15. a clone with no commit records the version unknown" grep -q '^version unknown$' "$R/$REC"
check "15. ... and the commit unknown" grep -q '^commit unknown$' "$R/$REC"

# 16. A project path with a space, reached through a link to the installer
# and with the project defaulting to the current directory.
R="$TMP/my project"
newrepo "$R"
mkdir "$TMP/bin"
ln -s "$INSTALLER" "$TMP/bin/code-conventions"
run_with "$TMP/bin/code-conventions" "$R"
check "16. a path with a space: exits 0" rc_is 0
check "16. a path with a space: every file is installed" all_owned_installed "$R"
commit_all "$R"
run_with "$TMP/bin/code-conventions" "$R"
check "16. a path with a space: a second run leaves git status clean" is_clean "$R"
C8=$TMP/clone-linked
make_clone "$C8"
mkdir -p "$TMP/tools/bin"
ln -s ../../clone-linked/bin/code-conventions "$TMP/tools/bin/cc"
R=$TMP/r16b
newrepo "$R"
run_with "$TMP/tools/bin/cc" "$R" "$R"
check "16. through a relative link to the installer: exits 0" rc_is 0
check "16. ... and installs from the clone the link leads to" out_has "from $C8"
check "16. ... and every file is installed" all_owned_installed "$R" "$C8"
# A shell that looks up the name of a script on the PATH, as macOS sh does,
# hands the installer a bare name, which it looks up on the PATH itself. dash
# does not look the name up, so it cannot run the installer this way.
# shellcheck disable=SC2016 # the probe prints its own $0 when it runs
printf '%s\n' 'echo "$0"' >"$TMP/tools/bin/cc-probe"
chmod +x "$TMP/tools/bin/cc-probe"
if [ "$(cd "$R" && PATH="$TMP/tools/bin:$PATH" "$SH" cc-probe 2>/dev/null)" = cc-probe ]; then
  R=$TMP/r16c
  newrepo "$R"
  (cd "$R" && PATH="$TMP/tools/bin:$PATH" "$SH" cc "$R") </dev/null >"$OUT" 2>&1
  RC=$?
  check "16. found on the PATH by a bare name: exits 0" rc_is 0
  check "16. ... and installs from the clone the link leads to" out_has "from $C8"
  check "16. ... and every file is installed" all_owned_installed "$R" "$C8"
else
  echo "SKIP: 16. found on the PATH by a bare name ($SH does not look a script up on the PATH)"
fi

# 17. An unreadable record stops the run with its own message.
R=$TMP/r17
newrepo "$R"
run "$R" "$R"
commit_all "$R"
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 17. an unreadable record (running as root, which can read it anyway)"
else
  chmod 000 "$R/$REC"
  run "$R" "$R"
  chmod 644 "$R/$REC"
  check "17. an unreadable record stops the run" rc_is 1
  check "17. ... and says it cannot read the record" out_has "cannot read the install record"
  check "17. ... and nothing is written" is_clean "$R"
fi

# 18. Names the installer cannot show in the installed folders are counted,
# left as they are, and never mistaken for an installed file.
R=$TMP/r18
newrepo "$R"
run "$R" "$R"
commit_all "$R"
echo "A rule." >"$R/$RULES/general/my rule.md"
echo "A rule." >"$R/$RULES/general/evil${nl}naming.md"
mkdir "$R/$RULES/odd folder"
echo "A rule." >"$R/$RULES/odd folder/inside.md"
before=$(tree_sum "$R")
run "$R" "$R"
check "18. odd names: exits 0" rc_is 0
check "18. ... they are counted, a folder once" out_has "leave    3 entries whose names hold characters"
check "18. ... and the report says how to list them" out_has "find $RULES .claude/code-conventions -name"
check "18. ... nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
check "18. ... and no name is read as a path" out_lacks "leave    .claude"
check "18. ... nothing below an odd name is read" out_lacks "inside.md"
echo "Changed." >"$R/$RULES/general/evil${nl}naming.md"
check "18. ... (the test's own sum sees a change to a name with a newline)" test "$(tree_sum "$R")" != "$before"

# 19. A file a version drops is deleted only when git tracks it.
C6=$TMP/clone6
make_clone "$C6"
R=$TMP/r19a
R2=$TMP/r19b
newrepo "$R"
newrepo "$R2"
echo ".claude/" >"$R2/.gitignore"
commit_all "$R2"
run_with "$C6/bin/code-conventions" "$R" "$R"
run_with "$C6/bin/code-conventions" "$R2" "$R2"
rm "$C6/conventions/web-apps/theming.md"
grep -v '^web-apps/theming\.md ' "$C6/seed-sources/scopes.txt" >"$TMP/scopes" &&
  cat "$TMP/scopes" >"$C6/seed-sources/scopes.txt"
regenerate "$C6"
for r in "$R" "$R2"; do
  case $r in
    "$R") how="untracked" ;;
    *) how="ignored" ;;
  esac
  run_with "$C6/bin/code-conventions" "$r" "$r"
  check "19. a dropped file that git does not track ($how): exits 0" rc_is 0
  check "19. ... it is kept" test -f "$r/$RULES/web-apps/theming.md"
  check "19. ... the plan says why" out_has "kept because git does not track it"
  check "19. ... the report says what to do" out_has "could not be restored from git"
  check "19. ... and it is not also reported as a file the installer never wrote" out_lacks "leave    $RULES/web-apps/theming.md"
  check "19. ... the record keeps its line" grep -q "^owned [0-9a-f]* $RULES/web-apps/theming.md\$" "$r/$REC"
  before=$(tree_sum "$r")
  run_with "$C6/bin/code-conventions" "$r" "$r"
  check "19. ... a second run says the same" out_has "kept because git does not track it"
  check "19. ... and changes nothing" test "$(tree_sum "$r")" = "$before"
done
git -C "$R" add "$RULES/web-apps/theming.md"
run_with "$C6/bin/code-conventions" "$R" "$R"
check "19. once git tracks it, the dropped file is deleted" test ! -e "$R/$RULES/web-apps/theming.md"
check "19. ... and its line leaves the record" not_recorded "$R" "$RULES/web-apps/theming.md"

# 20. The project's git configuration cannot make the installer start a
# program, such as a file system monitor.
R=$TMP/r20
newrepo "$R"
run "$R" "$R"
echo "A rule an older version shipped." >"$R/$RULES/older.md"
echo "owned $(git -C "$R" hash-object --no-filters "$R/$RULES/older.md") $RULES/older.md" >>"$R/$REC"
commit_all "$R"
printf '#!/bin/sh\ntouch "%s"\n' "$TMP/fsmonitor-ran" >"$TMP/fsmonitor.sh"
chmod +x "$TMP/fsmonitor.sh"
git -C "$R" config core.fsmonitor "$TMP/fsmonitor.sh"
run "$R" "$R"
git -C "$R" config --unset core.fsmonitor
check "20. a project with core.fsmonitor set: the run goes ahead" out_has "delete   $RULES/older.md"
check "20. ... and the monitor never runs" test ! -e "$TMP/fsmonitor-ran"

# 21. A file the record owns that is no longer shipped and already gone is
# forgotten, once.
R=$TMP/r21
newrepo "$R"
run "$R" "$R"
echo "owned 0123456789abcdef0123456789abcdef01234567 $RULES/gone.md" >>"$R/$REC"
commit_all "$R"
run "$R" "$R"
check "21. a dropped file already gone: exits 0" rc_is 0
check "21. ... the plan says it is forgotten" out_has "forget   $RULES/gone.md (no longer shipped, and already gone)"
check "21. ... and it leaves the record" not_recorded "$R" "$RULES/gone.md"
commit_all "$R"
run "$R" "$R"
check "21. ... and the next run has nothing to do" out_has "nothing to do"

# 22. A file or folder in the installed folders that cannot be read stops the
# run.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 22. unreadable files (running as root, which can read them anyway)"
else
  R=$TMP/r22a
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  chmod 000 "$R/$RULES/general/naming.md"
  run "$R" "$R"
  chmod 644 "$R/$RULES/general/naming.md"
  check "22. an installed file that cannot be read stops the run" rc_is 1
  check "22. ... and says why" out_has "cannot hash"
  check "22. ... and nothing is written" is_clean "$R"
  R=$TMP/r22b
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  mkdir "$R/$RULES/mine"
  echo "Mine." >"$R/$RULES/mine/rule.md"
  chmod 000 "$R/$RULES/mine"
  run "$R" "$R"
  chmod 755 "$R/$RULES/mine"
  check "22. a folder in the rules folder that cannot be listed stops the run" rc_is 1
  check "22. ... and says why" out_has "cannot list $RULES"
fi

# 23. The seed keeps Unix line endings in every checkout of the clone, also
# where git converts line endings.
for f in seed/rules/code-conventions/overview.md seed/code-conventions/README.md; do
  check "23. .gitattributes gives $f Unix line endings" test "$(git -C "$CLONE" check-attr eol -- "$f")" = "$f: eol: lf"
done
R=$TMP/r23
mkdir "$R"
cp -R "$CLONE/seed" "$CLONE/.gitattributes" "$R/"
git -c init.defaultBranch=main init -q "$R" && git -C "$R" config core.autocrlf true && git -C "$R" config core.safecrlf false && commit_all "$R"
rm -rf "$R/seed"
git -C "$R" checkout -q -- seed
check "23. a checkout with core.autocrlf=true writes the seed's files with no carriage return" test -z "$(grep -r -l "$(printf '\r')" "$R/seed")"
check "23. ... (the test's checkout wrote the seed)" test -f "$R/seed/rules/code-conventions/overview.md"

# 24. GIT_ICASE_PATHSPECS cannot make the check that git tracks a dropped file
# match a sibling whose name differs only in case.
C7=$TMP/clone7
make_clone "$C7"
R=$TMP/r24
newrepo "$R"
run_with "$C7/bin/code-conventions" "$R" "$R"
rm "$C7/conventions/web-apps/theming.md"
grep -v '^web-apps/theming\.md ' "$C7/seed-sources/scopes.txt" >"$TMP/scopes" &&
  cat "$TMP/scopes" >"$C7/seed-sources/scopes.txt"
regenerate "$C7"
blob=$(git -C "$R" hash-object -w -- "$R/$RULES/web-apps/theming.md")
git -C "$R" update-index --add --cacheinfo "100644,$blob,$RULES/web-apps/THEMING.md"
(cd "$R" && GIT_ICASE_PATHSPECS=1 "$SH" "$C7/bin/code-conventions" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "24. GIT_ICASE_PATHSPECS=1 with an upper-case sibling only in the index: exits 0" rc_is 0
check "24. ... the untracked dropped file is kept" test -f "$R/$RULES/web-apps/theming.md"
check "24. ... and the plan says git does not track it" out_has "keep     $RULES/web-apps/theming.md (no longer shipped; kept because git does not track it"

# 25. A clone whose seed holds a carriage return, as an older clone checked out
# with Windows line endings does, is refused before anything is planned. The
# generator's check refuses it first. The installer's own guard is then tested
# with that check stubbed, as in 11.
for f in rules/code-conventions/general/naming.md code-conventions/README.md; do
  C8=$TMP/clone8
  rm -rf "$C8"
  make_clone "$C8"
  sed 's/$/'"$(printf '\r')"'/' "$C8/seed/$f" >"$TMP/crlf-seed" && cat "$TMP/crlf-seed" >"$C8/seed/$f"
  R=$TMP/r25
  rm -rf "$R"
  newrepo "$R"
  before=$(tree_sum "$R")
  run_with "$C8/bin/code-conventions" "$R" "$R"
  check "25. a seed file with carriage returns ($f): the generator's check refuses it" rc_is 1
  check "25. ... and names the file" out_has "build-seed: seed/$f"
  check "25. ... and writes nothing" test "$(tree_sum "$R")" = "$before"
  printf '#!/bin/sh\nexit 0\n' >"$C8/scripts/build-seed.sh"
  for how in "" --dry-run; do
    run_with "$C8/bin/code-conventions" "$R" $how "$R"
    check "25. a seed file with carriage returns ($f${how:+, $how}): exits 1" rc_is 1
    check "25. ... and names the file" out_has "the clone's seed/$f holds a carriage return"
    check "25. ... and says how to check the seed out again" out_has "'git rm -r -q --cached -- seed && git checkout HEAD -- seed'"
    check "25. ... and writes nothing" test "$(tree_sum "$R")" = "$before"
  done
done

# 26. Subjects left out with --without and brought back with --with, and the
# announcement of a new subject.
R=$TMP/r26a
newrepo "$R"
run "$R" --without databases "$R"
check "26. a first install with --without databases: exits 0" rc_is 0
check "26. ... the subject is not installed" test ! -e "$R/$RULES/databases"
check "26. ... every other file is installed" others_installed "$R" databases
check "26. ... the plan says it is left out from now on" out_has "without  databases (left out from now on; bring it back with --with databases)"
check "26. ... and does not announce it" out_lacks "new      subject databases"
check "26. ... but announces the other subject" out_has "new      subject web-apps"
check "26. ... the record leaves it out" grep -q '^without databases$' "$R/$REC"
check "26. ... in a line between the commit and the owned lines" test "$(grep -v '^#' "$R/$REC" | sed -n 3p)" = "without databases"
check "26. ... and owns none of its files" not_recorded "$R" "$RULES/databases/queries.md"
commit_all "$R"
run "$R" "$R"
check "26. a plain re-run keeps the subject out" test ! -e "$R/$RULES/databases"
check "26. ... says so" out_has "without  databases (left out; bring it back with --with databases)"
check "26. ... announces no subject" out_lacks "new      subject"
check "26. ... changes nothing" out_has "Done. Nothing changed."
check "26. ... and the record still leaves it out" grep -q '^without databases$' "$R/$REC"
check "26. ... and does not bring it back" out_lacks "with     databases"
run "$R" --without databases "$R"
check "26. --without a subject already left out: exits 0" rc_is 0
check "26. ... the record leaves it out once" test "$(grep -c '^without databases$' "$R/$REC")" -eq 1
check "26. ... and changes nothing" out_has "Done. Nothing changed."
run "$R" "$R"
check "26. ... and the next plain run changes nothing" out_has "Done. Nothing changed."
run "$R" --with web-apps "$R"
check "26. --with a subject that is not left out changes nothing" out_has "Done. Nothing changed."
before=$(tree_sum "$R")
run "$R" --dry-run --with databases "$R"
check "26. --dry-run --with databases: exits 0" rc_is 0
check "26. ... the plan brings it back" out_has "with     databases (brought back)"
check "26. ... and writes its rule" out_has "write    $RULES/databases/queries.md"
check "26. ... without announcing it" out_lacks "new      subject databases"
check "26. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
run "$R" --with databases "$R"
check "26. --with databases: exits 0" rc_is 0
check "26. ... installs the subject" all_owned_installed "$R"
check "26. ... and the record no longer leaves it out" test -z "$(grep '^without' "$R/$REC")"
commit_all "$R"
run "$R" "$R"
check "26. ... and the next run changes nothing" out_has "Done. Nothing changed."

# A subject left out later: its files are handled as files no longer shipped.
R=$TMP/r26b
newrepo "$R"
run "$R" "$R"
commit_all "$R"
echo "A local edit." >>"$R/$RULES/web-apps/theming.md"
git -C "$R" add -A
git -C "$R" rm -q --cached "$RULES/web-apps/testing.md"
git -C "$R" -c commit.gpgsign=false commit -q -m test
before=$(tree_sum "$R")
run "$R" --dry-run --without web-apps "$R"
check "26. --dry-run --without web-apps on an installed project: exits 0" rc_is 0
check "26. ... the plan deletes its unchanged, tracked file" out_has "delete   $RULES/web-apps/components.md (its subject web-apps is left out, and unchanged since it was installed)"
check "26. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
run "$R" --without web-apps "$R"
check "26. --without web-apps on an installed project: exits 0" rc_is 0
check "26. ... an unchanged, tracked file of it is deleted" test ! -e "$R/$RULES/web-apps/components.md"
check "26. ... and leaves the record" not_recorded "$R" "$RULES/web-apps/components.md"
check "26. ... an edited file of it is kept" grep -q '^A local edit.$' "$R/$RULES/web-apps/theming.md"
check "26. ... and reported" out_has "keep     $RULES/web-apps/theming.md (its subject web-apps is left out, but edited since it was installed)"
check "26. ... an untracked file of it is kept" cmp -s "$CLONE/seed/rules/code-conventions/web-apps/testing.md" "$R/$RULES/web-apps/testing.md"
check "26. ... and reported" out_has "keep     $RULES/web-apps/testing.md (its subject web-apps is left out; kept because git does not track it"
check "26. ... the report says code-conventions no longer installs them" out_has "Kept, though code-conventions no longer installs them, because they were edited"
check "26. ... both stay in the record" recorded_all "$R" "$RULES/web-apps/theming.md" "$RULES/web-apps/testing.md"
check "26. ... which leaves the subject out" grep -q '^without web-apps$' "$R/$REC"
check "26. ... and the other subjects stay installed" others_installed "$R" web-apps
cp "$CLONE/seed/rules/code-conventions/web-apps/components.md" "$R/$RULES/web-apps/components.md"
commit_all "$R"
run "$R" "$R"
check "26. a file put back into a subject left out is left as it is" test -f "$R/$RULES/web-apps/components.md"
check "26. ... and reported" out_has "leave    $RULES/web-apps/components.md (code-conventions did not install it, and its subject web-apps is left out)"
check "26. ... the untracked file, now tracked, is deleted" test ! -e "$R/$RULES/web-apps/testing.md"
check "26. ... and the plan says so" out_has "delete   $RULES/web-apps/testing.md (its subject web-apps is left out"
commit_all "$R"
run "$R" --with web-apps "$R"
check "26. --with web-apps after it was left out: exits 0" rc_is 0
check "26. ... the plan brings it back" out_has "with     web-apps (brought back)"
check "26. ... the copy identical to this version is adopted" out_has "adopt    $RULES/web-apps/components.md"
check "26. ... the edited file is kept and reported" out_has "ask      $RULES/web-apps/theming.md (edited since it was installed"
check "26. ... the deleted file is written again" cmp -s "$CLONE/seed/rules/code-conventions/web-apps/testing.md" "$R/$RULES/web-apps/testing.md"
check "26. ... and the record no longer leaves it out" test -z "$(grep '^without' "$R/$REC")"
R=$TMP/r26c
newrepo "$R"
run "$R" "$R"
commit_all "$R"
run "$R" --without databases "$R"
check "26. a subject left out whose files are unchanged leaves no folder behind" test ! -e "$R/$RULES/databases"
check "26. ... and the rest stays installed" others_installed "$R" databases

# A symbolic link at the folder of a subject left out stops the run.
R=$TMP/r26d
newrepo "$R"
run "$R" --without web-apps "$R"
mkdir "$R/elsewhere"
echo "A file of the project." >"$R/elsewhere/keep.txt"
ln -s ../../../elsewhere "$R/$RULES/web-apps"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "26. a link at the folder of a subject left out stops the run" rc_is 1
check "26. ... and says why" out_has "$RULES/web-apps is a symbolic link"
check "26. ... and nothing is written" test "$(tree_sum "$R")" = "$before"

# A subject left out that a later version removed stays left out.
R=$TMP/r26e
newrepo "$R"
run "$R" --without databases "$R"
commit_all "$R"
run_with "$C2/bin/code-conventions" "$R" "$R"
check "26. a subject left out that the clone does not have: exits 0" rc_is 0
check "26. ... is reported" out_has "without  databases (the record leaves it out; this version has no such subject, and the record keeps it)"
check "26. ... and kept in the record" grep -q '^without databases$' "$R/$REC"
commit_all "$R"
run_with "$C2/bin/code-conventions" "$R" --with databases "$R"
check "26. ... --with it there is refused" rc_is 2
check "26. ... as a subject the clone does not have" out_has "has no subject databases"
run "$R" "$R"
check "26. ... and back on a version that has it, it is still left out" test ! -e "$R/$RULES/databases"
check "26. ... which the plan says" out_has "without  databases (left out; bring it back with --with databases)"

# A later version that adds a subject announces it. Its name, web, is the start
# of another subject's, web-apps.
C11=$TMP/clone-web
make_clone "$C11"
mkdir "$C11/conventions/web"
printf '%s\n' "# Always" "" "A rule." "" '  - "not-a-glob"' >"$C11/conventions/web/always.md"
printf '%s\n' "# Scoped" "" "A rule." "" "---" '  - "not-a-glob"' >"$C11/conventions/web/scoped.md"
printf '%s\n' "web/always.md always" "web/scoped.md **/*.zz **/zz/**" >>"$C11/seed-sources/scopes.txt"
regenerate "$C11"
R=$TMP/r26f
newrepo "$R"
run "$R" --without web-apps "$R"
commit_all "$R"
before=$(tree_sum "$R")
run_with "$C11/bin/code-conventions" "$R" --dry-run "$R"
check "26. --dry-run from a version with a new subject: exits 0" rc_is 0
check "26. ... announces it" out_has "new      subject web, installed by default; leave it out with --without web"
check "26. ... names its rule that loads always" out_has "             web/always.md loads always"
check "26. ... prints the globs of the other" out_has "             web/scoped.md loads for **/*.zz **/zz/**"
check "26. ... reads only the front matter" out_lacks "not-a-glob"
check "26. ... and lists only the new subject's rules" out_lacks_line -e "^             general/" -e "^             databases/" -e "^             overview.md" -e "^             web-apps/"
check "26. ... announces no subject already installed" out_lacks "new      subject databases"
check "26. ... nor general" out_lacks "new      subject general"
check "26. ... nor a subject left out" out_lacks "new      subject web-apps"
check "26. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
run_with "$C11/bin/code-conventions" "$R" "$R"
check "26. a run from that version announces it too" out_has "new      subject web, installed by default"
check "26. ... and installs it" others_installed "$R" web-apps "$C11"
commit_all "$R"
run_with "$C11/bin/code-conventions" "$R" "$R"
check "26. ... and the next run does not announce it" out_lacks "new      subject"
R=$TMP/r26g
newrepo "$R"
run "$R" "$R"
commit_all "$R"
before=$(tree_sum "$R")
run_with "$C11/bin/code-conventions" "$R" --dry-run "$R"
check "26. --dry-run with web-apps installed: a new subject web is still announced" out_has "new      subject web, installed by default"
check "26. ... with its own rules" out_has "             web/always.md loads always"
check "26. ... and no rule of web-apps" out_lacks_line -e "^             web-apps/"
check "26. ... and web-apps is not announced" out_lacks "new      subject web-apps"
check "26. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
run_with "$C11/bin/code-conventions" "$R" --without web "$R"
check "26. a new subject left out at once: exits 0" rc_is 0
check "26. ... is not installed" test ! -e "$R/$RULES/web"
check "26. ... nor announced" out_lacks "new      subject web"
check "26. ... and the plan says it is left out" out_has "without  web (left out from now on; bring it back with --with web)"

# Subjects given twice, and out of order, are recorded once each, in order.
R=$TMP/r26h
newrepo "$R"
run "$R" --without web-apps --without databases --without web-apps "$R"
check "26. --without web-apps --without databases --without web-apps: exits 0" rc_is 0
check "26. ... records each subject once, in order of name" test "$(grep '^without' "$R/$REC")" = "without databases${nl}without web-apps"

# A seed file of a subject left out is checked for carriage returns too. The
# generator's check, which refuses it first, is stubbed, as in 11.
C12=$TMP/clone-crlf-subject
make_clone "$C12"
printf '#!/bin/sh\nexit 0\n' >"$C12/scripts/build-seed.sh"
f=rules/code-conventions/databases/queries.md
sed 's/$/'"$(printf '\r')"'/' "$C12/seed/$f" >"$TMP/crlf-seed" && cat "$TMP/crlf-seed" >"$C12/seed/$f"
R=$TMP/r26i
newrepo "$R"
run_with "$C12/bin/code-conventions" "$R" --without databases "$R"
check "26. a carriage return in a seed file of a subject left out stops the run" rc_is 1
check "26. ... and names the file" out_has "the clone's seed/$f holds a carriage return"
check "26. ... and writes nothing" test ! -e "$R/.claude"

# 27. An update replaces a file whole, through a temporary file beside it, and
# never writes through the file it replaces.
C13=$TMP/clone-update
make_clone "$C13"
echo "A change in the newer version." >>"$C13/conventions/general/naming.md"
regenerate "$C13"
NAMING=$RULES/general/naming.md
OLD_NAMING=$(src_of "$NAMING")
NEW_NAMING=$(src_of "$NAMING" "$C13")
# installed_project NAME: set R to a new project with this version installed
# and committed, which the newer version in C13 updates.
installed_project() {
  R=$TMP/r27-$1
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
}
# shellcheck disable=SC2012 # ls is the portable way to read a mode
mode_is() { [ "$(ls -ld -- "$1" | cut -c1-10)" = "$2" ]; }
no_tmp_left() { [ -z "$(cd "$1/.claude" && find . -name '*.tmp')" ]; }
naming_is_old() { cmp -s "$OLD_NAMING" "$1/$NAMING"; }
record_unchanged() { git -C "$1" diff --quiet -- "$REC"; }
# standin TOOL MATCH [partial]: put a stand-in for TOOL in $TMP/standin-TOOL,
# which fails when an argument holds MATCH, after writing part of a copy to
# its output when asked to, and otherwise runs the real TOOL.
# shellcheck disable=SC2016 # the stand-in's own variables
standin() {
  _real=$(command -v "$1") || return 1
  mkdir -p "$TMP/standin-$1"
  {
    echo '#!/bin/sh'
    echo 'for a in "$@"; do'
    echo "  case \$a in *'$2'*)"
    if [ -n "${3:-}" ]; then echo '    printf partial'; fi
    echo "    echo '$1: a stand-in failure' >&2; exit 1 ;;"
    echo '  esac'
    echo 'done'
    echo "exec '$_real' \"\$@\""
  } >"$TMP/standin-$1/$1"
  chmod +x "$TMP/standin-$1/$1"
}
# run_standin TOOL DIR [ARGS...]: run the newer version in DIR, with ARGS,
# with the stand-in for TOOL first on the PATH.
run_standin() {
  _tool=$1
  _dir=$2
  shift 2
  (cd "$_dir" && PATH="$TMP/standin-$_tool:$PATH" "$SH" "$C13/bin/code-conventions" "$@" "$_dir") </dev/null >"$OUT" 2>&1
  RC=$?
}

installed_project hardlink
ln "$R/$NAMING" "$TMP/hardlink.md"
chmod 750 "$R/$NAMING"
run_with "$C13/bin/code-conventions" "$R" "$R"
check "27. an update: exits 0" rc_is 0
check "27. ... the file holds the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
check "27. ... a hard link to it made outside the project keeps the old content" cmp -s "$OLD_NAMING" "$TMP/hardlink.md"
check "27. ... the file keeps its permissions" mode_is "$R/$NAMING" -rwxr-x---
check "27. ... and no temporary file is left" no_tmp_left "$R"
check "27. ... and the record is saved" out_has "record   $REC"
# The setuid and sticky bits are not carried, but the execute permissions
# they stand beside are.
for bits in 4750:-rwsr-x---:-rwxr-x--- 1755:-rwxr-xr-t:-rwxr-xr-x; do
  installed_project "bits-${bits%%:*}"
  want=${bits##*:}
  if chmod "${bits%%:*}" "$R/$NAMING" 2>/dev/null && mode_is "$R/$NAMING" "$(echo "$bits" | cut -d: -f2)"; then
    run_with "$C13/bin/code-conventions" "$R" "$R"
    check "27. a file with mode ${bits%%:*}: exits 0" rc_is 0
    check "27. ... and keeps its read, write and execute permissions" mode_is "$R/$NAMING" "$want"
  else
    echo "SKIP: 27. a file with mode ${bits%%:*} (this system does not let the test set it)"
  fi
done
# A file with no execute permission gets its permissions when its new copy is
# created, through the umask, so the copy never has wider ones, and chmod
# then gives them again by the path. The stand-in chmod writes the mode of
# the copy it is given to $TMP/mode-at-chmod before it runs the real chmod.
# The test's own umask is set to one that would give the copy other
# permissions.
mkdir -p "$TMP/standin-chmod-seen"
# shellcheck disable=SC2016 # the stand-in's own variables
{
  echo '#!/bin/sh'
  echo 'for a in "$@"; do'
  echo '  case $a in *"$CC_SEEN_MATCH"*) ls -ld -- "$a" | cut -c1-10 >"$CC_SEEN_OUT" ;; esac'
  echo 'done'
  echo "exec '$(command -v chmod)' \"\$@\""
} >"$TMP/standin-chmod-seen/chmod"
chmod +x "$TMP/standin-chmod-seen/chmod"
CC_SEEN_MATCH=$NAMING.tmp
CC_SEEN_OUT=$TMP/mode-at-chmod
export CC_SEEN_MATCH CC_SEEN_OUT
umask_was=$(umask)
umask 022
installed_project mode600
chmod 600 "$R/$NAMING"
run_standin chmod-seen "$R"
check "27. a file with mode 600: exits 0" rc_is 0
check "27. ... the file holds the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
check "27. ... and keeps its permissions" mode_is "$R/$NAMING" -rw-------
check "27. ... its new copy has them from its creation" test "$(cat "$TMP/mode-at-chmod" 2>/dev/null)" = -rw-------
# Where the folder has a default access control list, which takes the place
# of the umask at a creation, chmod still gives the copy the file's
# permissions. acl_works DIR: succeed when setfacl can give DIR a default
# list that a new file there follows instead of the umask.
acl_works() {
  command -v setfacl >/dev/null 2>&1 || return 1
  setfacl -d -m u::rwx,g::rwx,o::--- "$1" 2>/dev/null || return 1
  : >"$1/acl-probe" || return 1
  mode_is "$1/acl-probe" -rw-rw----
  _ok=$?
  rm -f "$1/acl-probe"
  return "$_ok"
}
installed_project mode600-acl
chmod 600 "$R/$NAMING"
if acl_works "$R/$RULES/general"; then
  run_with "$C13/bin/code-conventions" "$R" "$R"
  check "27. a file with mode 600 in a folder with a default access control list: exits 0" rc_is 0
  check "27. ... the file holds the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
  check "27. ... and keeps its permissions" mode_is "$R/$NAMING" -rw-------
else
  echo "SKIP: 27. a file with mode 600 in a folder with a default access control list (setfacl is missing here, or a default list does not take the place of the umask)"
fi
umask "$umask_was"

# A file that is not writable is refused, not replaced, before anything is
# written: the guide, which the plan writes first, is not written either.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 27. a file that is not writable (running as root, who can write it anyway)"
else
  installed_project readonly
  rm "$R/$GUIDE"
  chmod 444 "$R/$NAMING"
  before=$(tree_sum "$R")
  run_with "$C13/bin/code-conventions" "$R" --dry-run "$R"
  check "27. a file that is not writable: a dry run stops" rc_is 1
  run_with "$C13/bin/code-conventions" "$R" "$R"
  check "27. ... and a run stops" rc_is 1
  check "27. ... and says why" out_has "refusing to touch $NAMING: it is not writable, so code-conventions does not replace it; make it writable first. Nothing was written or deleted."
  check "27. ... nothing is written, the file written before it neither" test "$(tree_sum "$R")" = "$before"
  check "27. ... the file is not replaced" naming_is_old "$R"
  check "27. ... and keeps its permissions" mode_is "$R/$NAMING" -r--r--r--
  check "27. ... and the record is unchanged" record_unchanged "$R"
  chmod 644 "$R/$NAMING"
fi

# Each step of the write that fails stops the run, leaves the file whole and
# removes the temporary file.
# write_fails LABEL TOOL MATCH TEXT [partial [MODE]]: the newer version, with
# TOOL failing on MATCH, stops with TEXT and leaves the file as it was, which
# has MODE when one is given.
write_fails() {
  installed_project "$2"
  if [ -n "${6:-}" ]; then chmod "$6" "$R/$NAMING"; fi
  standin "$2" "$3" "${5:-}"
  run_standin "$2" "$R"
  check "27. $1: the run stops" rc_is 1
  check "27. ... and says why" out_has "cannot write $NAMING: $4"
  check "27. ... and that the record was not saved" out_has "the install record $REC was not saved"
  check "27. ... the file is left whole, as it was" naming_is_old "$R"
  check "27. ... no temporary file is left" no_tmp_left "$R"
  check "27. ... and the record is unchanged" record_unchanged "$R"
}
write_fails "a copy that fails half way" cat "$NEW_NAMING" "the copy failed" partial
check "27. ... (the stand-in cat wrote part of the copy and failed)" out_has "cat: a stand-in failure"
# Only a file with an execute permission is given its permissions by chmod.
write_fails "a chmod that fails" chmod "$NAMING.tmp" "cannot give the new copy the file's permissions" "" 750
write_fails "a move that fails" mv "$NAMING.tmp" "cannot move $NAMING.tmp over it"
write_fails "a folder that cannot be made" mkdir "$RULES/general" "cannot create its folder"
write_fails "permissions that cannot be read" ls "$NAMING" "cannot read its permissions"
installed_project ls-odd
mkdir -p "$TMP/standin-ls-odd"
printf '#!/bin/sh\necho "?????????? 1 someone"\n' >"$TMP/standin-ls-odd/ls"
chmod +x "$TMP/standin-ls-odd/ls"
run_standin ls-odd "$R"
check "27. permissions that ls does not show plainly: the run stops" rc_is 1
check "27. ... and says why" out_has "cannot write $NAMING: cannot read its permissions"
check "27. ... and the file is left as it was" naming_is_old "$R"
# A folder the run would have to write in, but cannot, stops it before
# anything is written: the folder of a file to update, the nearest folder
# that exists of a file to write, and the folder of the record when the run
# changes the record.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 27. folders that are not writable (running as root, who can write them anyway)"
else
  installed_project nofolder
  rm "$R/$GUIDE"
  before=$(tree_sum "$R")
  chmod 555 "$R/$RULES/general"
  run_with "$C13/bin/code-conventions" "$R" "$R"
  chmod 755 "$R/$RULES/general"
  check "27. a folder the temporary file cannot be made in: the run stops" rc_is 1
  check "27. ... and says why" out_has "refusing to touch $NAMING: the folder $RULES/general cannot be written in or entered, and code-conventions must write in it to write this file; give the folder write and execute permission first. Nothing was written or deleted."
  check "27. ... and nothing is written, the file written before it neither" test "$(tree_sum "$R")" = "$before"
  R=$TMP/r27-noclaude
  newrepo "$R"
  mkdir "$R/.claude"
  chmod 555 "$R/.claude"
  run "$R" "$R"
  chmod 755 "$R/.claude"
  check "27. a first install whose .claude folder is not writable: the run stops" rc_is 1
  check "27. ... and names the nearest folder that exists" out_has "refusing to touch $GUIDE: the folder .claude cannot be written in or entered, and code-conventions must write in it to write this file"
  check "27. ... and nothing is written" test -z "$(ls -A "$R/.claude")"
  installed_project norecord
  before=$(tree_sum "$R")
  chmod 555 "$R/.claude/code-conventions"
  run_with "$C13/bin/code-conventions" "$R" "$R"
  chmod 755 "$R/.claude/code-conventions"
  check "27. an update whose record's folder is not writable: the run stops" rc_is 1
  check "27. ... and says why" out_has "refusing to touch $REC: the folder .claude/code-conventions cannot be written in or entered, and code-conventions must write in it to save this file; give the folder write and execute permission first. Nothing was written or deleted."
  check "27. ... and nothing is written" test "$(tree_sum "$R")" = "$before"
  chmod 555 "$R/.claude/code-conventions"
  run "$R" "$R"
  chmod 755 "$R/.claude/code-conventions"
  check "27. ... but a run that leaves the record as it is does not need that folder" rc_is 0
  check "27. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
fi
# A folder that can be written but not entered stops the run too.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 27. a folder that cannot be entered (running as root, who can enter it anyway)"
else
  R=$TMP/r27-norules
  newrepo "$R"
  mkdir -p "$R/.claude/rules"
  chmod 600 "$R/.claude/rules"
  run "$R" "$R"
  chmod 755 "$R/.claude/rules"
  check "27. a first install whose .claude/rules can be written but not entered: the run stops" rc_is 1
  check "27. ... and names the folder" out_has "the folder .claude/rules cannot be written in or entered, and code-conventions must write in it to write this file"
  check "27. ... and the guide, which the plan writes first, is not written" test ! -e "$R/$GUIDE"
  # A kept file does not change the record, so a run that keeps an edited
  # file needs no writable folder for the record.
  R=$TMP/r27-kept-locked
  newrepo "$R"
  run "$R" "$R"
  echo "An edit of the project." >>"$R/$NAMING"
  commit_all "$R"
  before=$(tree_sum "$R")
  chmod 555 "$R/.claude/code-conventions"
  run "$R" "$R"
  chmod 755 "$R/.claude/code-conventions"
  check "27. a run that keeps an edited file, with the record's folder not writable: exits 0" rc_is 0
  check "27. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
fi

# Each step of saving the record that fails stops the run with the
# installer's message, and leaves no temporary record of the run's own.
# record_fails LABEL TOOL MATCH: the newer version, with TOOL failing on
# MATCH, stops because the record was not saved.
record_fails() {
  installed_project "$2-record"
  standin "$2" "$3"
  run_standin "$2" "$R"
  check "27. $1: the run stops" rc_is 1
  check "27. ... and says why" out_has "the files were written, but the install record $REC was not saved. Run code-conventions again."
  check "27. ... no temporary record is left" test ! -e "$R/$REC.tmp" -a ! -L "$R/$REC.tmp"
  check "27. ... and the record is unchanged" record_unchanged "$R"
}
record_fails "a move of the temporary record that fails" mv "$REC.tmp"
record_fails "a folder of the record that cannot be made" mkdir .claude/code-conventions

# standin_after TOOL MATCH COMMAND ARG...: put a stand-in for TOOL in
# $TMP/standin-TOOL, which runs the real TOOL, then runs COMMAND with its two
# or three ARGs when an argument holds MATCH, and exits with the real TOOL's
# status. It changes the project part way through a run. The stand-in's code
# is fixed, and the tool, MATCH, COMMAND and the ARGs reach it through the
# environment, so that no path is ever written into shell code, where a
# quote in TMPDIR would break it. standin_before is the same, but runs
# COMMAND before the real TOOL, and fails without running it when COMMAND
# fails, so that a case whose change did not happen fails too.
standin_after() {
  CC_AFTER_FIRST=0
  standin_around "$@"
}
standin_before() {
  CC_AFTER_FIRST=1
  standin_around "$@"
}
# shellcheck disable=SC2016 # the stand-in's own variables
standin_around() {
  CC_AFTER_REAL=$(command -v "$1") || return 1
  CC_AFTER_MATCH=$2
  CC_AFTER_CMD=$(command -v "$3") || return 1
  shift 3
  CC_AFTER_N=$#
  CC_AFTER_1=$1
  CC_AFTER_2=$2
  CC_AFTER_3=${3-}
  export CC_AFTER_REAL CC_AFTER_MATCH CC_AFTER_CMD CC_AFTER_N CC_AFTER_1 CC_AFTER_2 CC_AFTER_3 \
    CC_AFTER_FIRST
  mkdir -p "$TMP/standin-${CC_AFTER_REAL##*/}"
  {
    echo '#!/bin/sh'
    echo 'rc=0'
    echo '[ "$CC_AFTER_FIRST" = 1 ] || { "$CC_AFTER_REAL" "$@" || rc=$?; }'
    echo 'for a in "$@"; do'
    echo '  case $a in'
    echo '    *"$CC_AFTER_MATCH"*)'
    echo '      if [ "$CC_AFTER_N" = 3 ]; then'
    echo '        "$CC_AFTER_CMD" "$CC_AFTER_1" "$CC_AFTER_2" "$CC_AFTER_3"'
    echo '      else'
    echo '        "$CC_AFTER_CMD" "$CC_AFTER_1" "$CC_AFTER_2"'
    echo '      fi || [ "$CC_AFTER_FIRST" != 1 ] || exit 97'
    echo '      ;;'
    echo '  esac'
    echo 'done'
    echo '[ "$CC_AFTER_FIRST" != 1 ] || { "$CC_AFTER_REAL" "$@" || rc=$?; }'
    echo 'exit $rc'
  } >"$TMP/standin-${CC_AFTER_REAL##*/}/${CC_AFTER_REAL##*/}"
  chmod +x "$TMP/standin-${CC_AFTER_REAL##*/}/${CC_AFTER_REAL##*/}"
}
echo "Mine." >"$TMP/mine.txt"
# A file that appears at the temporary record's path during the run is
# neither written into nor removed.
installed_project appears-file
standin_after mv "$NAMING.tmp" cp "$TMP/mine.txt" "$R/$REC.tmp"
run_standin mv "$R"
check "27. a file that appears at the temporary record's path during the run: the run stops" rc_is 1
check "27. ... and says that the record was not saved" out_has "the install record $REC was not saved"
check "27. ... and the file is left as it was" grep -q '^Mine\.$' "$R/$REC.tmp"
check "27. ... and the record is unchanged" record_unchanged "$R"
# A link that appears there is refused before the record is created, and
# left as it is.
installed_project appears-link
echo "Outside." >"$TMP/outside-record.txt"
standin_after mv "$NAMING.tmp" ln -s "$TMP/outside-record.txt" "$R/$REC.tmp"
run_standin mv "$R"
check "27. a link that appears at the temporary record's path during the run: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $REC.tmp: it is a symbolic link. Files before it may have been written, but the install record $REC was not saved."
check "27. ... the link is left" test -L "$R/$REC.tmp"
check "27. ... and nothing outside is touched" grep -q '^Outside\.$' "$TMP/outside-record.txt"
check "27. ... and the record is unchanged" record_unchanged "$R"
# A link to /dev/null that appears at the temporary path of a file to write
# during the run is opened by the creation, which then refuses it, and is
# left, because this run did not make it.
installed_project appears-devnull
rm "$R/$GUIDE"
standin_after mv "$GUIDE.tmp" ln -s /dev/null "$R/$NAMING.tmp"
run_standin mv "$R"
check "27. a link to /dev/null that appears at a file's temporary path during the run: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: it is a symbolic link. Files before it may have been written, but the install record $REC was not saved."
check "27. ... the link is left" test -L "$R/$NAMING.tmp"
check "27. ... and the file is not replaced" naming_is_old "$R"
# swap_folder FOLDER TARGET: move FOLDER aside and put a symbolic link to
# TARGET in its place, so that a folder on the way becomes a link part way
# through a run.
# shellcheck disable=SC2016 # the script's own variables
printf '#!/bin/sh\nmv -- "$1" "$1.real" && ln -s "$2" "$1"\n' >"$TMP/swap-folder"
chmod +x "$TMP/swap-folder"
is_empty() { [ -d "$1" ] && [ -z "$(ls -A "$1")" ]; }
# A folder on the way to a file's temporary path that becomes a link before
# the file is written is refused before the temporary file is created.
installed_project folder-link-before
rm "$R/$GUIDE"
mkdir "$TMP/folder-before"
standin_after mv "$GUIDE.tmp" "$TMP/swap-folder" "$R/$RULES/general" "$TMP/folder-before"
run_standin mv "$R"
check "27. a folder on the way to a temporary path that becomes a link before the write: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: $RULES/general is a symbolic link. Files before it may have been written"
check "27. ... and nothing is created in the folder it leads to" is_empty "$TMP/folder-before"
# Something that appears at the temporary path when its folder is made, and
# that the creation opens without making it, is refused and left.
installed_project devnull-at-open
standin_after mkdir "$RULES/general" ln -s /dev/null "$R/$NAMING.tmp"
run_standin mkdir "$R"
check "27. a link to /dev/null at the temporary path when the creation opens it: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: it is a symbolic link. Files before it may have been written"
check "27. ... the link is left" test -L "$R/$NAMING.tmp"
check "27. ... and the file is not replaced" naming_is_old "$R"
# A file that appears at the temporary path when its folder is made fails
# the creation, and is neither written into nor removed.
installed_project file-at-open
standin_after mkdir "$RULES/general" cp "$TMP/mine.txt" "$R/$NAMING.tmp"
run_standin mkdir "$R"
check "27. a file that appears at the temporary path when its folder is made: the run stops" rc_is 1
check "27. ... and says why" out_has "cannot write $NAMING: cannot create $NAMING.tmp. Files before it may have been written"
check "27. ... the file is left as it was" grep -q '^Mine\.$' "$R/$NAMING.tmp"
check "27. ... and the file it would replace is not replaced" naming_is_old "$R"
# A folder on the way that becomes a link when it is made is refused right
# after the creation, before anything is written into the new file, which is
# left, because the run cannot tell it from one it did not make.
installed_project folder-link-at-open
mkdir "$TMP/folder-at-open"
standin_after mkdir "$RULES/general" "$TMP/swap-folder" "$R/$RULES/general" "$TMP/folder-at-open"
run_standin mkdir "$R"
check "27. a folder on the way that becomes a link when the temporary file is created: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: $RULES/general is a symbolic link. Files before it may have been written"
check "27. ... and nothing is written into the file created there" test -f "$TMP/folder-at-open/naming.md.tmp" -a ! -s "$TMP/folder-at-open/naming.md.tmp"
# The temporary file is checked after the copy is written into it: before a
# chmod gives it an execute permission, and right before the move, together
# with the file it replaces. A link that replaces either is refused, and
# nothing is done through it.
echo "Outside." >"$TMP/outside-mode.txt"
chmod 600 "$TMP/outside-mode.txt"
installed_project tmp-link-before-chmod
chmod 750 "$R/$NAMING"
standin_after cat "$NEW_NAMING" ln -sf "$TMP/outside-mode.txt" "$R/$NAMING.tmp"
run_standin cat "$R"
check "27. a temporary file replaced by a link after the copy, before its chmod: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: it is a symbolic link. Files before it may have been written"
check "27. ... the permissions of the file the link leads to are unchanged" mode_is "$TMP/outside-mode.txt" -rw-------
check "27. ... and the file is not replaced" naming_is_old "$R"
installed_project tmp-link-before-move
standin_after cat "$NEW_NAMING" ln -sf "$TMP/outside-mode.txt" "$R/$NAMING.tmp"
run_standin cat "$R"
check "27. a temporary file replaced by a link after the copy, before the move: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: it is a symbolic link. Files before it may have been written"
check "27. ... and the file is not replaced" test -f "$R/$NAMING" -a ! -L "$R/$NAMING"
check "27. ... and keeps its content" naming_is_old "$R"
installed_project dest-link-before-move
mkdir "$TMP/folder-dest-1"
standin_after cat "$NEW_NAMING" ln -sf "$TMP/folder-dest-1" "$R/$NAMING"
run_standin cat "$R"
check "27. a file replaced by a link to a folder before the move: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $NAMING: it is a symbolic link. Files before it may have been written"
check "27. ... and nothing lands in the folder" is_empty "$TMP/folder-dest-1"
# The move replaces a link to a folder at the path, and never follows it into
# the folder, for a file and for the record. put_link TARGET PATH replaces
# PATH with a link to TARGET and fails unless the link is then there.
# shellcheck disable=SC2016 # the script's own variables
printf '%s\n' '#!/bin/sh' 'ln -sf -- "$1" "$2" && [ -L "$2" ]' >"$TMP/put-link"
chmod +x "$TMP/put-link"
installed_project dest-link-at-move
mkdir "$TMP/folder-dest-2"
standin_before mv "$NAMING.tmp" "$TMP/put-link" "$TMP/folder-dest-2" "$R/$NAMING"
run_standin mv "$R"
check "27. a file replaced by a link to a folder as it is moved: exits 0" rc_is 0
check "27. ... nothing lands in the folder" is_empty "$TMP/folder-dest-2"
check "27. ... and the file is the newer version, a regular file" test -f "$R/$NAMING" -a ! -L "$R/$NAMING"
check "27. ... with the newer content" cmp -s "$NEW_NAMING" "$R/$NAMING"
installed_project record-link-at-move
mkdir "$TMP/folder-dest-3"
standin_before mv "$REC.tmp" "$TMP/put-link" "$TMP/folder-dest-3" "$R/$REC"
run_standin mv "$R"
check "27. a record replaced by a link to a folder as it is moved: exits 0" rc_is 0
check "27. ... nothing lands in the folder" is_empty "$TMP/folder-dest-3"
check "27. ... and the record is a regular file" test -f "$R/$REC" -a ! -L "$R/$REC"
check "27. ... that records the newer version" test "$(recorded_hash "$R" "$NAMING")" = "$(git hash-object --no-filters "$NEW_NAMING")"
# A file or record that is not a regular file after its move stops the run.
installed_project dest-gone-after-move
standin_after mv "$NAMING.tmp" rm -f "$R/$NAMING"
run_standin mv "$R"
check "27. a file that is missing after its move: the run stops" rc_is 1
check "27. ... and says why" out_has "cannot write $NAMING: it is missing or is not a regular file after the move. Files before it may have been written, but the install record $REC was not saved."
installed_project record-gone-after-move
standin_after mv "$REC.tmp" rm -f "$R/$REC"
run_standin mv "$R"
check "27. a record that is missing after its move: the run stops" rc_is 1
check "27. ... and says why" out_has "the files were written, but the install record $REC is missing or is not a regular file after it was saved."
# A file or record that is a link to a regular file after its move stops the
# run too.
echo "Outside." >"$TMP/outside-regular.txt"
installed_project dest-link-after-move
standin_after mv "$NAMING.tmp" ln -sf "$TMP/outside-regular.txt" "$R/$NAMING"
run_standin mv "$R"
check "27. a file that is a link to a regular file after its move: the run stops" rc_is 1
check "27. ... and says why" out_has "cannot write $NAMING: it is missing or is not a regular file after the move."
installed_project record-link-after-move
standin_after mv "$REC.tmp" ln -sf "$TMP/outside-regular.txt" "$R/$REC"
run_standin mv "$R"
check "27. a record that is a link to a regular file after its move: the run stops" rc_is 1
check "27. ... and says why" out_has "the files were written, but the install record $REC is missing or is not a regular file after it was saved."
# The check after the open of a temporary file looks at what the descriptor
# holds, not only at the path. fifo-at-tmp PATH FIFO puts a link to a new
# FIFO at PATH, at which the creation waits, and then, in the background and
# a second later, puts a regular file holding "Other." at PATH in its place,
# reads the FIFO into FIFO.read, and marks FIFO.done when the FIFO is closed.
# The creation has opened the FIFO, so the path's checks alone would pass.
# shellcheck disable=SC2016 # the script's own variables
printf '%s\n' '#!/bin/sh' 'rm -f "$2" "$2.read" "$2.done"' 'mkfifo "$2" && ln -s "$2" "$1" || exit 1' \
  '(sleep 1; rm -f "$1"; echo Other. >"$1"; cat "$2" >"$2.read"; : >"$2.done") </dev/null >/dev/null 2>&1 &' \
  >"$TMP/fifo-at-tmp"
chmod +x "$TMP/fifo-at-tmp"
# fifo_closed FIFO: succeed when the reader of fifo-at-tmp finished, because
# the run opened the FIFO and closed it, within ten seconds. Otherwise
# release the reader, so that it never waits after the test.
fifo_closed() {
  _i=0
  while [ ! -e "$1.done" ] && [ "$_i" -lt 10 ]; do
    sleep 1
    _i=$((_i + 1))
  done
  [ -e "$1.done" ] && return 0
  (: >"$1") &
  _p=$!
  sleep 1
  kill "$_p" 2>/dev/null
  return 1
}
installed_project fd-check
standin_after mkdir "$RULES/general" "$TMP/fifo-at-tmp" "$R/$NAMING.tmp" "$TMP/fifo-file"
run_standin mkdir "$R"
check "27. a temporary file whose open meets a FIFO, with a regular file at its path by the check: the open is reached" fifo_closed "$TMP/fifo-file"
check "27. ... the run stops" rc_is 1
check "27. ... and says why" out_has "cannot write $NAMING: cannot create $NAMING.tmp. Files before it may have been written"
check "27. ... nothing is written into the FIFO" test ! -s "$TMP/fifo-file.read"
check "27. ... the file at the path is left as it is" grep -q '^Other\.$' "$R/$NAMING.tmp"
check "27. ... and the file is not replaced" naming_is_old "$R"
installed_project fd-check-record
standin_after mkdir "$R/.claude/code-conventions" "$TMP/fifo-at-tmp" "$R/$REC.tmp" "$TMP/fifo-record"
run_standin mkdir "$R"
check "27. a temporary record whose open meets a FIFO, with a regular file at its path by the check: the open is reached" fifo_closed "$TMP/fifo-record"
check "27. ... the run stops" rc_is 1
check "27. ... and says that the record was not saved" out_has "the files were written, but the install record $REC was not saved. Run code-conventions again."
check "27. ... nothing is written into the FIFO" test ! -s "$TMP/fifo-record.read"
check "27. ... the file at the path is left as it is" grep -q '^Other\.$' "$R/$REC.tmp"
check "27. ... and the record is unchanged" record_unchanged "$R"
# The record's folder that becomes a link when it is made is refused right
# after the creation of the temporary record, before anything is written.
installed_project record-folder-link-at-open
mkdir "$TMP/folder-record-open"
standin_after mkdir "$R/.claude/code-conventions" "$TMP/swap-folder" "$R/.claude/code-conventions" "$TMP/folder-record-open"
run_standin mkdir "$R"
check "27. the record's folder that becomes a link when the temporary record is created: the run stops" rc_is 1
check "27. ... and says why" out_has "refusing to touch $REC.tmp: .claude/code-conventions is a symbolic link. Files before it may have been written, but the install record $REC was not saved."
check "27. ... and nothing is written into the file created there" test -f "$TMP/folder-record-open/installed.txt.tmp" -a ! -s "$TMP/folder-record-open/installed.txt.tmp"
# A mv that exits 0 on -h is not given -h.
installed_project h-exits-0
mkdir -p "$TMP/standin-mv-h0"
# shellcheck disable=SC2016 # the stand-in's own variables
{
  echo '#!/bin/sh'
  echo 'for a in "$@"; do'
  echo '  case $a in -T) exit 2 ;; -h) exit 0 ;; esac'
  echo 'done'
  echo "exec '$(command -v mv)' \"\$@\""
} >"$TMP/standin-mv-h0/mv"
chmod +x "$TMP/standin-mv-h0/mv"
run_standin mv-h0 "$R"
check "27. a mv that exits 0 on -h: exits 0" rc_is 0
check "27. ... and the file holds the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
# A mv that has neither -T nor -h still installs, with a plain move.
installed_project plain-mv
mkdir -p "$TMP/standin-mv-plain"
# shellcheck disable=SC2016 # the stand-in's own variables
{
  echo '#!/bin/sh'
  echo 'for a in "$@"; do'
  echo '  case $a in -T | -h | -Q | --help) echo "mv: illegal option $a" >&2; exit 2 ;; esac'
  echo 'done'
  echo "exec '$(command -v mv)' \"\$@\""
} >"$TMP/standin-mv-plain/mv"
chmod +x "$TMP/standin-mv-plain/mv"
run_standin mv-plain "$R"
check "27. a mv with neither -T nor -h: exits 0" rc_is 0
check "27. ... the file holds the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
check "27. ... and the record is saved" out_has "record   $REC"
# A file or folder that stops being writable during the run is refused when
# it is written, the plan's check notwithstanding.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 27. a file or folder that stops being writable during the run (running as root)"
else
  installed_project locked-later
  rm "$R/$GUIDE"
  standin_after mv "$GUIDE.tmp" chmod 444 "$R/$NAMING"
  run_standin mv "$R"
  chmod 644 "$R/$NAMING"
  check "27. a file that stops being writable during the run: the run stops" rc_is 1
  check "27. ... and says why" out_has "cannot write $NAMING: it is not writable, so code-conventions does not replace it; make it writable first. Files before it may have been written"
  check "27. ... and the file is not replaced" naming_is_old "$R"
  installed_project folder-locked-later
  rm "$R/$GUIDE"
  standin_after mv "$GUIDE.tmp" chmod 555 "$R/$RULES/general"
  run_standin mv "$R"
  chmod 755 "$R/$RULES/general"
  check "27. a folder that stops being writable during the run: the run stops" rc_is 1
  check "27. ... and says why" out_has "cannot write $NAMING: cannot create $NAMING.tmp. Files before it may have been written"
  check "27. ... and the file is not replaced" naming_is_old "$R"
fi

# A file the record owns at a temporary path is never removed to make way.
for how in file link; do
  installed_project "owned-tmp-$how"
  echo "A file of the project." >"$TMP/owned-tmp.md"
  if [ "$how" = file ]; then
    cp "$TMP/owned-tmp.md" "$R/$NAMING.tmp"
  else
    ln -s ../../../../no-such-file.md "$R/$NAMING.tmp"
  fi
  echo "owned $(git -C "$R" hash-object --no-filters "$TMP/owned-tmp.md") $NAMING.tmp" >>"$R/$REC"
  commit_all "$R"
  before=$(tree_sum "$R")
  run_with "$C13/bin/code-conventions" "$R" "$R"
  check "27. a record owning the temporary path of a file to update, a $how there: the run stops" rc_is 1
  check "27. ... and says why" out_has "refusing to touch $NAMING.tmp: it already exists"
  check "27. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
done

# A clone that ships a file with the temporary suffix is refused.
echo "A rule." >"$C4/seed/rules/code-conventions/general/naming.md.tmp"
R=$TMP/r27-seed
newrepo "$R"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "27. a clone whose seed holds a name ending in .tmp is refused" rc_is 1
check "27. ... and says why" out_has "seed/rules/code-conventions/general/naming.md.tmp ends in .tmp"
check "27. ... and nothing is written" test ! -e "$R/.claude"
rm "$C4/seed/rules/code-conventions/general/naming.md.tmp"
echo "A rule." >"$C4/seed/rules/code-conventions/general/naming.md.TMP"
run_with "$C4/bin/code-conventions" "$R" "$R"
check "27. a clone whose seed holds a name ending in .TMP is refused too" rc_is 1
check "27. ... and says why" out_has "seed/rules/code-conventions/general/naming.md.TMP ends in .tmp, in some letter case"
check "27. ... and nothing is written" test ! -e "$R/.claude"
rm "$C4/seed/rules/code-conventions/general/naming.md.TMP"

# 28. A project that git refuses, such as one another user owns, is refused
# with git's own reason.
R=$TMP/r28
newrepo "$R"
(cd "$R" && GIT_TEST_ASSUME_DIFFERENT_OWNER=1 "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "28. a repository git refuses for its owner: the run stops" rc_is 1
check "28. ... with git's reason" out_has "dubious ownership"
check "28. ... and says that git refuses it" out_has "git refuses to work in $R, for the reason above, and code-conventions installs only into the top level of a git work tree"
check "28. ... and not that it is no git work tree" out_lacks "is not in a git work tree"
check "28. ... and nothing is written" test ! -e "$R/.claude"
git -c init.defaultBranch=main init -q --bare "$TMP/r28-bare.git"
run "$TMP" "$TMP/r28-bare.git"
check "28. a bare repository: the run stops" rc_is 1
check "28. ... with git's reason" out_has "must be run in a work tree"
check "28. ... and a message that holds for it" out_has "and code-conventions installs only into the top level of a git work tree"

# 29. The report advises a terminal only for a file the installer would ask
# about.
R=$TMP/r29a
newrepo "$R"
mkdir -p "$R/$RULES/general"
ln -s ../../../../elsewhere.md "$R/$NAMING"
run "$R" "$R"
check "29. a kept link only: exits 0" rc_is 0
check "29. ... the report says to remove or replace it by hand" out_has "remove or replace each by hand"
check "29. ... and names it" out_has "  $NAMING (this version: $OLD_NAMING)"
check "29. ... and does not advise a terminal" out_lacks "in a terminal to be asked"
R=$TMP/r29d
newrepo "$R"
mkdir -p "$R/$RULES/general"
echo "A file of the project." >"$R/elsewhere.md"
ln -s ../../../../elsewhere.md "$R/$NAMING"
run "$R" "$R"
check "29. a kept link to an existing file only: the report says to remove or replace it by hand" out_has "remove or replace each by hand"
check "29. ... and does not advise a terminal" out_lacks "in a terminal to be asked"
check "29. ... and the file it leads to is untouched" grep -q '^A file of the project.$' "$R/elsewhere.md"
R=$TMP/r29c
newrepo "$R"
mkdir -p "$R/$RULES/general"
mkfifo "$R/$NAMING"
run "$R" "$R"
check "29. a kept FIFO only: the report says to remove or replace it by hand" out_has "remove or replace each by hand"
check "29. ... and does not advise a terminal" out_lacks "in a terminal to be asked"
R=$TMP/r29b
newrepo "$R"
mkdir -p "$R/$RULES/general"
ln -s ../../../../elsewhere.md "$R/$NAMING"
echo "The project's own." >"$R/$RULES/general/types.md"
run "$R" "$R"
check "29. a kept link and a kept file: the report advises a terminal for the file" out_has "in a terminal to be asked"
check "29. ... and says to remove or replace the link by hand" out_has "remove or replace each by hand"
check "29. ... each under its own advice" test "$(grep -c "^  $RULES/general/" "$OUT")" -eq 2

# 30. Temporary files that an interrupted run left are reported, and removed
# by a run that is not a dry run.
R=$TMP/r30a
newrepo "$R"
run "$R" "$R"
commit_all "$R"
echo "Part of a record." >"$R/$REC.tmp"
echo "Part of a rule." >"$R/$NAMING.tmp"
echo "Not a temporary file of the installer's." >"$R/$RULES/general/gone.md.tmp"
before=$(tree_sum "$R")
run "$R" --dry-run "$R"
check "30. --dry-run with leftover temporary files: exits 0" rc_is 0
check "30. ... reports the temporary record" out_has "remove   $REC.tmp (left over from an interrupted run)"
check "30. ... and the temporary file of a rule" out_has "remove   $NAMING.tmp (left over from an interrupted run)"
check "30. ... not as a file the installer never wrote" out_lacks "leave    $NAMING.tmp"
check "30. ... but the .tmp file of a path not shipped is left and reported" out_has "leave    $RULES/general/gone.md.tmp"
check "30. ... does not say there is nothing to do" out_lacks "nothing to do"
check "30. ... and changes nothing" test "$(tree_sum "$R")" = "$before"
run "$R" "$R"
check "30. a run with leftover temporary files: exits 0" rc_is 0
check "30. ... removes them" test ! -e "$R/$REC.tmp" -a ! -e "$R/$NAMING.tmp"
check "30. ... says that it removed them" out_has "Done. Only the temporary files of an interrupted run were removed."
check "30. ... and does not say that nothing changed" out_lacks "Nothing changed"
check "30. ... and leaves the .tmp file of a path not shipped" test -f "$R/$RULES/general/gone.md.tmp"
rm "$R/$RULES/general/gone.md.tmp"
check "30. ... and leaves the installed files as they were" is_clean "$R"
echo "Part of a record." >"$R/$REC.tmp"
commit_all "$R"
run "$R" "$R"
check "30. a leftover that git tracks: it is removed" test ! -e "$R/$REC.tmp"
check "30. ... and the run says to commit the removal" out_has "changes with git status, and commit the removal of any that git tracked."
commit_all "$R"
echo "Part of a rule." >"$R/$RULES/general/types.md.tmp"
rm "$R/$RULES/general/types.md"
run "$R" "$R"
check "30. a leftover of a file to write: exits 0" rc_is 0
check "30. ... it is removed" test ! -e "$R/$RULES/general/types.md.tmp"
check "30. ... before the file is written through a new one" cmp -s "$(src_of "$RULES/general/types.md")" "$R/$RULES/general/types.md"
check "30. ... and the run says to review the changes" out_has "Done. Review the changes"
R=$TMP/r30b
newrepo "$R"
run "$R" --without databases "$R"
commit_all "$R"
mkdir "$R/$RULES/databases"
echo "Part of a rule." >"$R/$RULES/databases/queries.md.tmp"
run "$R" "$R"
check "30. the leftover of a file of a subject left out is removed" test ! -e "$R/$RULES/databases/queries.md.tmp"
check "30. ... and reported" out_has "remove   $RULES/databases/queries.md.tmp (left over from an interrupted run)"
# A leftover that is a link, or not a regular file, stops the run.
for how in link dangling-link folder; do
  R=$TMP/r30-$how
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  echo "Outside." >"$TMP/outside-$how.md"
  case $how in
    link) ln -s "$TMP/outside-$how.md" "$R/$NAMING.tmp" ;;
    dangling-link) ln -s "$TMP/no-such-file.md" "$R/$NAMING.tmp" ;;
    folder) mkdir "$R/$NAMING.tmp" ;;
  esac
  case $how in
    link) what="a link"; why="it is a symbolic link" ;;
    dangling-link) what="a link that leads nowhere"; why="it is a symbolic link" ;;
    folder) what="a folder"; why="it is not a regular file" ;;
  esac
  rm "$R/$RULES/general/types.md"
  before=$(tree_sum "$R")
  run "$R" --dry-run "$R"
  check "30. a leftover temporary file that is $what stops a dry run" rc_is 1
  run "$R" "$R"
  check "30. ... and a run" rc_is 1
  check "30. ... and says why" out_has "refusing to touch $NAMING.tmp: $why"
  check "30. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
  check "30. ... and nothing outside is touched" grep -q '^Outside.$' "$TMP/outside-$how.md"
done
if [ "$(id -u)" -ne 0 ]; then
  R=$TMP/r30c
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  echo "Part of a record." >"$R/$REC.tmp"
  chmod 555 "$R/.claude/code-conventions"
  run "$R" "$R"
  chmod 755 "$R/.claude/code-conventions"
  check "30. a leftover in a folder that is not writable: the run stops" rc_is 1
  check "30. ... and says why" out_has "refusing to touch $REC.tmp: the folder .claude/code-conventions cannot be written in or entered, and code-conventions must write in it to delete this file; give the folder write and execute permission first. Nothing was written or deleted."
  check "30. ... and nothing is deleted" test -f "$R/$REC.tmp"
  R=$TMP/r30d
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  echo "Part of a rule." >"$R/$NAMING.tmp"
  chmod 311 "$R/$RULES/general"
  run "$R" "$R"
  chmod 755 "$R/$RULES/general"
  check "30. a leftover in a folder that cannot be listed: the run stops" rc_is 1
  check "30. ... and says why" out_has "cannot list $RULES/general"
  check "30. ... and nothing is deleted" test -f "$R/$NAMING.tmp"
fi
# A removal of a leftover that fails all the same stops the run with the
# installer's message.
R=$TMP/r30e
newrepo "$R"
run "$R" "$R"
commit_all "$R"
echo "Part of a record." >"$R/$REC.tmp"
standin rm "$REC.tmp"
(cd "$R" && PATH="$TMP/standin-rm:$PATH" "$SH" "$INSTALLER" "$R") </dev/null >"$OUT" 2>&1
RC=$?
check "30. a leftover whose removal fails: the run stops" rc_is 1
check "30. ... and says why" out_has "cannot remove $REC.tmp, which an interrupted run left"
check "30. ... and that the record was not saved" out_has "the install record $REC was not saved"

# 31. On a file system that ignores letter case, a file whose name differs
# from a temporary path only by case is never taken for a leftover: the run
# stops before anything is written or deleted.
# FOLDS_CASE is 1 on a file system that ignores letter case, which case 33
# uses too.
mkdir "$TMP/case-probe"
: >"$TMP/case-probe/x"
FOLDS_CASE=0
if [ -e "$TMP/case-probe/X" ]; then FOLDS_CASE=1; fi
if [ "$FOLDS_CASE" = 1 ]; then
  for f in "$RULES/general/NAMING.md.tmp" .claude/code-conventions/INSTALLED.txt.tmp; do
    R=$TMP/r31-$(basename "$f")
    newrepo "$R"
    run "$R" "$R"
    commit_all "$R"
    echo "The project's own." >"$R/$f"
    lower=$(dirname "$f")/$(basename "$f" | tr '[:upper:]' '[:lower:]')
    rm "$R/$RULES/general/types.md"
    before=$(tree_sum "$R")
    for how in --dry-run --without; do
      case $how in
        --without) run "$R" --without databases "$R" ;;
        *) run "$R" "$how" "$R" ;;
      esac
      check "31. $f beside where $lower goes ($how): the run stops" rc_is 1
      check "31. ... and names the file and what to do" out_has "refusing to install: $f differs only by letter case from $lower"
      check "31. ... and says to move or rename it" out_has "Move or rename $f"
      check "31. ... the file survives" grep -q "^The project's own.\$" "$R/$f"
      check "31. ... and nothing else is written or deleted" test "$(tree_sum "$R")" = "$before"
    done
  done
  # A name that starts with the temporary name and holds a newline cannot
  # pass for an entry of exactly the temporary name.
  for f in "$RULES/general/NAMING.md.tmp" .claude/code-conventions/INSTALLED.txt.tmp; do
    R=$TMP/r31-forged-$(basename "$f")
    newrepo "$R"
    run "$R" "$R"
    commit_all "$R"
    echo "The project's own." >"$R/$f"
    lower=$(dirname "$f")/$(basename "$f" | tr '[:upper:]' '[:lower:]')
    echo "Another of the project's own." >"$R/$lower${nl}x"
    before=$(tree_sum "$R")
    run "$R" "$R"
    check "31. $f beside a name that is $lower, a newline and x: the run stops" rc_is 1
    check "31. ... and names the file" out_has "refusing to install: $f differs only by letter case from $lower"
    check "31. ... the file survives" grep -q "^The project's own.\$" "$R/$f"
    check "31. ... and nothing else is written or deleted" test "$(tree_sum "$R")" = "$before"
  done
else
  echo "SKIP: 31. names that differ only by case (this file system tells case apart)"
fi

# 32. A file to delete in a folder that is not writable stops the run before
# anything is written, and a deletion, or the removal of the folder it
# empties, that fails all the same stops it with the installer's message.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 32. a folder that is not writable (running as root, who can write it anyway)"
else
  installed_project delete-locked
  before=$(tree_sum "$R")
  chmod 555 "$R/$RULES/databases"
  run_with "$C13/bin/code-conventions" "$R" --without databases "$R"
  chmod 755 "$R/$RULES/databases"
  check "32. a file to delete in a folder that is not writable: the run stops" rc_is 1
  check "32. ... and says why" out_has "refusing to touch $RULES/databases/queries.md: the folder $RULES/databases cannot be written in or entered, and code-conventions must write in it to delete this file; give the folder write and execute permission first. Nothing was written or deleted."
  check "32. ... and nothing is written, the file updated before it neither" test "$(tree_sum "$R")" = "$before"
fi
installed_project delete-fails
standin rm "$RULES/databases/queries.md"
run_standin rm "$R" --without databases
check "32. a deletion that fails: the run stops" rc_is 1
check "32. ... and says why" out_has "cannot delete $RULES/databases/queries.md. Files before it may have been written, but the install record $REC was not saved."
check "32. ... the file is still there" test -f "$R/$RULES/databases/queries.md"
check "32. ... and the record is unchanged" record_unchanged "$R"
installed_project rmdir-fails
standin rmdir "$RULES/databases"
run_standin rmdir "$R" --without databases
check "32. a removal of the emptied folder that fails: the run stops" rc_is 1
check "32. ... and says why" out_has "cannot remove $RULES/databases, the folder that deleting $RULES/databases/queries.md left empty. Files before it may have been written, but the install record $REC was not saved."
check "32. ... the file is deleted" test ! -e "$R/$RULES/databases/queries.md"
check "32. ... and the record is unchanged" record_unchanged "$R"

# 33. On a file system that ignores letter case, the installer never takes a
# file or folder whose name differs only by case from a path it installs,
# records or installs into for that path: the run stops before anything is
# written or deleted, names what it found and says to rename or move it. On a
# file system that tells case apart, such a name is a file the installer did
# not write, which it leaves and reports.
# case_renamed R FROM TO: rename FROM in R to TO, through a third name, so
# that a rename that changes only the case works on any file system.
case_renamed() { mv "$1/$2" "$1/$2.case" && mv "$1/$2.case" "$1/$3"; }
# case_refused NAME FOUND OWN: check that the last run stopped, named FOUND
# for OWN and wrote nothing.
case_refused() {
  check "33. $1: the run stops" rc_is 1
  check "33. ... and names what it found" out_has "refusing to install: $2 differs only by letter case from $3, a path code-conventions installs, records or installs into, and this file system takes one for the other. Nothing was written or deleted."
  check "33. ... and says to rename or move it" out_has "Rename or move $2, and run code-conventions again."
  check "33. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
}
if [ "$FOLDS_CASE" = 1 ]; then
  echo "SKIP: 33. a name that differs only by case beside a missing installed path, left and reported (this file system ignores case)"
  # Paths this version ships, a path of a subject left out included, the
  # guide, the record and each folder on the way, installed and then renamed,
  # with a newer version to install.
  for v in "$NAMING $RULES/general/NAMING.md" "$RULES/general $RULES/General" \
    "$GUIDE .claude/code-conventions/Readme.md" "$REC .claude/code-conventions/INSTALLED.txt" \
    ".claude .Claude" "$RULES/databases $RULES/Databases --without"; do
    set -f
    # shellcheck disable=SC2086 # split on spaces, globbing off
    set -- $v
    set +f
    R=$TMP/r33-$(echo "$2" | tr '/' '-')
    newrepo "$R"
    run "$R" "$R"
    commit_all "$R"
    case_renamed "$R" "$1" "$2"
    before=$(tree_sum "$R")
    if [ -n "${3:-}" ]; then
      run_with "$C13/bin/code-conventions" "$R" --dry-run --without databases "$R"
    else
      run_with "$C13/bin/code-conventions" "$R" --dry-run "$R"
    fi
    case_refused "$2 for $1 (--dry-run)" "$2" "$1"
    if [ -n "${3:-}" ]; then
      run_with "$C13/bin/code-conventions" "$R" --without databases "$R"
    else
      run_with "$C13/bin/code-conventions" "$R" "$R"
    fi
    case_refused "$2 for $1" "$2" "$1"
  done
  # A folder and a file in it, both renamed: the folder is named, because it
  # is checked before anything below it.
  R=$TMP/r33-both
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  case_renamed "$R" "$NAMING" "$RULES/general/NAMING.md"
  case_renamed "$R" "$RULES/general" "$RULES/General"
  before=$(tree_sum "$R")
  run_with "$C13/bin/code-conventions" "$R" --dry-run "$R"
  case_refused "$RULES/General holding NAMING.md (--dry-run)" "$RULES/General" "$RULES/general"
  # A project whose top folder holds so many names that their listing is
  # larger than an environment variable or an argument may be, 128 KiB on
  # Linux and 1 MiB in all on macOS: the refusal still names what it found.
  R=$TMP/r33-big
  newrepo "$R"
  run "$R" "$R"
  long=$(awk 'BEGIN { s = sprintf("%240s", ""); gsub(/ /, "x", s); print s }')
  seq 1 5000 | sed "s|^|$R/$long|" | xargs touch
  case_renamed "$R" .claude .Claude
  before=$(tree_sum "$R/.Claude")
  run "$R" --dry-run "$R"
  check "33. .Claude in a top folder whose listing is larger than 1 MiB: the run stops" rc_is 1
  check "33. ... and names what it found" out_has "refusing to install: .Claude differs only by letter case from .claude, a path code-conventions installs, records or installs into"
  check "33. ... and says to rename or move it" out_has "Rename or move .Claude, and run code-conventions again."
  check "33. ... and nothing is written in it" test "$(tree_sum "$R/.Claude")" = "$before"
  # A link that leads nowhere, whose name differs only by case.
  R=$TMP/r33-link
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  rm "$R/$NAMING"
  ln -s "$TMP/no-such-file.md" "$R/$RULES/general/NAMING.md"
  before=$(tree_sum "$R")
  run_with "$C13/bin/code-conventions" "$R" "$R"
  case_refused "a link that leads nowhere at $RULES/general/NAMING.md" "$RULES/general/NAMING.md" "$NAMING"
  # Paths the record owns that the newer version in C2 no longer ships.
  for v in "$RULES/web-apps/theming.md $RULES/web-apps/THEMING.md" "$RULES/databases $RULES/DataBases"; do
    set -f
    # shellcheck disable=SC2086 # split on spaces, globbing off
    set -- $v
    set +f
    R=$TMP/r33-old-$(echo "$2" | tr '/' '-')
    newrepo "$R"
    run "$R" "$R"
    commit_all "$R"
    case_renamed "$R" "$1" "$2"
    before=$(tree_sum "$R")
    run_with "$C2/bin/code-conventions" "$R" "$R"
    case_refused "$2 for $1, which the record owns and the newer version no longer ships" "$2" "$1"
  done
  # A folder copied by hand before the first run, under another case.
  R=$TMP/r33-copied
  newrepo "$R"
  mkdir -p "$R/.claude/rules"
  cp -R "$CLONE/seed/rules/code-conventions" "$R/.claude/rules/Code-Conventions"
  commit_all "$R"
  before=$(tree_sum "$R")
  run "$R" "$R"
  case_refused "a folder copied by hand as .claude/rules/Code-Conventions" .claude/rules/Code-Conventions "$RULES"
else
  echo "SKIP: 33. names that differ only by case, refused (this file system tells case apart)"
  # Here NAMING.md is a file of its own beside naming.md, which the installer
  # did not write: it writes naming.md, and leaves and reports NAMING.md.
  R=$TMP/r33-apart
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  mv "$R/$NAMING" "$R/$RULES/general/NAMING.md"
  cp "$R/$RULES/general/NAMING.md" "$TMP/r33-apart-own.md"
  run_with "$C13/bin/code-conventions" "$R" "$R"
  check "33. NAMING.md beside a missing naming.md, on a file system that tells case apart: exits 0" rc_is 0
  check "33. ... naming.md is written with the newer version" cmp -s "$NEW_NAMING" "$R/$NAMING"
  check "33. ... and the plan says so" out_has "write    $NAMING"
  check "33. ... NAMING.md is left as it was" cmp -s "$TMP/r33-apart-own.md" "$R/$RULES/general/NAMING.md"
  check "33. ... and reported" out_has "leave    $RULES/general/NAMING.md (code-conventions did not install it and does not ship it)"
fi
# A recorded folder that this version no longer ships and that is a symbolic
# link stops the run before any listing reads through it, so the link, not a
# name in the folder it leads to, is what the run names. On a file system
# that ignores case, a name there that differs only by case would otherwise
# be named.
R=$TMP/r33-oldsub
newrepo "$R"
run "$R" "$R"
mkdir "$TMP/outside-oldsub"
echo "Outside." >"$TMP/outside-oldsub/X.md"
ln -s "$TMP/outside-oldsub" "$R/$RULES/oldsub"
echo "owned $(git -C "$R" hash-object --no-filters "$TMP/outside-oldsub/X.md") $RULES/oldsub/x.md" >>"$R/$REC"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" "$R"
check "33. a recorded folder no longer shipped that is a link out of the project: the run stops" rc_is 1
check "33. ... and says it is a link" out_has "refusing to touch $RULES/oldsub/x.md: $RULES/oldsub is a symbolic link. Nothing was written or deleted."
check "33. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
check "33. ... and nothing outside is touched" test "$(ls "$TMP/outside-oldsub")" = X.md
check "33. ... nor changed" grep -q '^Outside.$' "$TMP/outside-oldsub/X.md"
# A record whose owned paths are larger together than an environment
# variable or an argument may be is still checked for a path that differs
# from a shipped one only by case.
R=$TMP/r33-big-record
newrepo "$R"
run "$R" "$R"
awk -v r="$RULES" -v h="$(git -C "$R" hash-object --no-filters "$R/$NAMING")" 'BEGIN {
  s = sprintf("%56000s", ""); gsub(/ /, "y", s)
  for (i = 1; i <= 20; i++) printf "owned %s %s/pad/%s%d.md\n", h, r, s, i
  printf "owned %s %s/general/Naming.md\n", h, r
}' >>"$R/$REC"
commit_all "$R"
before=$(tree_sum "$R")
run "$R" --dry-run "$R"
check "33. a record of more than 1 MiB that owns general/Naming.md: the run stops" rc_is 1
check "33. ... and names the path" out_has "code-conventions never owns $RULES/general/Naming.md, which differs from a file it ships only by case"
check "33. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
# A project folder that can be entered but not read cannot be shown to hold
# no name that differs only by case, so the run stops and names it.
if [ "$(id -u)" -eq 0 ]; then
  echo "SKIP: 33. a project folder that cannot be read (running as root, who can read it anyway)"
else
  R=$TMP/r33-unreadable
  newrepo "$R"
  run "$R" "$R"
  commit_all "$R"
  before=$(tree_sum "$R")
  chmod 311 "$R"
  run "$R" --dry-run "$R"
  chmod 755 "$R"
  check "33. a project folder that cannot be read: the run stops" rc_is 1
  check "33. ... with only the installer's message, which names the folder" test "$(cat "$OUT")" = "code-conventions: cannot list $R"
  check "33. ... and nothing is written or deleted" test "$(tree_sum "$R")" = "$before"
fi

echo
echo "$PASSED passed, $FAILED failed (installer run with $SH)."
[ "$FAILED" -eq 0 ]
