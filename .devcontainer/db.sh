#!/usr/bin/env bash
# Start the database (PostgreSQL 17 + pgvector, Docker inside the codespace) and wait for it.
set -euo pipefail
cd "$(dirname "$0")/.."
for _ in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 2; done
docker compose -f infra/docker-compose.yml up -d postgres
for _ in $(seq 1 30); do
  docker compose -f infra/docker-compose.yml exec -T postgres pg_isready -U nyayasim >/dev/null 2>&1 && exit 0
  sleep 2
done
echo "Database did not become ready" >&2; exit 1
