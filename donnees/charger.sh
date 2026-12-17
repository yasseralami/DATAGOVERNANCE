#!/usr/bin/env bash
# Crée et charge les deux bases de la Banque Tamesna (banque fictive) :
#   tamesna_lab : extrait guidé (périmètre pilote), pour les labs ;
#   tamesna     : jeu complet, pour le projet.
# Connexion : variables PGHOST, PGPORT, PGUSER, PGPASSWORD (fixées par le Codespace).
# Usage : bash donnees/charger.sh            (les deux bases)
#         bash donnees/charger.sh tamesna_lab (une seule base)
set -euo pipefail
export PGOPTIONS="${PGOPTIONS:-} -c client_min_messages=warning"
ICI="$(cd "$(dirname "$0")" && pwd)"
BASES="${*:-tamesna_lab tamesna}"
for base in $BASES; do
  psql -v ON_ERROR_STOP=1 -q -d postgres -c "DROP DATABASE IF EXISTS $base" -c "CREATE DATABASE $base"
  psql -v ON_ERROR_STOP=1 -q -d "$base" -f "$ICI/schema.sql"
  (cd "$ICI/$base" && psql -v ON_ERROR_STOP=1 -q -d "$base" -f charger.sql)
  echo "Base $base chargée."
done
