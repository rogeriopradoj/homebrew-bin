#!/usr/bin/env bash
set -euo pipefail

upall=$(cd "$(dirname "$0")/.." && pwd)/bin/upall
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/home with spaces" ZSH="$sandbox/Oh My Zsh"
export UPALL_STATE_DIR="$sandbox/state" UPALL_MIN_FREE_GIB=5
export TEST_LOG="$sandbox/commands" TEST_CACHE="$sandbox/cache"
export TEST_PREFIX="$sandbox/prefix" TEST_MOCKS="$sandbox/mock"
export TEST_ARCHIVE
TEST_ARCHIVE="$TEST_CACHE/downloads/$(printf '%064d' 1)--large.pkg"
export PATH="$TEST_MOCKS:$PATH"
mkdir -p "$HOME" "$ZSH/tools" "$TEST_PREFIX" "$TEST_CACHE/downloads" "$TEST_MOCKS"
touch "$TEST_LOG" "$TEST_ARCHIVE" "$TEST_CACHE/keep"
cat > "$ZSH/tools/upgrade.sh" <<'MOCK'
local shell_name=zsh
[[ -n $ZSH_VERSION ]] || exit 80
printf 'omz %s %s\n' "$shell_name" "$ZSH" >> "$TEST_LOG"
MOCK
cat > "$TEST_MOCKS/brew" <<'MOCK'
#!/usr/bin/env bash
printf 'brew %s\n' "$*" >> "$TEST_LOG"
[[ $HOMEBREW_NO_AUTO_UPDATE == 1 && $HOMEBREW_NO_INSTALL_CLEANUP == 1 ]] || exit 81
case "$*" in
    '--prefix') echo "$TEST_PREFIX" ;;
    '--cache') echo "$TEST_CACHE" ;;
    '--cache --cask first') echo "${TEST_CACHE_OVERRIDE:-$TEST_ARCHIVE}" ;;
    '--cache --cask second') ;;
    'update') ;;
    'cleanup') [[ $HOMEBREW_NO_AUTOREMOVE == 1 ]] ;;
    'outdated --formula --quiet') printf '%s\n' 'git' 'owner/tap/tool@2' ;;
    'outdated --cask --quiet --greedy')
        [[ ${TEST_DISCOVERY_FAILURE:-0} == 0 ]] || exit 82
        printf '%s\n' first second
        ;;
    'upgrade --formula git'|'upgrade --formula owner/tap/tool@2') ;;
    'upgrade --cask --greedy first')
        if [[ ${TEST_INTERRUPT:-0} == 1 ]]; then kill -TERM "$PPID"; fi
        [[ ${TEST_FAIL_FIRST:-0} == 0 ]]
        ;;
    'upgrade --cask --greedy second')
        if [[ ${TEST_REQUIRE_REMOVAL:-0} == 1 && -e $TEST_ARCHIVE ]]; then exit 83; fi
        ;;
    *) exit 84 ;;
esac
MOCK
cat > "$TEST_MOCKS/df" <<'MOCK'
#!/usr/bin/env bash
available=100000000
if [[ ${TEST_DISK_LOW:-0} == 1 && $* == *"$TEST_CACHE" ]]; then available=100; fi
if [[ ${TEST_DROP_AFTER_FIRST:-0} == 1 && $* == *"$TEST_CACHE" ]] &&
    grep -Fqx 'brew upgrade --cask --greedy first' "$TEST_LOG"; then
    available=100
fi
printf 'Filesystem 1024-blocks Used Available Capacity Mounted on\nmock 100000000 0 %s 0%% /\n' "$available"
MOCK
cat > "$TEST_MOCKS/mas" <<'MOCK'
#!/usr/bin/env bash
printf 'mas %s\n' "$*" >> "$TEST_LOG"
case "$*" in
    outdated) printf '  123 App Name (1 -> 2)\n456 Other App (2 -> 3)\n' ;;
    'upgrade 123'|'upgrade 456') ;;
    *) exit 85 ;;
esac
MOCK
cat > "$TEST_MOCKS/composer" <<'MOCK'
#!/usr/bin/env bash
printf 'composer %s\n' "$*" >> "$TEST_LOG"
case "$*" in
    'list --raw')
        if [[ ${TEST_COMPOSER_PACKAGED:-0} == 0 ]]; then echo 'self-update  description'; fi
        echo 'global  description'
        ;;
    'self-update'|'global update') ;;
    *) exit 86 ;;
esac
MOCK
chmod +x "$TEST_MOCKS/"*

fail() { printf 'FAIL %s\n' "$*" >&2; exit 1; }
expect_status() {
    local expected=$1 status=0
    shift
    "$upall" "$@" > "$sandbox/output" 2>&1 || status=$?
    if [[ $status != "$expected" ]]; then
        cat "$sandbox/output" >&2
        fail "expected exit $expected, got $status for $*"
    fi
}
logged() { grep -Fxq -- "$1" "$TEST_LOG" || fail "missing call $1"; }
not_logged() {
    if grep -Fxq -- "$1" "$TEST_LOG"; then fail "unexpected call $1"; fi
}
contains() { grep -Fq -- "$1" "$sandbox/output" || fail "missing output $1"; }
reset_log() { : > "$TEST_LOG"; }

