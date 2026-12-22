#!/bin/sh
# build-seed.sh: generate the Claude Code rule files in seed/rules/ from
# conventions/.
#
# Usage:
#   scripts/build-seed.sh           write seed/rules/ from the sources
#   scripts/build-seed.sh --check   check the sources, seed/rules/ and the
#                                   guide, and write nothing
#   scripts/build-seed.sh --help    print this help
#
# The sources are the conventions, conventions/<subject>/<topic>.md, the scope
# list seed-sources/scopes.txt and the pointer rule seed-sources/overview.md.
# Each convention becomes seed/rules/code-conventions/<subject>/<topic>.md:
# its text with Unix line endings, with `paths` front matter in front only
# when the scope list gives it globs. The pointer rule is copied to
# seed/rules/code-conventions/overview.md the same way. Everything else under
# seed/rules/ is removed, except that when anything there is a symbolic link,
# is neither a file nor a folder, or has a name with a character other than
# letters, digits, '.', '_' and '-', nothing is compared or removed and the
# run stops. docs/design/0005-rule-files.md describes the files, the scope
# list and the checks.
#
# Both modes first check the sources and stop, writing nothing, when the scope
# list misses a convention, names no convention or holds a bad glob, when a
# subject's name would be refused by the installer, when two shipped paths
# differ only in letter case, when a convention or the pointer rule holds a
# carriage return that does not end a line, or when a link in a convention
# would not resolve once installed or goes into a subject other than its own
# and general. Both also stop when the guide seed/code-conventions/README.md,
# which the installer copies too, is not a plain file in a real folder or
# holds a carriage return. --check then fails when seed/rules/ differs from
# what would be written, byte for byte, including a stray file there and a
# carriage return, which the installer refuses. A carriage return that ends a
# line of a convention or the pointer rule is removed, so that a checkout in
# which Git converts the sources' line endings writes the same seed. The scope
# list is read with all its carriage returns removed.
#
# It needs only a POSIX shell and standard tools.
#
# Exit status: 0 on success, 1 when a check fails or the run fails, and 2 for
# a usage error.

set -eu

LC_ALL=C
export LC_ALL
unset CDPATH

PROG=build-seed
POINTER=overview.md
FOLDER=code-conventions

say() { printf '%s\n' "$*"; }
err() { printf '%s: %s\n' "$PROG" "$*" >&2; }
die() {
  err "$*"
  exit 1
}

usage() {
  cat <<'EOF'
Usage:
  scripts/build-seed.sh
  scripts/build-seed.sh --check
  scripts/build-seed.sh --help

Writes the Claude Code rule files in seed/rules/ from conventions/, the scope
list seed-sources/scopes.txt and the pointer rule seed-sources/overview.md.

  --check   check the sources, that seed/rules/ is current and the guide
            seed/code-conventions/README.md is sound, and write nothing
  --help    print this help
EOF
}

MODE="write"
case $# in
  0) ;;
  1)
    case $1 in
      --check) MODE=check ;;
      --help | -h)
        usage
        exit 0
        ;;
      *)
        err "unknown argument: $1"
        usage >&2
        exit 2
        ;;
    esac
    ;;
  *)
    err "too many arguments"
    usage >&2
    exit 2
    ;;
esac

ROOT=$(cd -P -- "$(dirname -- "$0")/.." && pwd -P) || die "cannot find the repository"
CONV=$ROOT/conventions
SCOPES=$ROOT/seed-sources/scopes.txt
POINTER_SRC=$ROOT/seed-sources/$POINTER
SEED=$ROOT/seed
RULES=$SEED/rules

TMP=$(mktemp -d "${TMPDIR:-/tmp}/build-seed.XXXXXX") || die "cannot make a temporary folder"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 1' HUP INT TERM

ERRORS=$TMP/errors
: >"$ERRORS"
problem() { printf '%s\n' "$*" >>"$ERRORS"; }
cr=$(printf '\r')

# --- The sources -------------------------------------------------------------

[ -d "$CONV" ] || die "conventions/ is missing"
[ -f "$SCOPES" ] || die "the scope list seed-sources/scopes.txt is missing"
[ -f "$POINTER_SRC" ] || die "the pointer rule seed-sources/$POINTER is missing"

# A source that is a symbolic link could bring in text from outside the
# repository, so none of them may be one, at any level.
for f in "$CONV" "$ROOT/seed-sources" "$SCOPES" "$POINTER_SRC"; do
  if [ -h "$f" ]; then
    problem "${f#"$ROOT"/} is a symbolic link; it must be a plain file or folder"
  fi
