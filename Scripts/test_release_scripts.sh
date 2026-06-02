#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

fail() {
  printf 'test_release_scripts: %s\n' "$1" >&2
  exit 1
}

assert_contains() {
  local needle="$1"
  local path="$2"
  grep -F -- "$needle" "$path" >/dev/null || {
    cat "$path" >&2
    fail "expected output to contain: $needle"
  }
}

assert_not_contains() {
  local needle="$1"
  local path="$2"
  if grep -F -- "$needle" "$path" >/dev/null; then
    cat "$path" >&2
    fail "expected output not to contain: $needle"
  fi
}

run_expect_failure() {
  local output_file="$1"
  shift
  if "$@" >"$output_file" 2>&1; then
    cat "$output_file" >&2
    fail "command unexpectedly passed: $*"
  fi
}

run_expect_success() {
  local output_file="$1"
  shift
  if ! "$@" >"$output_file" 2>&1; then
    cat "$output_file" >&2
    fail "command unexpectedly failed: $*"
  fi
}

make_fixture() {
  local fixture="$1"

  mkdir -p \
    "$fixture/Scripts" \
    "$fixture/.github/workflows" \
    "$fixture/Docs" \
    "$fixture/Assets"

  cp "$ROOT_DIR/Scripts/package_app.sh" "$fixture/Scripts/package_app.sh"
  cp "$ROOT_DIR/Scripts/release_github.sh" "$fixture/Scripts/release_github.sh"
  cp "$ROOT_DIR/Scripts/security_check.sh" "$fixture/Scripts/security_check.sh"
  cp "$ROOT_DIR/Scripts/test_release_scripts.sh" "$fixture/Scripts/test_release_scripts.sh"
  cp "$ROOT_DIR/.github/workflows/release.yml" "$fixture/.github/workflows/release.yml"
  cp -R "$ROOT_DIR/Sources" "$fixture/Sources"
  cp "$ROOT_DIR/Package.swift" "$fixture/Package.swift"
  cp "$ROOT_DIR/README.md" "$fixture/README.md"
  cp "$ROOT_DIR/SECURITY.md" "$fixture/SECURITY.md"
  cp "$ROOT_DIR/Docs/Privacy.md" "$fixture/Docs/Privacy.md"
  cp "$ROOT_DIR/Docs/GitHubRelease.md" "$fixture/Docs/GitHubRelease.md"
  printf 'icon' >"$fixture/Assets/DDalGGakIcon.icns"
}

make_stubs() {
  local bin_dir="$1"
  local log_file="$2"

  mkdir -p "$bin_dir"

  cat >"$bin_dir/swift" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf 'swift %s\n' "$*" >>"$STUB_LOG"
if [[ "${1:-}" == "build" ]]; then
  if [[ "$*" == *"--show-bin-path"* ]]; then
    printf '.build/release\n'
    exit 0
  fi
  mkdir -p .build/release
  cat >.build/release/DDalGGak.c <<'C'
int main(void) {
  return 0;
}
C
  cc .build/release/DDalGGak.c -o .build/release/DDalGGak
  chmod +x .build/release/DDalGGak
  mkdir -p .build/release/DDalGGak_DDalGGakMac.bundle
  printf 'sample' >.build/release/DDalGGak_DDalGGakMac.bundle/blue.wav
fi
STUB

  cat >"$bin_dir/codesign" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf 'codesign %s\n' "$*" >>"$STUB_LOG"
/usr/bin/codesign "$@"
STUB

  cat >"$bin_dir/ditto" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf 'ditto %s\n' "$*" >>"$STUB_LOG"
destination="${@: -1}"
mkdir -p "$(dirname "$destination")"
printf 'zip' >"$destination"
STUB

  cat >"$bin_dir/shasum" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf 'shasum %s\n' "$*" >>"$STUB_LOG"
if [[ "${1:-}" == "-a" && "${2:-}" == "256" && "${3:-}" == "-c" ]]; then
  printf '%s: OK\n' "${4:-SHA256SUMS}"
else
  printf '0000000000000000000000000000000000000000000000000000000000000000  %s\n' "${@: -1}"
fi
STUB

  cat >"$bin_dir/git" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf 'git %s\n' "$*" >>"$STUB_LOG"
case "${1:-}" in
  status)
    printf ' M README.md\n'
    ;;
  rev-parse)
    if [[ "${2:-}" == "--is-inside-work-tree" ]]; then
      printf 'true\n'
    else
      exit 1
    fi
    ;;
  remote)
    printf 'https://example.invalid/DDalGGak.git\n'
    ;;
  tag|push)
    ;;
esac
STUB

  chmod +x "$bin_dir/swift" "$bin_dir/codesign" "$bin_dir/ditto" "$bin_dir/shasum" "$bin_dir/git"
  : >"$log_file"
}

test_release_rejects_non_semver_tag() {
  local output_file="$1"

  run_expect_failure "$output_file" "$ROOT_DIR/Scripts/release_github.sh" --version 1.2.3 --dry-run
  assert_contains 'version must look like vX.Y.Z' "$output_file"
}

test_package_rejects_invalid_build_number_before_building() {
  local temp_dir="$1"
  local output_file="$2"
  local fixture="$temp_dir/fixture"

  make_fixture "$fixture"
  run_expect_failure "$output_file" env DDALGGAK_BUILD_NUMBER=abc "$fixture/Scripts/package_app.sh"
  assert_contains 'invalid DDALGGAK_BUILD_NUMBER: abc' "$output_file"
}

test_release_dry_run_runs_gates_without_clean_worktree_requirement() {
  local temp_dir="$1"
  local output_file="$2"
  local fixture="$temp_dir/fixture"
  local bin_dir="$temp_dir/bin"
  local log_file="$temp_dir/stubs.log"

  make_fixture "$fixture"
  make_stubs "$bin_dir" "$log_file"

  run_expect_success "$output_file" \
    env PATH="$bin_dir:$PATH" STUB_LOG="$log_file" \
    "$fixture/Scripts/release_github.sh" --version v1.2.3 --dry-run

  assert_contains 'release_github: dry-run passed' "$output_file"
  assert_contains 'would run git tag v1.2.3' "$output_file"
  assert_contains 'swift test' "$log_file"
  assert_contains 'swift build -c release --product DDalGGak' "$log_file"
  assert_contains 'swift build -c release --show-bin-path' "$log_file"
  assert_contains 'codesign --verify --deep --strict dist/DDalGGak.app' "$log_file"
  assert_contains 'shasum -a 256 -c SHA256SUMS' "$log_file"
  assert_not_contains 'git status --porcelain' "$log_file"
  [[ -f "$fixture/dist/DDalGGak.app/Contents/Resources/BuiltInSamples/blue.wav" ]] || fail 'sample resource bundle was not packaged'
}

main() {
  local temp_dir
  local output_file

  temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/ddalggak-release-tests.XXXXXX")"
  trap "rm -rf -- '$temp_dir'" EXIT
  output_file="$temp_dir/output.log"

  test_release_rejects_non_semver_tag "$output_file"
  test_package_rejects_invalid_build_number_before_building "$temp_dir" "$output_file"
  rm -rf "$temp_dir/fixture"
  test_release_dry_run_runs_gates_without_clean_worktree_requirement "$temp_dir" "$output_file"

  printf 'test_release_scripts: passed\n'
}

main "$@"
