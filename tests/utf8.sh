#!/usr/bin/env bash
set -euo pipefail

utf8=$(cd "$(dirname "$0")/.." && pwd)/bin/utf8
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
cd "$sandbox"
mkdir 'with spaces' mock

fail() {
    printf 'FAIL %s\n' "$*" >&2
    exit 1
}

expect_failure() {
    if "$utf8" "$@" > stdout.log 2> stderr.log; then
        fail "expected failure for $*"
    fi
    if grep -q '^DONE$' stdout.log; then
        fail "conversion reported success for $*"
    fi
}

[[ $("$utf8" --version) == 'utf8 version 1.0.1'* ]]
"$utf8" --help | grep -Fq 'Usage: utf8'
expect_failure
expect_failure missing.txt
expect_failure 'with spaces'
printf 'caf\351\n' > 'with spaces/latin 1.txt'
printf 'caf\303\251\n' > expected.txt
"$utf8" 'with spaces/latin 1.txt'
cmp expected.txt 'with spaces/_latin 1.txt'
cmp 'with spaces/latin 1.txt' <(printf 'caf\351\n')
printf 'relative and absolute paths\n' > 'with spaces/absolute.txt'
"$utf8" "$sandbox/with spaces/absolute.txt"
cmp 'with spaces/absolute.txt' 'with spaces/_absolute.txt'
touch -- '-empty.txt'
"$utf8" -- '-empty.txt'
[[ -f ./_-empty.txt && ! -s ./_-empty.txt ]]
printf '%s\n' 'PASS path handling and conversion'

printf 'existing\n' > 'with spaces/_latin 1.txt'
expect_failure 'with spaces/latin 1.txt'
grep -Fxq existing 'with spaces/_latin 1.txt'
printf 'original\n' > safe.txt
ln -s safe.txt _symlink.txt
ln -s missing _dangling.txt
touch symlink.txt dangling.txt directory.txt
mkdir _directory.txt
expect_failure symlink.txt
expect_failure dangling.txt
expect_failure directory.txt
grep -Fxq original safe.txt
[[ -L _symlink.txt && -L _dangling.txt && -d _directory.txt ]]
printf '%s\n' 'PASS existing files, directories and symlinks are preserved'

cat > mock/iconv <<'MOCK'
#!/usr/bin/env bash
printf 'partial conversion\n'
exit 1
MOCK
chmod +x mock/iconv
printf 'test\n' > failure.txt
PATH="$sandbox/mock:$PATH" expect_failure failure.txt
[[ ! -e _failure.txt ]]
printf '%s\n' 'PASS a converter failure does not leave output'

cat > mock/iconv <<'MOCK'
#!/usr/bin/env bash
mkdir _race.txt
printf 'converted\n'
MOCK
printf 'test\n' > race.txt
PATH="$sandbox/mock:$PATH" expect_failure race.txt
[[ -d _race.txt && -z $(ls -A _race.txt) ]]
shopt -s nullglob
staging=(.utf8.* 'with spaces'/.utf8.*)
(( ${#staging[@]} == 0 )) || fail 'temporary conversion data remained'
printf '%s\n' 'PASS an output created during conversion is preserved'
