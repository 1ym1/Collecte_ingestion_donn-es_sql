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


SELECT run_id, count(*) AS lignes, min(ingested_at) AS debut
FROM coingecko_markets_raw
GROUP BY run_id
ORDER BY debut;

SELECT constraint_name, constraint_type
FROM user_constraints
WHERE table_name = 'COINGECKO_MARKETS_RAW';

SELECT run_id,
       payload_hash,
       json_value(payload, '$.last_updated')  AS last_updated,
       json_value(payload, '$.current_price') AS prix
FROM coingecko_markets_raw
WHERE external_id = 'bitcoin'
ORDER BY ingested_at;

SELECT run_id, count(*) AS lignes, min(ingested_at) AS debut
FROM coingecko_markets_raw
GROUP BY run_id
ORDER BY debut;

SELECT external_id,
       json_value(payload, '$.current_price') AS valeur,
       ingested_at
FROM coingecko_markets_raw
WHERE run_id = '20261214T185236-f52846e3'
FETCH FIRST 10 ROWS ONLY;

SELECT count(*) FROM coingecko_markets_raw;