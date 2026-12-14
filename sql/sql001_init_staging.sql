CREATE TABLE coingecko_markets_raw (
    id            NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source        VARCHAR2(100)  NOT NULL,
    endpoint      VARCHAR2(500)  NOT NULL,
    external_id   VARCHAR2(200)  NOT NULL,
    ingested_at   TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
    run_id        VARCHAR2(100)  NOT NULL,
    payload       JSON           NOT NULL,
    payload_hash  VARCHAR2(64)   NOT NULL,
    CONSTRAINT uq_coingecko_markets_raw UNIQUE (source, external_id, payload_hash)
);

COMMENT ON COLUMN coingecko_markets_raw.id           IS 'Identifiant technique de la ligne';
COMMENT ON COLUMN coingecko_markets_raw.source       IS 'Nom de l''API source (en dur dans le script)';
COMMENT ON COLUMN coingecko_markets_raw.endpoint     IS 'URL appelée, sans clé ni secret';
COMMENT ON COLUMN coingecko_markets_raw.external_id  IS 'Identifiant de la crypto dans l''API (champ id, ex: bitcoin)';
COMMENT ON COLUMN coingecko_markets_raw.ingested_at  IS 'Date d''arrivée de la ligne dans la base (rempli par Oracle)';
COMMENT ON COLUMN coingecko_markets_raw.run_id       IS 'Identifiant de l''exécution du script d''ingestion';
COMMENT ON COLUMN coingecko_markets_raw.payload      IS 'Objet JSON tel que renvoyé par l''API, sans transformation';
COMMENT ON COLUMN coingecko_markets_raw.payload_hash IS 'SHA-256 du payload, pour détecter les doublons';

SELECT table_name FROM user_tables;
