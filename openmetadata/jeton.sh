# Saisie du jeton du bot d'ingestion d'OpenMetadata : il n'est ni affiché ni écrit dans un fichier.
# À lancer avec « source », pour que la variable OM_JWT reste dans le terminal :
#   source openmetadata/jeton.sh
# Où copier le jeton : Paramètres → Agents Numériques → ingestion-bot (icône de copie).
# À refaire dans chaque nouveau terminal et après chaque arrêt du Codespace.
printf 'Collez le jeton, puis appuyez sur Entrée (rien ne s'\''affiche) : '
read -rs OM_JWT
echo
# Le collage peut ajouter des caractères invisibles : on ne garde que le jeton lui-même.
OM_JWT=$(printf '%s' "$OM_JWT" | grep -oE 'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+' | head -1)
if [ -z "$OM_JWT" ]; then
  echo "Aucun jeton reconnu dans le texte collé. Recopiez-le avec l'icône de copie et relancez la commande."
  unset OM_JWT
else
  om_code=$(curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $OM_JWT" "http://localhost:8585/api/v1/tables?limit=1")
  case "$om_code" in
    200) export OM_JWT
         echo "Jeton accepté par OpenMetadata : la variable OM_JWT est prête dans ce terminal." ;;
    000) echo "OpenMetadata ne répond pas. Lancez d'abord : bash openmetadata/demarrer.sh"
         unset OM_JWT ;;
    *)   echo "Jeton refusé par OpenMetadata (HTTP $om_code). Recopiez-le depuis la page de ingestion-bot et relancez la commande."
         unset OM_JWT ;;
  esac
  unset om_code
fi
