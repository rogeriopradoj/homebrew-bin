#!/usr/bin/env bash
set -euo pipefail

gitupdate=$(cd "$(dirname "$0")/.." && pwd)/bin/gitupdate
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox/home" GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME='Gitupdate test' GIT_COMMITTER_NAME='Gitupdate test'
export GIT_AUTHOR_EMAIL='gitupdate@example.invalid' GIT_COMMITTER_EMAIL='gitupdate@example.invalid'
mkdir "$HOME"
GITUPDATE_TEST_GIT=$(command -v git)
export GITUPDATE_TEST_GIT
mkdir "$sandbox/mock"
cat > "$sandbox/mock/git" <<'MOCK'
#!/usr/bin/env bash
if [[ $1 == switch ]]; then
    exit 73
fi
exec "$GITUPDATE_TEST_GIT" "$@"
MOCK
chmod +x "$sandbox/mock/git"

expect_failure() {
    if "$gitupdate"; then
        printf '%s\n' 'Expected gitupdate to fail' >&2
        exit 1
    fi
}

[[ $("$gitupdate" --version) == 'gitupdate version 1.1.0'* ]]
cd "$sandbox"
expect_failure

for branch in main master; do
    remote="$sandbox/$branch.git"
    upstream="$sandbox/$branch-upstream"
    local_repo="$sandbox/$branch-local"
    git init --quiet --bare --initial-branch="$branch" "$remote"
    git clone --quiet "$remote" "$upstream"
    git -C "$upstream" commit --quiet --allow-empty -m 'Initial commit'
    git -C "$upstream" branch stale
    git -C "$upstream" push --quiet origin "$branch" stale

    git clone --quiet "$remote" "$local_repo"
    cd "$local_repo"
    git switch --quiet -c feature
    git -C "$upstream" commit --quiet --allow-empty -m 'Remote update'
    git -C "$upstream" push --quiet origin "$branch" :stale
    original=$(git rev-parse HEAD)

    touch untracked
    expect_failure
    [[ $(git branch --show-current) == feature && $(git rev-parse HEAD) == "$original" ]]
    git show-ref --verify --quiet refs/remotes/origin/stale
    rm untracked

    status=0
    PATH="$sandbox/mock:$PATH" "$gitupdate" || status=$?
    [[ $status == 73 && $(git branch --show-current) == feature ]]
    [[ $(git rev-parse HEAD) == "$original" ]]
    git show-ref --verify --quiet refs/remotes/origin/stale

    "$gitupdate"
    [[ $(git branch --show-current) == "$branch" ]]
    [[ $(git rev-parse HEAD) == "$(git -C "$upstream" rev-parse HEAD)" ]]
    [[ $(git rev-parse feature) == "$original" ]]
    if git show-ref --verify --quiet refs/remotes/origin/stale; then
        printf '%s\n' 'Stale remote-tracking ref was not pruned' >&2
        exit 1
    fi

    git commit --quiet --allow-empty -m 'Local change'
    local_commit=$(git rev-parse HEAD)
    git -C "$upstream" commit --quiet --allow-empty -m 'Divergent remote change'
    git -C "$upstream" push --quiet origin "$branch"
    expect_failure
    [[ $(git rev-parse HEAD) == "$local_commit" ]]
    printf 'PASS %s fast-forward, dirty worktree protection, pruning and divergence\n' "$branch"
done
