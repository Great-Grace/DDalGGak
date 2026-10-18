#!/usr/bin/env bash
# Builds the Windows release zip in CI (Windows runner), verifies it, and uploads it to the private
# R2 bucket that /api/download?os=windows reads. Then set WINDOWS_DOWNLOAD_FILE in web/wrangler.toml.
# usage: Scripts/release_windows.sh <version>     e.g. Scripts/release_windows.sh 1.1.0
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:?usage: Scripts/release_windows.sh <version>}"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "release_windows: version must look like 1.2.3" >&2; exit 1; }
ZIP="DDalGGak-${VERSION}-windows-x64.zip"
BUCKET="ddalggak-releases"
REF="$(git branch --show-current)"
OUT="dist/windows-${VERSION}"

[[ -z "$(git status --porcelain -- windows Localizations Sources/DDalGGakMac/Resources/Sounds)" ]] ||
  { echo "release_windows: commit and push windows/, Localizations/ and sounds first (CI builds the pushed ref)" >&2; exit 1; }

started="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
gh workflow run windows.yml --ref "$REF" -f version="$VERSION"
echo "release_windows: waiting for the Windows workflow on $REF ..."
run_id=""
for _ in $(seq 1 30); do
  run_id="$(gh run list --workflow windows.yml --branch "$REF" --event workflow_dispatch --limit 5 \
    --json databaseId,createdAt --jq "[.[] | select(.createdAt >= \"$started\")][0].databaseId // empty")"
  [[ -n "$run_id" ]] && break
  sleep 5
done
[[ -n "$run_id" ]] || { echo "release_windows: workflow run did not start" >&2; exit 1; }
gh run watch "$run_id" --exit-status >/dev/null

rm -rf "$OUT" && mkdir -p "$OUT"
gh run download "$run_id" -n DDalGGak-windows-x64 -D "$OUT"
# The checksum file is written on Windows (CRLF); drop the CR before checking.
(cd "$OUT" && tr -d '\r' <"$ZIP.sha256" | shasum -a 256 -c -)

(cd web && npx wrangler r2 object put "$BUCKET/$ZIP" --file "../$OUT/$ZIP" --content-type application/zip --remote)
echo "release_windows: uploaded $ZIP ($(wc -c <"$OUT/$ZIP" | tr -d ' ') bytes) from run $run_id"
echo "release_windows: set WINDOWS_DOWNLOAD_FILE = \"$ZIP\" in web/wrangler.toml, then npm run deploy"
