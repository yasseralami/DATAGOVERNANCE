-- Banque Tamesna (banque fictive) : tables des quatre systèmes sources.
-- Toutes les données sont fictives. Fichier généré automatiquement (graine fixe) : ne pas modifier.
-- Les tables sont des extractions des systèmes : clé primaire sur chaque identifiant, sans clé étrangère.

DROP SCHEMA IF EXISTS core, crm, credit, ref CASCADE;
CREATE SCHEMA core;
COMMENT ON SCHEMA core IS 'Cœur bancaire';
CREATE SCHEMA crm;
COMMENT ON SCHEMA crm IS 'CRM';
CREATE SCHEMA credit;
COMMENT ON SCHEMA credit IS 'Crédit';
CREATE SCHEMA ref;
COMMENT ON SCHEMA ref IS 'Référentiels';

CREATE TABLE core.clients (
    id_client text PRIMARY KEY,
    nom text,
    prenom text,
    date_naissance date,
    cin text,
    adresse text,
    telephone text,
    code_agence text,
    ville text,
    code_pays_residence text,
    date_maj date
);
COMMENT ON TABLE core.clients IS 'Personnes physiques clientes de la banque';
COMMENT ON COLUMN core.clients.id_client IS 'Identifiant du client dans le cœur bancaire';
COMMENT ON COLUMN core.clients.nom IS 'Nom de famille';
COMMENT ON COLUMN core.clients.prenom IS 'Prénom';
COMMENT ON COLUMN core.clients.date_naissance IS 'Date de naissance';
COMMENT ON COLUMN core.clients.cin IS 'Numéro de la carte d''identité nationale';
COMMENT ON COLUMN core.clients.adresse IS 'Adresse postale déclarée à l''agence';
COMMENT ON COLUMN core.clients.telephone IS 'Téléphone mobile';
COMMENT ON COLUMN core.clients.code_agence IS 'Agence de rattachement';

CREATE TABLE core.comptes (
    id_compte text PRIMARY KEY,
    id_client text,
    type_compte text,
    code_devise text,
    date_ouverture date,
    solde numeric(14,2),
    rib text,
    date_cloture date
);
COMMENT ON TABLE core.comptes IS 'Comptes ouverts par les clients';
COMMENT ON COLUMN core.comptes.id_compte IS 'Identifiant du compte';
COMMENT ON COLUMN core.comptes.id_client IS 'Titulaire du compte';
COMMENT ON COLUMN core.comptes.type_compte IS 'Nature du compte';
COMMENT ON COLUMN core.comptes.code_devise IS 'Devise de tenue du compte';
COMMENT ON COLUMN core.comptes.date_ouverture IS 'Date d''ouverture';
COMMENT ON COLUMN core.comptes.solde IS 'Solde comptable en fin de journée';

CREATE TABLE core.operations (
    id_operation text PRIMARY KEY,
    id_compte text,
    date_operation date,
    montant numeric(14,2),
    libelle text
);
COMMENT ON TABLE core.operations IS 'Mouvements sur les comptes';
COMMENT ON COLUMN core.operations.id_operation IS 'Identifiant de l''opération';
COMMENT ON COLUMN core.operations.id_compte IS 'Compte mouvementé';
COMMENT ON COLUMN core.operations.date_operation IS 'Date de valeur';
COMMENT ON COLUMN core.operations.montant IS 'Montant signé en devise du compte (négatif : débit)';
COMMENT ON COLUMN core.operations.libelle IS 'Libellé de l''opération';

CREATE TABLE crm.contacts (
    id_contact text PRIMARY KEY,
    id_client_core text,
    nom_complet text,
    email text,
    telephone text,
    adresse text,
    consentement_marketing text,
    ville text,
    date_maj date
);
COMMENT ON TABLE crm.contacts IS 'Fiches de contact des clients et prospects';
COMMENT ON COLUMN crm.contacts.id_contact IS 'Identifiant du contact dans le CRM';
COMMENT ON COLUMN crm.contacts.id_client_core IS 'Identifiant cœur bancaire, s''il est connu (souvent vide)';
COMMENT ON COLUMN crm.contacts.nom_complet IS 'Prénom et nom saisis par le conseiller';
COMMENT ON COLUMN crm.contacts.email IS 'Adresse électronique';
COMMENT ON COLUMN crm.contacts.telephone IS 'Téléphone saisi par le conseiller';
COMMENT ON COLUMN crm.contacts.adresse IS 'Adresse saisie par le conseiller';
COMMENT ON COLUMN crm.contacts.consentement_marketing IS 'Accord du contact pour la prospection commerciale';

