#!/bin/bash
# Double-click to update book.kiyoguan.cc on the Oracle VPS.
# Builds here from the last COMMIT (uncommitted changes are left out), then sends the image over.
# Keys are not sent: they already live in /srv/book/.env on the VPS.
set -euo pipefail
cd "$(dirname "$0")"
VPS=ubuntu@150.136.51.147
val() { grep "^$1=" .env.local | head -1 | cut -d= -f2- | sed -E 's/^"(.*)"$/\1/'; }

git archive --format=tar HEAD | docker buildx build --platform linux/amd64 -f Dockerfile.vps \
  --build-arg NEXT_PUBLIC_SUPABASE_URL="$(val NEXT_PUBLIC_SUPABASE_URL)" \
  --build-arg NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY="$(val NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY)" \
  -t reading-record-vps:latest --load -

ssh "$VPS" 'docker image inspect reading-record-vps:latest >/dev/null 2>&1 && docker tag reading-record-vps:latest reading-record-vps:previous || true'
docker save reading-record-vps:latest | gzip -1 | ssh "$VPS" 'gunzip | docker load'
scp -q deploy/vps/compose.yml "$VPS":/srv/book/compose.yml
ssh "$VPS" 'cd /srv/book && docker compose up -d && docker compose ps'
echo "Done. Live: https://book.kiyoguan.cc"
