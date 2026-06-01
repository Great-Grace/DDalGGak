#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

fail() {
  printf 'security_check: %s\n' "$1" >&2
  exit 1
}

require_file() {
  local path="$1"
  [[ -f "$path" ]] || fail "missing required file: $path"
}

search_pattern() {
  local pattern="$1"
  shift
  if command -v rg >/dev/null 2>&1; then
    rg -n "$pattern" "$@"
  else
    grep -R -E -n -- "$pattern" "$@"
  fi
}

require_pattern() {
  local pattern="$1"
  local path="$2"
  search_pattern "$pattern" "$path" >/dev/null || fail "missing pattern '$pattern' in $path"
}

line_number_after() {
  local pattern="$1"
  local path="$2"
  local minimum="$3"
  local line
  line="$(search_pattern "$pattern" "$path" | awk -F: -v minimum="$minimum" '
    {
      line = ($1 ~ /^[0-9]+$/) ? $1 : $2
      if (line > minimum) {
        print line
        exit
      }
    }
  ' || true)"
  [[ -n "$line" ]] || fail "missing ordered pattern '$pattern' after line $minimum in $path"
  printf '%s\n' "$line"
}

require_ordered_patterns() {
  local path="$1"
  shift
  local previous=0
  local pattern
  local current

  for pattern in "$@"; do
    current="$(line_number_after "$pattern" "$path" "$previous")"
    previous="$current"
  done
}

deny_pattern() {
  local pattern="$1"
  shift
  local findings_file
  findings_file="$(mktemp "${TMPDIR:-/tmp}/ddalggak-security-deny.XXXXXX")"
  trap 'rm -f "$findings_file"' RETURN
  if search_pattern "$pattern" "$@" >"$findings_file"; then
    cat "$findings_file" >&2
    fail "denied pattern found: $pattern"
  fi
  rm -f "$findings_file"
  trap - RETURN
}

check_runtime_network_surface() {
  deny_pattern 'URLSession|Network\.|NWConnection|NWTCP|NWUDP|CFSocket|CFStream|GCDAsyncSocket|Darwin\.(socket|connect|bind|listen)\(|Glibc\.(socket|connect|bind|listen)\(' Sources/DDalGGakCore Sources/DDalGGakMac Package.swift
  deny_pattern 'Network\.|NWConnection|NWTCP|NWUDP|CFSocket|CFStream|GCDAsyncSocket|Darwin\.(socket|connect|bind|listen)\(|Glibc\.(socket|connect|bind|listen)\(' Sources/DDalGGakApp
  require_pattern 'URLSession\.shared\.download' Sources/DDalGGakApp/ReleaseUpdater.swift
  require_pattern 'SHA256\.hash' Sources/DDalGGakApp/ReleaseUpdater.swift
  require_pattern 'latest/download' Sources/DDalGGakApp/DDalGGakLinks.swift
  deny_pattern 'GH_TOKEN|GITHUB_TOKEN|github_pat_|ghp_|sk-[A-Za-z0-9]' Sources/DDalGGakApp/ReleaseUpdater.swift Sources/DDalGGakApp/DDalGGakLinks.swift
}

check_privacy_surface() {
  deny_pattern 'NSAppleEventsUsageDescription|NSCameraUsageDescription|NSMicrophoneUsageDescription|NSLocation|NSContactsUsageDescription|NSCalendarsUsageDescription|NSScreenCaptureUsageDescription' Scripts/package_app.sh Sources Package.swift
  require_pattern 'NSInputMonitoringUsageDescription' Scripts/package_app.sh
  require_pattern 'does not store typed characters' Scripts/package_app.sh
  require_pattern 'does not store typed characters' Docs/Privacy.md
  require_pattern '100% Local-Only Guarantee' Docs/Privacy.md
  require_pattern 'User-Initiated Update Check' Docs/Privacy.md
}

check_release_artifacts() {
  require_file Scripts/release_github.sh
  require_file Scripts/test_release_scripts.sh
  require_pattern 'codesign --force --deep --sign -' Scripts/package_app.sh
  require_pattern 'DDalGGak_DDalGGakMac.bundle' Scripts/package_app.sh
  require_pattern 'shasum -a 256 DDalGGak.zip > SHA256SUMS' Scripts/package_app.sh
  require_pattern 'simulate-key-count 100' Scripts/release_github.sh
  deny_pattern 'GH_TOKEN|GITHUB_TOKEN|secrets\.|gh release create' Scripts/release_github.sh
}

check_github_workflow_surface() {
  require_file .github/workflows/release.yml
  deny_pattern 'pull_request_target|secrets\.' .github/workflows
  require_pattern 'permissions:' .github/workflows/release.yml
  require_pattern 'contents: read' .github/workflows/release.yml
  require_pattern 'contents: write' .github/workflows/release.yml
  require_pattern 'persist-credentials: false' .github/workflows/release.yml
  require_pattern 'Scripts/security_check.sh' .github/workflows/release.yml
  require_pattern 'Scripts/test_release_scripts.sh' .github/workflows/release.yml
  require_pattern 'gh release create' .github/workflows/release.yml
  require_pattern 'simulate-key-count 100' .github/workflows/release.yml
  require_ordered_patterns .github/workflows/release.yml \
    'name: Publish GitHub Release' \
    'name: Package release artifact' \
    'name: Verify ad-hoc signature' \
    'name: Run packaged smoke test' \
    'gh release create'

  while IFS= read -r line; do
    case "$line" in
      *'uses: actions/checkout@v6.0.2'*) ;;
      *) fail "workflow action is not on the reviewed allowlist: $line" ;;
    esac
  done < <(search_pattern 'uses:' .github/workflows/release.yml || true)
}

check_distribution_docs() {
  require_file SECURITY.md
  require_file Docs/GitHubRelease.md
  require_pattern 'Scripts/release_github.sh' README.md
  require_pattern 'Scripts/release_github.sh' Docs/GitHubRelease.md
  require_pattern 'GitHub Releases' Docs/GitHubRelease.md
  require_pattern 'Developer ID' Docs/GitHubRelease.md
  require_pattern 'not notarized' Docs/GitHubRelease.md
  require_pattern 'SHA256SUMS' Docs/GitHubRelease.md
  require_pattern 'Security Policy' SECURITY.md
  require_pattern '100% local' SECURITY.md
  require_pattern 'user-initiated updater' SECURITY.md
}

check_runtime_network_surface
check_privacy_surface
check_release_artifacts
check_github_workflow_surface
check_distribution_docs

printf 'security_check: passed\n'
