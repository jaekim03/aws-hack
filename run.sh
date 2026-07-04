#!/usr/bin/env bash
# One-shot launcher: starts Neo4j, seeds the demo graph, and runs the Streamlit app.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if [ ! -d .venv ]; then
  echo "No .venv found. Create one first: python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt"
  exit 1
fi

# shellcheck disable=SC1091
source .venv/bin/activate

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example - set ANTHROPIC_API_KEY before asking questions."
fi

echo "Starting Neo4j..."
docker start cloud-permission-neo4j >/dev/null 2>&1 || docker compose up -d neo4j

echo "Waiting for Neo4j to accept connections..."
until docker exec cloud-permission-neo4j cypher-shell -u neo4j -p password "RETURN 1" >/dev/null 2>&1; do
  sleep 1
done

echo "Seeding demo graph..."
python scripts/seed.py

echo "Launching Streamlit app on http://localhost:8501 ..."
exec streamlit run cloud_permission_analyzer/streamlit_app.py
