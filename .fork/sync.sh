#!/usr/bin/env bash
# Moves this fork's changes onto the latest upstream Handy release, then says
# whether the resulting version still needs a release.
#
# The fork's changes are the diff between the upstream tag in .fork/base and
# this branch, minus .github/workflows: a push from GITHUB_TOKEN may not change
# workflow files, so the branch keeps its own workflows and only the app moves.
# The new tree is committed on top of the branch (not rebased), which keeps the
# push a fast-forward.
#
# Outputs (GITHUB_OUTPUT): ref, version, tag, release (true|false), upstream.
set -euo pipefail

BRANCH="${FORK_BRANCH:-language-shortcuts}"
UPSTREAM_REPO="${UPSTREAM_REPO:-cjpais/Handy}"
CONF="src-tauri/tauri.conf.json"
OUT="${GITHUB_OUTPUT:-/dev/stdout}"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

git remote get-url upstream >/dev/null 2>&1 ||
  git remote add upstream "https://github.com/${UPSTREAM_REPO}.git"
git fetch --quiet --no-tags upstream "+refs/tags/*:refs/upstream-tags/*"

latest="$(gh api "repos/${UPSTREAM_REPO}/releases/latest" --jq .tag_name)"
base="$(tr -d '[:space:]' < .fork/base)"
head="$(git rev-parse HEAD)"
echo "Upstream release: ${latest}; fork based on: ${base}"

set_version() { # file version
  sed -i -E "0,/\"version\": \"[^\"]*\"/s//\"version\": \"$2\"/" "$1"
}

if [ "$latest" != "$base" ]; then
  work="$(mktemp -d)"
  # The fork's changes, with its version reset to the base's so the version
  # line never conflicts with upstream's bump.
  git worktree add --quiet --detach "$work/ours" "$head"
  set_version "$work/ours/$CONF" "${base#v}"
  git -C "$work/ours" commit --quiet -am "tmp: version reset" --allow-empty
  ours="$(git -C "$work/ours" rev-parse HEAD)"
  git diff --binary "refs/upstream-tags/${base}" "$ours" -- . \
    ':(exclude).github/workflows' ':(exclude).fork' > "$work/fork.patch"
  git worktree remove --force "$work/ours"

  git checkout --quiet --detach "refs/upstream-tags/${latest}"
  if ! git apply --3way --index "$work/fork.patch"; then
    conflicts="$(git diff --name-only --diff-filter=U || true)"
    echo "::error::The fork's changes do not apply to ${latest}: ${conflicts}"
    {
      echo "conflict=true"
      echo "upstream=${latest}"
    } >> "$OUT"
    printf '%s\n' "$conflicts" > "${RUNNER_TEMP:-/tmp}/fork-conflicts.txt"
    exit 1
  fi

  # Keep the branch's own workflows and fork files.
  git rm -r --quiet --cached .github/workflows
  rm -rf .github/workflows
  git checkout "$head" -- .github/workflows .fork
  echo "$latest" > .fork/base
  set_version "$CONF" "${latest#v}-1"
  git add -A

  tree="$(git write-tree)"
  commit="$(git commit-tree "$tree" -p "$head" \
    -m "chore(fork): move language shortcuts onto upstream ${latest}")"
  git push --quiet origin "${commit}:refs/heads/${BRANCH}"
  git checkout --quiet --detach "$commit"
  head="$commit"
  echo "Pushed ${commit} (fork on ${latest})"
fi

version="$(git show "${head}:${CONF}" | grep -o -m1 '"version": "[^"]*"' | cut -d'"' -f4)"
tag="v${version}"
repo="${GITHUB_REPOSITORY:-sidlos/Handy}"
draft="$(gh release view "$tag" --repo "$repo" --json isDraft --jq .isDraft 2>/dev/null || echo missing)"
if [ "$draft" = "true" ]; then
  # A draft is what a failed run leaves behind; build it again from scratch.
  echo "Deleting the unfinished draft release ${tag}"
  gh release delete "$tag" --repo "$repo" --yes
  draft=missing
fi
if [ "$draft" = "false" ]; then
  release=false
  echo "Release ${tag} already exists; nothing to build"
else
  release=true
  echo "Release ${tag} is missing; building it"
fi

{
  echo "ref=${head}"
  echo "version=${version}"
  echo "tag=${tag}"
  echo "release=${release}"
  echo "upstream=${latest}"
  echo "conflict=false"
} >> "$OUT"
