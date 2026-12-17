#!/usr/bin/env bash
# Premier démarrage du Codespace : client PostgreSQL 17, puis chargement des deux bases de la Banque Tamesna (fictive).
set -euo pipefail

echo "Installation du client PostgreSQL 17…"
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql-common >/dev/null
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y >/dev/null
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postgresql-client-17 >/dev/null

echo "Attente de PostgreSQL…"
for i in $(seq 1 60); do
  pg_isready -q && break
  sleep 1
done
pg_isready

bash donnees/charger.sh
psql -At -c "SELECT 'tamesna_lab : ' || count(*) || ' clients' FROM core.clients"
