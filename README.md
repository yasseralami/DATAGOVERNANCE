# DATAGOVERNANCE — Data Management (ENSIAS, BI&A)

Dépôt du cours M.5.4.3 Data Management : énoncés des labs et environnement de travail (GitHub Codespace). Les données sont celles de la **Banque Tamesna**, une banque **fictive** : aucune donnée réelle, aucune personne réelle.

## Démarrer (une fois)

1. **Ouvrir un Codespace** sur ce dépôt : *Code → Codespaces → Create codespace on main*. Le Codespace est personnel et utilise votre quota gratuit ; aucun dépôt à créer. Le premier démarrage installe le client PostgreSQL et charge les deux bases ; attendre la fin de la configuration (dernier message du journal : `tamesna_lab : 1679 clients`).
2. **Vérifier** dans un nouveau terminal :

```bash
psql -c "SELECT count(*) FROM core.clients;"     # 1679
```

3. **Aux séances suivantes**, rouvrir le même Codespace (*github.com/codespaces*) : en créer un nouveau repartirait de zéro.

## Les deux bases

| Base | Contenu | Usage |
|---|---|---|
| `tamesna_lab` | extrait guidé (périmètre pilote : agences de Rabat, Salé, Témara, Tamesna, Kénitra, Skhirat) | labs |
| `tamesna` | jeu complet | projet |

Chaque base contient quatre schémas, un par système de la banque : `core` (cœur bancaire), `crm`, `credit` et `ref` (référentiels). `psql` sans paramètre ouvre `tamesna_lab` ; `psql -d tamesna` ouvre le jeu complet.

## Recharger les données

Après une erreur ou une modification malheureuse, on repart des fichiers d'origine :

```bash
bash donnees/charger.sh               # efface et recharge les deux bases
bash donnees/charger.sh tamesna_lab   # une seule base
```

## Arrêter le Codespace après chaque séance

Un Codespace allumé consomme votre quota gratuit, même sans activité. En fin de séance : *github.com/codespaces → ⋯ → Stop codespace*. Vos fichiers et vos bases sont conservés jusqu'au prochain démarrage.

## Contenu

| Chemin | Rôle |
|---|---|
| `labs/` | énoncés des labs (pages HTML) |
| `donnees/` | tables de la Banque Tamesna en CSV, `schema.sql` et `charger.sh` |
| `openmetadata/` | configuration d'OpenMetadata (labs 2 et 3), ajoutée avant le Lab 2 |
| `.devcontainer/` | Codespace : Python 3.12 et PostgreSQL 17 |

## Règles

- Ne jamais importer de donnée réelle dans le Codespace, même pour un essai.
- Ne pas modifier les fichiers de `donnees/` : travailler dans les bases, et recharger si besoin.
