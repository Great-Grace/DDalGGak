#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VERSION=""
DRY_RUN=0
SKIP_PUSH=0

fail() {
  printf 'release_github: %s\n' "$1" >&2
  exit 1
}

usage() {
  cat <<'USAGE'
usage: Scripts/release_github.sh --version vX.Y.Z [--dry-run] [--skip-push]

Runs the same local gates used by GitHub Actions. In real mode, creates
and pushes a semver tag; the GitHub workflow creates the draft release.
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version)
      [[ $# -ge 2 ]] || fail "--version requires a value"
      VERSION="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --skip-push)
      SKIP_PUSH=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      fail "unknown argument: $1"
      ;;
  esac
done

[[ -n "$VERSION" ]] || fail "--version is required"
[[ "$VERSION" =~ ^v[0-9]+(\.[0-9]+){2}([-+][A-Za-z0-9.-]+)?$ ]] || fail "version must look like vX.Y.Z"

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "required command missing: $1"
}

require_clean_git_for_release() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || fail "git repository required"
  [[ -z "$(git status --porcelain)" ]] || fail "git worktree must be clean"
  git remote get-url origin >/dev/null 2>&1 || fail "git remote origin required"
  if git rev-parse "$VERSION" >/dev/null 2>&1; then
    fail "tag already exists: $VERSION"
  fi
}

run_local_gates() {
  local plain_version="${VERSION#v}"
  export DDALGGAK_VERSION="$plain_version"
  export DDALGGAK_BUILD_NUMBER="${DDALGGAK_BUILD_NUMBER:-1}"

  printf '== swift test ==\n'
  swift test

  printf '\n== security check ==\n'
  Scripts/security_check.sh

  printf '\n== package app ==\n'
  Scripts/package_app.sh

  printf '\n== codesign verify ==\n'
  codesign --verify --deep --strict dist/DDalGGak.app

  printf '\n== packaged smoke ==\n'
  dist/DDalGGak.app/Contents/MacOS/DDalGGak \
    --smoke \
    --profile blue \
    --simulate-key-count 100 \
    --latency-log dist/release-smoke-latency.json \
    --startup-log dist/release-smoke-startup.json

  printf '\n== checksum verify ==\n'
  (cd dist && shasum -a 256 -c SHA256SUMS)
}

cd "$ROOT_DIR"
require_command swift
require_command codesign
require_command ditto
require_command shasum
require_command git

if [[ "$DRY_RUN" -eq 0 ]]; then
  require_clean_git_for_release
fi

run_local_gates

if [[ "$DRY_RUN" -eq 1 ]]; then
  printf '\nrelease_github: dry-run passed\n'
  printf 'release_github: would run git tag %s\n' "$VERSION"
  printf 'release_github: would run git push origin %s\n' "$VERSION"
  exit 0
fi

git tag "$VERSION"
if [[ "$SKIP_PUSH" -eq 1 ]]; then
  printf 'release_github: created local tag %s; push skipped\n' "$VERSION"
  exit 0
fi

git push origin "$VERSION"
printf 'release_github: pushed %s; GitHub Actions will create a draft release\n' "$VERSION"