done
for f in "$CONV"/*; do
  if [ -h "$f" ]; then
    problem "conventions/${f#"$CONV"/} is a symbolic link; it must be a plain file or folder"
  fi
done

# The conventions: every conventions/<subject>/<topic>.md. conventions/README.md
# is the guide to the conventions, not one of them.
: >"$TMP/conventions"
for f in "$CONV"/*/*.md; do
  [ -e "$f" ] || [ -h "$f" ] || continue
  c=${f#"$CONV"/}
  if [ -h "$CONV/${c%%/*}" ]; then
    continue
  fi
  if [ -h "$f" ] || [ ! -f "$f" ]; then
    problem "conventions/$c is not a plain file"
    continue
  fi
  case $c in
    *[!A-Za-z0-9._/-]*)
      problem "conventions/$c: its name holds a character other than letters, digits, '.', '_' and '-'"
      continue
      ;;
  esac
  # The installer refuses a subject whose name a project could not give on
  # its command line, and a folder it could take for one of its temporary
  # files, which end in .tmp. Every other name in a shipped path ends in .md.
  # A subject named like the pointer rule, in any letter case, would be the
  # same path as the pointer rule on a file system that ignores case.
  s=${c%%/*}
  case $s in
    [Oo][Vv][Ee][Rr][Vv][Ii][Ee][Ww].[Mm][Dd])
      problem "conventions/$c: its subject folder $s and the pointer rule $POINTER are the same name once letter case is ignored, so seed/rules/$FOLDER/$s/ and seed/rules/$FOLDER/$POINTER would collide; rename the folder"
      continue
      ;;
    [!A-Za-z0-9]*)
      problem "conventions/$c: the name of its subject $s starts with a character other than a letter or a digit, which the installer refuses; rename the folder"
      continue
      ;;
    *.[tT][mM][pP])
      problem "conventions/$c: the name of its subject $s ends in .tmp, in some letter case, which the installer keeps for its temporary files; rename the folder"
      continue
      ;;
  esac
  say "$c" >>"$TMP/conventions"
done
sort -o "$TMP/conventions" "$TMP/conventions"
[ -s "$TMP/conventions" ] || problem "conventions/ holds no convention"

# The scope list. Each line is blank, a comment starting with '#', a definition
# "define <name> <glob>..." or a convention's scope "<subject>/<topic>.md
# always" or "<subject>/<topic>.md <glob or @name>...". Fields are separated by
# spaces or tabs, because brace globs hold commas. The result is one line per
# convention and glob, "<topic> <glob>", or "<topic> always".
tr -d '\r' <"$SCOPES" >"$TMP/scopes.txt"
awk -v known="$TMP/conventions" -v out="$TMP/scopes" '
function bad(msg) { print "seed-sources/scopes.txt:" NR ": " msg }
function glob_ok(g) { return g ~ /^[A-Za-z0-9._\/*{},-]+$/ }
BEGIN {
  while ((getline line < known) > 0) conv[line] = 1
  close(known)
  printf "" > out
}
/^[ \t]*(#|$)/ { next }
$1 == "define" {
  if (NF < 3) { bad("a definition needs a name and at least one glob"); next }
  if ($2 !~ /^[a-z][a-z0-9-]*$/) { bad("the name \"" $2 "\" is not in lower-case kebab-case"); next }
  if ($2 in defined) { bad("the name \"" $2 "\" is defined twice"); next }
  defined[$2] = ""
  for (i = 3; i <= NF; i++) {
    if (!glob_ok($i)) { bad("the glob \"" $i "\" holds a character a glob does not need; use only letters, digits and . _ - / * { } ,"); continue }
    defined[$2] = defined[$2] (defined[$2] == "" ? "" : " ") $i
  }
  next
}
{
  topic = $1
  if (!(topic in conv)) { bad("\"" topic "\" names no convention; a line starts with conventions/<subject>/<topic>.md without the conventions/"); next }
  if (topic in seen) { bad(topic " has a second line"); next }
  seen[topic] = 1
  if (NF < 2) { bad(topic " has no scope; write \"always\" or its globs"); next }
  if ($2 == "always") {
    if (NF > 2) { bad(topic " is \"always\" and also has globs"); next }
    order[++n] = topic; scope[n] = "always"; where[n] = NR
    next
  }
  globs = ""
  for (i = 2; i <= NF; i++) {
    if ($i == "always") { bad(topic " is \"always\" and also has globs"); globs = ""; break }
    if ($i !~ /^@/ && !glob_ok($i)) { bad("the glob \"" $i "\" of " topic " holds a character a glob does not need; use only letters, digits and . _ - / * { } ,"); continue }
    globs = globs (globs == "" ? "" : " ") $i
  }
  if (globs != "") { order[++n] = topic; scope[n] = globs; where[n] = NR }
}
END {
  for (i = 1; i <= n; i++) {
    if (scope[i] == "always") { print order[i] " always" > out; continue }
    m = split(scope[i], parts, " ")
    for (j = 1; j <= m; j++) {
      g = parts[j]
      if (g ~ /^@/) {
        name = substr(g, 2)
        if (!(name in defined)) {
          print "seed-sources/scopes.txt:" where[i] ": " order[i] " uses @" name ", which is not defined"
          continue
        }
        k = split(defined[name], list, " ")
        for (l = 1; l <= k; l++) print order[i] " " list[l] > out
      } else {
        print order[i] " " g > out
      }
    }
  }
  while ((getline line < known) > 0)
    if (!(line in seen)) {
      print "conventions/" line " has no line in seed-sources/scopes.txt"
    }
  # The faults are the lines printed; a status other than 0 means awk failed.
  exit 0
}' "$TMP/scopes.txt" >>"$ERRORS" || die "awk failed while reading the scope list"

# Two subjects, or two conventions of a subject, whose names differ only in
# letter case would be one path on a file system that ignores case, as on
# macOS and Windows, so a seed holding both could not be installed there.
awk '
{
  s = $0
  sub(/\/.*/, "", s)
  k = tolower(s)
  if ((k in subject) && subject[k] != s) {
    if (!((k SUBSEP s) in told))
      print "conventions/" subject[k] "/ and conventions/" s "/ differ only in letter case, so they would be one folder on a file system that ignores case, such as on macOS and Windows; rename one"
    told[k SUBSEP s] = 1
    next
  }
  subject[k] = s
  k = tolower($0)
  if (k in path)
    print "conventions/" path[k] " and conventions/" $0 " differ only in letter case, so they would be one file on a file system that ignores case, such as on macOS and Windows; rename one"
  else
    path[k] = $0
}
END { exit 0 }' "$TMP/conventions" >>"$ERRORS" || die "awk failed while comparing the names of the conventions"

