#!/usr/bin/env bash
# Arrête OpenMetadata et la base de la Banque Tamesna, sans rien supprimer.
# Redémarrage : bash openmetadata/demarrer.sh
set -euo pipefail
cd "$(dirname "$0")"
docker compose -f docker-compose.yml -f docker-compose.tamesna.yml --profile ingestion stop