expect_status 0 --version
contains 'upall version 1.5.0'
expect_status 0 --help
contains '--min-free-gib'
expect_status 0 --dry-run --low-disk
contains 'Upgrade outdated casks one at a time'
[[ ! -s $TEST_LOG && ! -e $UPALL_STATE_DIR ]] || fail 'dry run changed state or called an updater'
expect_status 2 --min-free-gib 05
expect_status 2 --cask --formula
expect_status 2 --unknown
echo 'PASS CLI, validation and side-effect-free dry run'

TEST_REQUIRE_REMOVAL=1 expect_status 0 --cask --low-disk
expected=$(printf '%s\n' 'brew --prefix' 'brew --cache' 'brew update' \
    'brew outdated --cask --quiet --greedy' 'brew upgrade --cask --greedy first' \
    'brew --cache --cask first' 'brew upgrade --cask --greedy second' 'brew --cache --cask second')
[[ $(cat "$TEST_LOG") == "$expected" ]] || fail 'unexpected cask command order'
[[ ! -e $TEST_ARCHIVE && -e $TEST_CACHE/keep ]] || fail 'cleanup was not selective'
contains 'Succeeded (3)'
echo 'PASS sequential casks and selective cleanup'

reset_log
touch "$TEST_ARCHIVE"
TEST_FAIL_FIRST=1 expect_status 1 --cask --low-disk
logged 'brew upgrade --cask --greedy second'
not_logged 'brew --cache --cask first'
[[ -f $TEST_ARCHIVE && -f $UPALL_STATE_DIR/progress ]] || fail 'failed install lost cache or progress'
contains 'Failed cask/first'
reset_log
expect_status 2 --resume --formula
expect_status 0 --resume --cask --low-disk
not_logged 'brew update'
not_logged 'brew upgrade --cask --greedy second'
logged 'brew upgrade --cask --greedy first'
contains 'completed earlier'
[[ ! -e $UPALL_STATE_DIR/progress ]] || fail 'completed resume left progress'
echo 'PASS failure isolation and resume'

reset_log
TEST_INTERRUPT=1 expect_status 143 --cask
contains 'Interrupted'
[[ -f $UPALL_STATE_DIR/progress && ! -e $UPALL_STATE_DIR/lock ]] ||
    fail 'interruption did not preserve progress and release lock'
not_logged 'brew upgrade --cask --greedy second'
reset_log
expect_status 0 --resume --cask
not_logged 'brew update'
logged 'brew upgrade --cask --greedy second'
echo 'PASS termination and resume'

reset_log
touch "$TEST_ARCHIVE"
TEST_DROP_AFTER_FIRST=1 expect_status 1 --cask
logged 'brew upgrade --cask --greedy first'
not_logged 'brew upgrade --cask --greedy second'
contains 'cask/second (disk space check)'
expect_status 0 --cleanup
logged 'brew cleanup'
[[ -f $UPALL_STATE_DIR/progress ]] || fail 'cleanup erased pending updates'
expect_status 0 --resume --cask
echo 'PASS free-space recheck and cleanup while an update is pending'

reset_log
TEST_DISK_LOW=1 expect_status 1 --cask
not_logged 'brew update'
TEST_DISK_LOW=1 expect_status 0 --cask --resume --min-free-gib 0
logged 'brew upgrade --cask --greedy second'
echo 'PASS cache volume check and threshold override on resume'

reset_log
TEST_CACHE_OVERRIDE="$TEST_CACHE/keep" expect_status 0 --cask --low-disk
contains 'unexpected download path'
[[ -e $TEST_CACHE/keep ]] || fail 'removed a file outside downloads'
rm "$TEST_ARCHIVE"
ln -s "$TEST_CACHE/keep" "$TEST_ARCHIVE"
expect_status 0 --cask --low-disk
contains 'unexpected download path'
[[ -L $TEST_ARCHIVE && -e $TEST_CACHE/keep ]] || fail 'removed symlink or target'
echo 'PASS unexpected cache paths and symlinks are preserved'

reset_log
TEST_DISCOVERY_FAILURE=1 expect_status 1 --cask
contains 'Failed cask discovery'
not_logged 'brew upgrade --cask --greedy first'
expect_status 0 --resume --cask
echo 'PASS discovery failure and recovery'

reset_log
expect_status 0
logged "omz zsh $ZSH"
logged 'brew upgrade --formula git'
logged 'brew upgrade --formula owner/tap/tool@2'
logged 'mas upgrade 123'
logged 'mas upgrade 456'
logged 'composer self-update'
logged 'composer global update'
not_logged 'brew cleanup'
expect_status 0 --mas
reset_log
TEST_COMPOSER_PACKAGED=1 expect_status 0 --composer
not_logged 'composer self-update'
logged 'composer global update'
echo 'PASS complete workflow and packaged Composer'

mkdir "$UPALL_STATE_DIR/lock"
reset_log
expect_status 2 --mas
[[ ! -s $TEST_LOG ]] || fail 'concurrent run called an updater'
echo 'PASS concurrent run lock'
