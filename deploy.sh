#!/bin/bash
# Publish the site to Cloudflare (Workers static assets). Leaves out account data, chat logs and local files,
# which the pages read from the GitHub repo instead.
set -euo pipefail
cd "$(dirname "$0")"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
rsync -a --exclude='.*' --exclude=/auth --exclude=/sw --exclude='log.txt' \
  --exclude='README.md' --exclude=/deploy.sh --exclude=/school/maths2 ./ "$out/"
[ "${1:-}" = "--build-only" ] && { rm -rf "$2"; cp -R "$out" "$2"; exit; }
cd "$out" # keep wrangler from picking up config or cache from the repo
npx wrangler deploy --assets "$out" --name "${CF_NAME:-ryans-study-hub}" --compatibility-date 2026-12-01
