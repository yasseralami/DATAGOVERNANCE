-- Chargement de la base tamesna_lab (Banque Tamesna, banque fictive).
-- À lancer depuis ce dossier, après schema.sql : psql -d tamesna_lab -f charger.sql
\set ON_ERROR_STOP on
\copy core.clients (id_client, nom, prenom, date_naissance, cin, adresse, telephone, code_agence, ville, code_pays_residence, date_maj) FROM 'core.clients.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy core.comptes (id_compte, id_client, type_compte, code_devise, date_ouverture, solde, rib, date_cloture) FROM 'core.comptes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy core.operations (id_operation, id_compte, date_operation, montant, libelle) FROM 'core.operations.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crm.contacts (id_contact, id_client_core, nom_complet, email, telephone, adresse, consentement_marketing, ville, date_maj) FROM 'crm.contacts.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy crm.interactions (id_interaction, id_contact, date_interaction, canal) FROM 'crm.interactions.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy credit.demandes (id_demande, id_client, nom_emprunteur, adresse_emprunteur, date_demande, montant_demande, revenu_mensuel_declare, score_interne) FROM 'credit.demandes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy credit.garanties (id_garantie, id_demande, type_garantie, valeur_estimee) FROM 'credit.garanties.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy credit.assurance_emprunteur (id_contrat, id_demande, questionnaire_sante) FROM 'credit.assurance_emprunteur.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ref.agences (code_agence, libelle, code_ville) FROM 'ref.agences.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ref.villes (code_ville, libelle) FROM 'ref.villes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ref.pays (code_pays, libelle) FROM 'ref.pays.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy ref.devises (code_devise, libelle) FROM 'ref.devises.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
ANALYZE;
