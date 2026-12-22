#!/bin/sh
# Deploy site/ to Cloudflare Pages (project "garage-buddy-site"). Hosting migration step 2, 2026-12-20.
set -e
cd "$(dirname "$0")"
WRANGLER_HIDE_BANNER=true npx --yes wrangler@4.176.2 pages deploy site --project-name=garage-buddy-site --branch="${1:-main}" --commit-dirty=true
