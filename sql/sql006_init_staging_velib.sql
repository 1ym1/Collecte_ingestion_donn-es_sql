CREATE TABLE velib_station_status_raw (
    id            NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source        VARCHAR2(100)  NOT NULL,
    endpoint      VARCHAR2(500)  NOT NULL,
    external_id   VARCHAR2(200)  NOT NULL,
    ingested_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id        VARCHAR2(100)  NOT NULL,
    payload       JSON           NOT NULL,
    payload_hash  VARCHAR2(64)   NOT NULL,
    CONSTRAINT uq_velib_station_status_raw UNIQUE (source, external_id, payload_hash)
);

COMMENT ON COLUMN velib_station_status_raw.id           IS 'Identifiant technique de la ligne';
COMMENT ON COLUMN velib_station_status_raw.source       IS 'Nom de l''API source (en dur dans le script)';
COMMENT ON COLUMN velib_station_status_raw.endpoint     IS 'URL appelée, sans clé ni secret';
COMMENT ON COLUMN velib_station_status_raw.external_id  IS 'Identifiant de la station dans l''API (champ station_id)';
COMMENT ON COLUMN velib_station_status_raw.ingested_at  IS 'Date d''arrivée de la ligne dans la base (rempli par Oracle)';
COMMENT ON COLUMN velib_station_status_raw.run_id       IS 'Identifiant de l''exécution du script d''ingestion';
COMMENT ON COLUMN velib_station_status_raw.payload      IS 'Objet station tel que renvoyé par l''API, sans transformation';
COMMENT ON COLUMN velib_station_status_raw.payload_hash IS 'SHA-256 du payload, pour détecter les doublons';

SELECT table_name FROM user_tables;
DESC velib_station_status_raw;

SELECT constraint_name, constraint_type
FROM user_constraints
WHERE table_name = 'VELIB_STATION_STATUS_RAW';

SELECT count(*) FROM velib_station_status_raw;
SELECT count(*) FROM velib_station_status_raw WHERE external_id IS NULL;

--table des rejets
CREATE TABLE velib_station_status_rejects (
    id            NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source        VARCHAR2(100)  NOT NULL,
    endpoint      VARCHAR2(500)  NOT NULL,
    external_id   VARCHAR2(200),
    rejected_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id        VARCHAR2(100)  NOT NULL,
    reason        VARCHAR2(500)  NOT NULL,
    raw_payload   CLOB           NOT NULL
);

COMMENT ON COLUMN velib_station_status_rejects.id          IS 'Identifiant technique de la ligne';
COMMENT ON COLUMN velib_station_status_rejects.source      IS 'Nom de l''API source';
COMMENT ON COLUMN velib_station_status_rejects.endpoint    IS 'URL appelée, sans clé ni secret';
COMMENT ON COLUMN velib_station_status_rejects.external_id IS 'station_id si présent (peut être vide : c''est une raison de rejet)';
COMMENT ON COLUMN velib_station_status_rejects.rejected_at IS 'Date du rejet (rempli par Oracle)';
COMMENT ON COLUMN velib_station_status_rejects.run_id      IS 'Identifiant de l''exécution du script';
COMMENT ON COLUMN velib_station_status_rejects.reason      IS 'Règle violée et détail';
COMMENT ON COLUMN velib_station_status_rejects.raw_payload IS 'Objet reçu, tel quel, en texte (peut être malformé donc pas en JSON)';

--vérification des cas de rejets
SELECT reason, count(*) FROM velib_station_status_rejects
WHERE run_id = 'demo-rejets' GROUP BY reason;

SELECT count(*) FROM velib_station_status_raw;