# The links. Every relative link in a convention must lead to a convention, so
# that it resolves once the conventions are installed without their guide, and
# must stay in its own subject or go into general, which a project cannot
# leave out. Links in fenced code blocks and code spans are not links.
while IFS= read -r c; do
  awk -v src="$c" -v known="$TMP/conventions" '
function bad(t, msg) { print "conventions/" src ":" FNR ": the link to " t " " msg }
# strip_spans S: S without its code spans. A span runs from a run of n
# backticks to the next run of exactly n. A backtick after a backslash opens
# none, and a run with no closing run on the same line stays as text, so that
# on one line no more is removed than a renderer would treat as code.
function strip_spans(s,   out, i, n, j, m, found) {
  out = ""
  i = 1
  while (i <= length(s)) {
    if (substr(s, i, 1) == "\\") { out = out substr(s, i, 2); i += 2; continue }
    if (substr(s, i, 1) != "`") { out = out substr(s, i, 1); i++; continue }
    n = 0
    while (substr(s, i + n, 1) == "`") n++
    found = 0
    for (j = i + n; j <= length(s); j += m) {
      m = 1
      if (substr(s, j, 1) != "`") continue
      m = 0
      while (substr(s, j + m, 1) == "`") m++
      if (m == n) { found = 1; break }
    }
    if (found) i = j + n
    else { out = out substr(s, i, n); i += n }
  }
  return out
}
function check(t,   path, n, parts, sp, stack, i, p, resolved, into) {
  if (t == "" || t ~ /^[A-Za-z][A-Za-z0-9+.-]*:/ || t ~ /^\/\//) return
  path = t
  sub(/#.*/, "", path)
  if (path == "") return
  if (path ~ /^\//) { bad(t, "is an absolute path, which would not resolve once installed"); return }
  sp = 1
  stack[1] = subject
  n = split(path, parts, "/")
  for (i = 1; i <= n; i++) {
    p = parts[i]
    if (p == "" || p == ".") continue
    if (p == "..") {
      if (sp == 0) { bad(t, "leads out of the conventions, so it would not resolve once installed"); return }
      sp--
      continue
    }
    stack[++sp] = p
  }
  resolved = ""
  for (i = 1; i <= sp; i++) resolved = resolved (i > 1 ? "/" : "") stack[i]
  if (!(resolved in conv)) {
    bad(t, "does not lead to a convention, so it would not resolve once installed")
    return
  }
  into = resolved
  sub(/\/.*/, "", into)
  if (into != subject && into != "general")
    bad(t, "goes into the subject " into ", which a project can leave out; link only within " subject (subject == "general" ? "" : " or into general"))
}
BEGIN {
  while ((getline line < known) > 0) conv[line] = 1
  close(known)
  subject = src
  sub(/\/.*/, "", subject)
}
{
  line = $0
  sub(/\r$/, "", line)
  # Only a carriage return that ends a line is removed when the rule file is
  # written. Removing any other would join two lines, and this check would
  # read other text than the rule file holds, such as front matter after a
  # carriage return on the first line.
  if (index(line, "\r") > 0) {
    print "conventions/" src ":" FNR ": holds a carriage return that does not end a line; remove it"
    next
  }
  if (FNR == 1 && line == "---") {
    print "conventions/" src ":1: starts with front matter; a convention holds none, because the scope list gives its paths"
    next
  }
  if (fence != "") {
    t = line
    sub(/^ ? ? ?/, "", t)
    sub(/[ \t]+$/, "", t)
    if (length(t) >= flen && t ~ (fence == "`" ? "^`+$" : "^~+$")) fence = ""
    next
  }
  # A fence opens on a line indented at most three spaces. A backtick fence
  # whose info string holds a backtick is not one.
  if (match(line, /^ ? ? ?(```+|~~~+)/)) {
    f = substr(line, RSTART, RLENGTH)
    if (!(f ~ /`/ && substr(line, RSTART + RLENGTH) ~ /`/)) {
      gsub(/ /, "", f)
      fence = substr(f, 1, 1)
      flen = length(f)
      next
    }
  }
  line = strip_spans(line)
  if (match(line, /^ ? ? ?\[[^]]+\]:[ \t]*/)) {
    t = substr(line, RSTART + RLENGTH)
    sub(/[ \t].*/, "", t)
    sub(/^</, "", t)
    sub(/>$/, "", t)
    check(t)
    next
  }
  rest = line
  while ((i = index(rest, "](")) > 0) {
    rest = substr(rest, i + 2)
    if (substr(rest, 1, 1) == "<") {
      j = index(rest, ">")
      if (j == 0) break
      check(substr(rest, 2, j - 2))
      continue
    }
    t = rest
    sub(/[ \t)].*/, "", t)
    check(t)
  }
}
END { exit 0 }' "$CONV/$c" >>"$ERRORS" || die "awk failed while reading conventions/$c"
done <"$TMP/conventions"

# The pointer rule too may hold a carriage return only at the end of a line.
if sed "s/$cr\$//" "$POINTER_SRC" | grep -q -- "$cr"; then
  problem "seed-sources/$POINTER holds a carriage return that does not end a line; remove it"
fi

if [ -s "$ERRORS" ]; then
  sed "s/^/$PROG: /" "$ERRORS" >&2
  if [ "$MODE" = check ]; then
    die "the sources are not valid, so seed/rules/ was not compared. Fix them, run scripts/build-seed.sh and commit seed/."
  fi
  die "the sources are not valid, so nothing was written."
fi

# --- Generate into the temporary folder --------------------------------------

# Every rule file has Unix line endings, whatever the line endings of its
# source, because the installer copies the seed's bytes into a project and
# refuses a seed that holds a carriage return. The checks above have proven
# that every carriage return of a convention or the pointer rule ends a line
# or the file.
OUT=$TMP/out
mkdir -p "$OUT/$FOLDER"

while IFS= read -r c; do
  src=$CONV/$c
  dest=$OUT/$FOLDER/$c
  mkdir -p "${dest%/*}"
  if grep -Fqx -- "$c always" "$TMP/scopes"; then
    tr -d '\r' <"$src" >"$dest"
    continue
  fi
  {
    say "---"
    say "paths:"
    while read -r topic glob; do
      [ "$topic" = "$c" ] || continue
      printf '  - "%s"\n' "$glob"
    done <"$TMP/scopes"
    say "---"
    say ""
    tr -d '\r' <"$src"
  } >"$dest"
done <"$TMP/conventions"
tr -d '\r' <"$POINTER_SRC" >"$OUT/$FOLDER/$POINTER"

# --- Compare with seed/rules/ ------------------------------------------------

if [ -h "$SEED" ] || [ -h "$RULES" ]; then
  die "seed/ or seed/rules/ is a symbolic link; it must be a folder"
fi
if [ -e "$RULES" ] && [ ! -d "$RULES" ]; then
  die "seed/rules is not a folder"
fi

# The guide is written by hand, not generated, but the installer copies it
# into every project together with the rule files, and refuses a clone whose
# guide is not a plain file in a real folder or holds a carriage return.
if [ -h "$SEED/$FOLDER" ]; then
  die "seed/$FOLDER is a symbolic link; it must be a folder, which holds the guide that the installer copies into every project. Make it a folder again."
fi
if [ -h "$SEED/$FOLDER/README.md" ] || [ ! -f "$SEED/$FOLDER/README.md" ]; then
  die "seed/$FOLDER/README.md is missing or is not a plain file; it is the guide that the installer copies into every project. Put it back as a plain file."
fi
if grep -q -- "$cr" "$SEED/$FOLDER/README.md"; then
  die "seed/$FOLDER/README.md holds a carriage return, which the installer refuses, because it copies the guide's bytes into every project. Remove the carriage returns. In a clone whose Git checked seed/ out with Windows line endings before .gitattributes kept it at Unix line endings, check the seed out again with 'git rm -r -q --cached -- seed && git checkout HEAD -- seed', which discards every change to seed/ that is not committed."
fi

# The names under seed/rules/ are read one per line below, and the files that
# have no source are removed by those names. A name with a newline could then
# name another path, a symbolic link could lead out of the repository, and
# reading anything that is neither a file nor a folder, such as a FIFO, could
# hang, so nothing is compared or removed while any of them is there. The
# installer refuses the same.
: >"$TMP/have"
if [ -d "$RULES" ]; then
  (cd "$RULES" && find . \( ! -type d ! -type f -o -name '*[!A-Za-z0-9._-]*' \) -print) >"$TMP/unsafe"
  if [ -s "$TMP/unsafe" ]; then
    sed -e 's|^\./||' -e "s|^|$PROG: seed/rules/|" "$TMP/unsafe" >&2
    die "seed/rules/ holds a symbolic link, something that is neither a file nor a folder, or a name with a character other than letters, digits, '.', '_' and '-'. Nothing was compared or removed. Remove it by hand, then run scripts/build-seed.sh again."
  fi
  (cd "$RULES" && find . ! -type d) | sed 's|^\./||' | sort >"$TMP/have"
fi
(cd "$OUT" && find . -type f) | sed 's|^\./||' | sort >"$TMP/want"
comm -23 "$TMP/want" "$TMP/have" >"$TMP/missing"
comm -13 "$TMP/want" "$TMP/have" >"$TMP/stray"
# The comparison is byte for byte, so a rule file that holds a carriage
# return, which the generator never writes, is not current.
comm -12 "$TMP/want" "$TMP/have" | while IFS= read -r p; do
  if ! cmp -s "$OUT/$p" "$RULES/$p"; then
    say "$p"
  fi
done >"$TMP/stale"

if [ "$MODE" = check ]; then
  while IFS= read -r p; do err "seed/rules/$p is missing"; done <"$TMP/missing"
  while IFS= read -r p; do
    if grep -q -- "$cr" "$RULES/$p"; then
      err "seed/rules/$p is not current: it holds a carriage return, which the installer refuses"
    else
      err "seed/rules/$p is not current"
    fi
  done <"$TMP/stale"
  while IFS= read -r p; do err "seed/rules/$p has no source (a stray file)"; done <"$TMP/stray"
  if [ -s "$TMP/missing" ] || [ -s "$TMP/stale" ] || [ -s "$TMP/stray" ]; then
    die "seed/rules/ is not current. Run scripts/build-seed.sh and commit seed/."
  fi
  say "$PROG: seed/rules/ is current."
  exit 0
fi

# --- Write --------------------------------------------------------------------

changed=0
while IFS= read -r p; do
  rm -f "$RULES/$p"
  say "removed seed/rules/$p"
  changed=$((changed + 1))
done <"$TMP/stray"
cat "$TMP/missing" "$TMP/stale" | while IFS= read -r p; do
  d=$RULES/$p
  mkdir -p "${d%/*}"
  rm -f "$d"
  cp "$OUT/$p" "$d"
  say "wrote seed/rules/$p"
done
changed=$((changed + $(cat "$TMP/missing" "$TMP/stale" | wc -l)))
if [ -d "$RULES" ]; then
  (cd "$RULES" && find . -depth -type d ! -name . -exec rmdir {} \; 2>/dev/null) || true
fi
if [ "$changed" -eq 0 ]; then
  say "$PROG: seed/rules/ is current; nothing was written."
else
  say "$PROG: seed/rules/ is written."
fi
