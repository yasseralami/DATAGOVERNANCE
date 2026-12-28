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

# Docker doit répondre. Dans un Codespace, son absence signale une mauvaise configuration :
# recréer le Codespace par « New with options », configuration « OpenMetadata ».
if ! docker info >/dev/null 2>&1; then
  echo "Démarrage impossible : Docker ne répond pas sur cette machine."
  echo "Codespace : recréez-le par « New with options » en choisissant la configuration « OpenMetadata »."
  echo "Poste personnel : lancez Docker, puis relancez cette commande."
  exit 1
fi

# Contrôle des ports (utile sur un poste personnel ; dans un Codespace, ils sont libres).
# Un port n'est contrôlé que si le conteneur du cours qui l'utilise n'est pas déjà en marche.
port_occupe() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }
en_marche() { [ -n "$(docker ps -q --filter "name=^$1\$")" ]; }
occupes=""
for couple in "3306:openmetadata_mysql" "9200:openmetadata_elasticsearch" "9300:openmetadata_elasticsearch" \
              "8585:openmetadata_server" "8586:openmetadata_server" "${TAMESNA_PORT:-5432}:tamesna_db"; do
  port="${couple%%:*}"
  conteneur="${couple##*:}"
  if ! en_marche "$conteneur" && port_occupe "$port"; then
    occupes="$occupes $port"
  fi
done
if [ -n "$occupes" ]; then
  echo "Démarrage impossible : port(s) déjà utilisé(s) par un autre programme de cette machine :$occupes"
  echo "Libérez-les, puis relancez cette commande. Cas fréquents :"
  echo "  3306 : un serveur MySQL ou MariaDB local (Linux : sudo systemctl stop mysql ; Windows : arrêter le service MySQL ; XAMPP ou WAMP : arrêter MySQL)"
  echo "  5432 : un serveur PostgreSQL local, à arrêter le temps du lab"
  echo "  8585, 8586, 9200, 9300 : une autre instance d'OpenMetadata ou d'Elasticsearch"
  exit 1
fi

SECONDS=0
"${COMPOSE[@]}" up -d

echo "Attente de la base de la Banque Tamesna…"
until [ "$(docker inspect --format '{{.State.Health.Status}}' tamesna_db 2>/dev/null)" = "healthy" ]; do sleep 2; done
if [ "$("${COMPOSE[@]}" exec -T db psql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'tamesna_lab'")" != "1" ]; then
  "${COMPOSE[@]}" exec -T -e PGUSER=postgres db bash /donnees/charger.sh
fi
for base in tamesna_lab tamesna; do
  "${COMPOSE[@]}" exec -T -e PGOPTIONS="-c client_min_messages=warning" db psql -U postgres -q -d "$base" -c "CREATE EXTENSION IF NOT EXISTS pg_stat_statements"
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
