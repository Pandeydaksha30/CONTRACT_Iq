#!/usr/bin/env bash
# Start database, API and website each time the codespace starts. Logs: /tmp/api.log, /tmp/web.log
set -euo pipefail
cd "$(dirname "$0")/.."
bash .devcontainer/db.sh

# The website's address as the browser sees it (https://<codespace>-3100.app.github.dev).
WEB="http://localhost:3100"
if [ -n "${CODESPACE_NAME:-}" ]; then
  WEB="https://${CODESPACE_NAME}-3100.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
  export CONTRACTIQ_COOKIE_SECURE=true
fi
export CONTRACTIQ_PUBLIC_URL="$WEB"
export CONTRACTIQ_CORS_ORIGINS="$WEB,http://localhost:3100,http://127.0.0.1:3100"
export CONTRACTIQ_ALLOW_DEMO_CASES=true
export API_URL="http://127.0.0.1:8000"

pkill -f "uvicorn app.main:app" 2>/dev/null || true
pkill -f "next dev" 2>/dev/null || true
(cd backend && .venv/bin/python -m alembic upgrade head)
(cd backend && setsid nohup .venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --proxy-headers >/tmp/api.log 2>&1 &)
(cd frontend && setsid nohup npx next dev -p 3100 >/tmp/web.log 2>&1 &)
echo "Website: $WEB   (logs: /tmp/api.log, /tmp/web.log)"