CREATE TABLE crm.interactions (
    id_interaction text PRIMARY KEY,
    id_contact text,
    date_interaction date,
    canal text
);
COMMENT ON TABLE crm.interactions IS 'Contacts entre la banque et le client';
COMMENT ON COLUMN crm.interactions.id_interaction IS 'Identifiant de l''interaction';
COMMENT ON COLUMN crm.interactions.id_contact IS 'Contact concerné';
COMMENT ON COLUMN crm.interactions.date_interaction IS 'Date';
COMMENT ON COLUMN crm.interactions.canal IS 'Canal : agence, téléphone, application';

CREATE TABLE credit.demandes (
    id_demande text PRIMARY KEY,
    id_client text,
    nom_emprunteur text,
    adresse_emprunteur text,
    date_demande date,
    montant_demande numeric(14,2),
    revenu_mensuel_declare numeric(12,2),
    score_interne text
);
COMMENT ON TABLE credit.demandes IS 'Demandes de crédit des particuliers';
COMMENT ON COLUMN credit.demandes.id_demande IS 'Identifiant de la demande';
COMMENT ON COLUMN credit.demandes.id_client IS 'Client emprunteur';
COMMENT ON COLUMN credit.demandes.nom_emprunteur IS 'Nom de l''emprunteur, ressaisi au dossier';
COMMENT ON COLUMN credit.demandes.adresse_emprunteur IS 'Adresse figurant au dossier';
COMMENT ON COLUMN credit.demandes.date_demande IS 'Date de dépôt';
COMMENT ON COLUMN credit.demandes.montant_demande IS 'Montant demandé, en MAD';
COMMENT ON COLUMN credit.demandes.revenu_mensuel_declare IS 'Revenu net mensuel déclaré par l''emprunteur, en MAD';
COMMENT ON COLUMN credit.demandes.score_interne IS 'Note de risque calculée par l''analyste (A à E)';

CREATE TABLE credit.garanties (
    id_garantie text PRIMARY KEY,
    id_demande text,
    type_garantie text,
    valeur_estimee numeric(14,2)
);
COMMENT ON TABLE credit.garanties IS 'Garanties attachées aux demandes';
COMMENT ON COLUMN credit.garanties.id_garantie IS 'Identifiant de la garantie';
COMMENT ON COLUMN credit.garanties.id_demande IS 'Demande garantie';
COMMENT ON COLUMN credit.garanties.type_garantie IS 'Nature : hypothèque, caution, nantissement';
COMMENT ON COLUMN credit.garanties.valeur_estimee IS 'Valeur estimée du bien, en MAD';

CREATE TABLE credit.assurance_emprunteur (
    id_contrat text PRIMARY KEY,
    id_demande text,
    questionnaire_sante text
);
COMMENT ON TABLE credit.assurance_emprunteur IS 'Adhésions à l''assurance décès-invalidité du crédit';
COMMENT ON COLUMN credit.assurance_emprunteur.id_contrat IS 'Identifiant de l''adhésion';
COMMENT ON COLUMN credit.assurance_emprunteur.id_demande IS 'Demande couverte';
COMMENT ON COLUMN credit.assurance_emprunteur.questionnaire_sante IS 'Réponses au questionnaire médical';

CREATE TABLE ref.agences (
    code_agence text PRIMARY KEY,
    libelle text,
    code_ville text
);
COMMENT ON TABLE ref.agences IS 'Agences du réseau';
COMMENT ON COLUMN ref.agences.code_agence IS 'Code de l''agence';
COMMENT ON COLUMN ref.agences.libelle IS 'Nom de l''agence';
COMMENT ON COLUMN ref.agences.code_ville IS 'Ville de l''agence';

CREATE TABLE ref.villes (
    code_ville text PRIMARY KEY,
    libelle text
);
COMMENT ON TABLE ref.villes IS 'Villes du Maroc utilisées par la banque';
COMMENT ON COLUMN ref.villes.code_ville IS 'Code interne de la ville';
COMMENT ON COLUMN ref.villes.libelle IS 'Nom de la ville';

CREATE TABLE ref.pays (
    code_pays text PRIMARY KEY,
    libelle text
);
COMMENT ON TABLE ref.pays IS 'Pays (nationalité, résidence)';
COMMENT ON COLUMN ref.pays.code_pays IS 'Code du pays (ISO 3166-1 alpha-2)';
COMMENT ON COLUMN ref.pays.libelle IS 'Nom du pays';

CREATE TABLE ref.devises (
    code_devise text PRIMARY KEY,
    libelle text
);
COMMENT ON TABLE ref.devises IS 'Devises';
COMMENT ON COLUMN ref.devises.code_devise IS 'Code de la devise (ISO 4217)';
COMMENT ON COLUMN ref.devises.libelle IS 'Nom de la devise';
