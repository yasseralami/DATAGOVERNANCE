#!/usr/bin/env bash
# Démarre OpenMetadata 2.1.1 et la base de la Banque Tamesna (banque fictive).
# Usage : bash openmetadata/demarrer.sh              (sans le conteneur d'ingestion)
#         bash openmetadata/demarrer.sh --ingestion  (avec le conteneur d'ingestion Airflow)
# Les données sont conservées entre deux démarrages. Arrêt : bash openmetadata/arreter.sh
set -euo pipefail
cd "$(dirname "$0")"
COMPOSE=(docker compose -f docker-compose.yml -f docker-compose.tamesna.yml)

if [ "${1:-}" = "--ingestion" ]; then
  COMPOSE+=(--profile ingestion)
else
  export PIPELINE_SERVICE_CLIENT_ENABLED=false
fi

SECONDS=0
"${COMPOSE[@]}" up -d

echo "Attente de la base de la Banque Tamesna…"
until [ "$(docker inspect --format '{{.State.Health.Status}}' tamesna_db 2>/dev/null)" = "healthy" ]; do sleep 2; done
if [ "$("${COMPOSE[@]}" exec -T db psql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'tamesna_lab'")" != "1" ]; then
  "${COMPOSE[@]}" exec -T -e PGUSER=postgres db bash /donnees/charger.sh
fi
for base in tamesna_lab tamesna; do
  "${COMPOSE[@]}" exec -T db psql -U postgres -q -d "$base" -c "CREATE EXTENSION IF NOT EXISTS pg_stat_statements"
done

echo "Attente d'OpenMetadata (plusieurs minutes au premier démarrage)…"
# Le serveur et Elasticsearch (recherche, page Explorer) doivent tous deux répondre : après une réouverture
# du Codespace, le serveur revient seul, pas Elasticsearch.
pret() { [ "$(docker inspect --format '{{.State.Health.Status}}' "$1" 2>/dev/null)" = "healthy" ]; }
until pret openmetadata_server && pret openmetadata_elasticsearch; do
  if [ "$SECONDS" -gt 1800 ]; then
    echo "OpenMetadata n'est pas prêt après 30 min. État des conteneurs :"
    "${COMPOSE[@]}" ps
    exit 1
  fi
  sleep 5
done
echo "OpenMetadata est prêt après ${SECONDS} s : http://localhost:8585"
