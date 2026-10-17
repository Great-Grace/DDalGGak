#!/usr/bin/env bash
# Builds the site with the release zip and uploads it to Cloudflare Pages (direct upload).
# usage: npm run deploy -- <version> [--branch preview]
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="${1:?usage: npm run deploy -- <version> [--branch <name>]}"; shift
ZIP="../dist/DDalGGak-${VERSION}-macos-arm64.zip"
[[ -f "$ZIP" ]] || { echo "deploy: missing $ZIP (run DDALGGAK_VERSION=$VERSION Scripts/package_app.sh)" >&2; exit 1; }

npm run build:release
mkdir -p dist/releases
cp "$ZIP" dist/releases/
grep -q "DOWNLOAD_FILE = \"$(basename "$ZIP")\"" wrangler.toml || echo "deploy: warning: wrangler.toml DOWNLOAD_FILE is not $(basename "$ZIP")" >&2
npx wrangler pages deploy dist --project-name ddalggak "$@"
