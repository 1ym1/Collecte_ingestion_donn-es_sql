-- =====================================================================
-- sql010 : table du mart qui répond à la question
-- "Combien de stations Vélib' dans chaque tranche de taux de remplissage ?"
-- À exécuter depuis la connexion oracle-free-mart (propriétaire de la table).
-- Une ligne = une tranche de remplissage (6 lignes au total).
-- =====================================================================

CREATE TABLE velib_remplissage_tranches (
    -- Clé de la réponse : la tranche (1_vide, 2_faible, ..., 6_plein).
    -- Le préfixe numérique permet de les trier dans le bon ordre.
    tranche            VARCHAR2(20)               NOT NULL,

    -- Nombre de stations opérationnelles qui tombent dans cette tranche.
    nb_stations        NUMBER(6)                  NOT NULL,

    -- Part de la tranche dans l'ensemble, en %, avec une décimale (ex. 39.6).
    -- Redondant (= nb_stations / nb_stations_total), mais pratique à lire.
    part_pct           NUMBER(5,1)                NOT NULL,

    -- Nombre de stations sur lequel TOUTE la réponse est calculée.
    -- Même valeur sur les 6 lignes : c'est la colonne exigée par le sujet.
    nb_stations_total  NUMBER(6)                  NOT NULL,

    -- Dernière fois que la ligne a été modifiée par la transformation.
    updated_at         TIMESTAMP WITH TIME ZONE   DEFAULT SYSTIMESTAMP NOT NULL,

    -- La tranche ne peut exister qu'une fois : c'est notre clé "métier".
    CONSTRAINT uq_velib_remplissage_tranches UNIQUE (tranche)
);

-- Un commentaire par colonne, comme pour les autres tables.
COMMENT ON COLUMN velib_remplissage_tranches.tranche           IS 'Tranche de taux de remplissage : 1_vide, 2_faible, 3_moyen_bas, 4_moyen_haut, 5_eleve, 6_plein';
COMMENT ON COLUMN velib_remplissage_tranches.nb_stations       IS 'Nombre de stations opérationnelles dans la tranche';
COMMENT ON COLUMN velib_remplissage_tranches.part_pct          IS 'Part de la tranche en % du total (une décimale)';
COMMENT ON COLUMN velib_remplissage_tranches.nb_stations_total IS 'Nombre de stations sur lequel la réponse est calculée (identique sur toutes les lignes)';
COMMENT ON COLUMN velib_remplissage_tranches.updated_at        IS 'Dernière modification de la ligne par la transformation';

-- La table apparaît dans le schéma mart
SELECT table_name FROM user_tables;

-- Les colonnes, leurs types et les NOT NULL
DESC velib_remplissage_tranches;

-- Les contraintes : on attend UQ_VELIB_REMPLISSAGE_TRANCHES (type U) et des NOT NULL (type C)
SELECT constraint_name, constraint_type
FROM user_constraints
WHERE table_name = 'VELIB_REMPLISSAGE_TRANCHES';