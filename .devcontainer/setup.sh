#!/usr/bin/env bash
# First-time setup inside a codespace (runs once, when it is created): system packages,
# Python and website packages, database tables and the public order data.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== OCR (Tesseract, English + Hindi)"
sudo apt-get update -qq
sudo apt-get install -y -qq tesseract-ocr tesseract-ocr-hin >/dev/null

echo "== Python packages"
pip install -q --user uv
export PATH="$HOME/.local/bin:$PATH"
(cd backend && uv sync --frozen)
[ -f backend/.env ] || cp backend/.env.example backend/.env

echo "== Website packages"
(cd frontend && npm ci --no-audit --no-fund)

echo "== Database"
bash .devcontainer/db.sh
(cd backend && .venv/bin/python -m alembic upgrade head)

echo "== Public order data (search and hearings)"
git lfs install --local >/dev/null
git lfs pull --include "release/nyayasim-public-orders.dump"
if [ -s release/nyayasim-public-orders.dump ] && ! head -c 200 release/nyayasim-public-orders.dump | grep -q "git-lfs"; then
  bash infra/import-data.sh release/nyayasim-public-orders.dump || echo "Order data not loaded (the app still runs; search finds nothing)."
else
  echo "Order data file not available (Git LFS); the app still runs, but search finds nothing."
fi
echo "== Setup done"
