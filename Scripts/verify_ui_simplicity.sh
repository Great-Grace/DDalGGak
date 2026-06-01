#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

fail() {
  printf 'verify_ui_simplicity: %s\n' "$1" >&2
  exit 1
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

deny_pattern() {
  local pattern="$1"
  local path="$2"
  if search_pattern "$pattern" "$path"; then
    fail "denied decorative pattern found: $pattern"
  fi
}

require_pattern 'MenuBarExtra' Sources/KeyCapApp/KeyCapApp.swift
require_pattern 'menuBarExtraStyle\(\.window\)' Sources/KeyCapApp/KeyCapApp.swift
if search_pattern 'WindowGroup' Sources/KeyCapApp/KeyCapApp.swift; then
  fail 'normal launch must stay menu-bar-only'
fi

require_pattern 'KeyCapPalette\.panel' Sources/KeyCapApp/ContentView.swift
require_pattern 'Keyboard sounds' Sources/KeyCapApp/ContentView.swift
require_pattern 'Listen' Sources/KeyCapApp/ContentView.swift
require_pattern 'pause.fill' Sources/KeyCapApp/ContentView.swift
require_pattern 'power' Sources/KeyCapApp/ContentView.swift
require_pattern 'Refresh permission' Sources/KeyCapApp/ContentView.swift
require_pattern 'statusText' Sources/KeyCapApp/ContentView.swift
require_pattern 'selectedProfile' Sources/KeyCapApp/ContentView.swift
require_pattern 'frame\(width: 340\)' Sources/KeyCapApp/ContentView.swift

deny_pattern 'LinearGradient' Sources/KeyCapApp/ContentView.swift
deny_pattern '\.shadow\(' Sources/KeyCapApp/ContentView.swift
deny_pattern 'cornerRadius: 20' Sources/KeyCapApp/ContentView.swift

printf 'verify_ui_simplicity: passed\n'
