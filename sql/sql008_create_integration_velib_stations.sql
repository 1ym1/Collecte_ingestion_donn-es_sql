-- À exécuter depuis la connexion oracle-free-integration (F5).
-- Une ligne = l'état le plus récent d'une station. Clé métier : station_id.

CREATE TABLE velib_stations (
    station_id           NUMBER                      NOT NULL,
    num_bikes_available  NUMBER(5)                   NOT NULL,
    num_docks_available  NUMBER(5)                   NOT NULL,
    is_installed         NUMBER(1)                   NOT NULL,
    is_renting           NUMBER(1)                   NOT NULL,
    is_returning         NUMBER(1)                   NOT NULL,
    last_reported        NUMBER                      NOT NULL,
    last_reported_at     TIMESTAMP WITH TIME ZONE    NOT NULL,
    updated_at           TIMESTAMP WITH TIME ZONE    DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT uq_velib_stations UNIQUE (station_id)
);

COMMENT ON COLUMN velib_stations.station_id          IS 'Clé métier : identifiant de la station (station_id de l''API)';
COMMENT ON COLUMN velib_stations.num_bikes_available IS 'Nombre de vélos disponibles (mécaniques + électriques)';
COMMENT ON COLUMN velib_stations.num_docks_available IS 'Nombre de bornes libres';
COMMENT ON COLUMN velib_stations.is_installed        IS '1 si la station est installée, 0 sinon';
COMMENT ON COLUMN velib_stations.is_renting          IS '1 si la station permet de louer, 0 sinon';
COMMENT ON COLUMN velib_stations.is_returning        IS '1 si la station permet de rendre, 0 sinon';
COMMENT ON COLUMN velib_stations.last_reported       IS 'Dernier relevé de la station, timestamp Unix en secondes (valeur de l''API)';
COMMENT ON COLUMN velib_stations.last_reported_at    IS 'Même instant que last_reported, en date et heure UTC';
COMMENT ON COLUMN velib_stations.updated_at          IS 'Dernière modification de la ligne par la transformation';


SELECT count(*) FROM velib_stations;
SELECT station_id, count(*) FROM velib_stations GROUP BY station_id HAVING count(*) > 1;
SELECT * FROM velib_stations FETCH FIRST 5 ROWS ONLY;


SELECT count(*) AS total_stations,
       count(CASE WHEN is_installed = 1 AND is_renting = 1 AND is_returning = 1
                  THEN 1 END) AS operationnelles,
       count(CASE WHEN is_installed = 1 AND is_renting = 1 AND is_returning = 1
                   AND num_bikes_available + num_docks_available = 0
                  THEN 1 END) AS operationnelles_sans_capacite
FROM velib_stations;

SELECT tranche, count(*) AS stations
FROM (
    SELECT CASE
             WHEN num_bikes_available = 0 THEN '1_vide'
             WHEN num_docks_available = 0 THEN '6_plein'
             WHEN num_bikes_available <= 0.25 * (num_bikes_available + num_docks_available) THEN '2_faible'
             WHEN num_bikes_available <= 0.50 * (num_bikes_available + num_docks_available) THEN '3_moyen_bas'
             WHEN num_bikes_available <= 0.75 * (num_bikes_available + num_docks_available) THEN '4_moyen_haut'
             ELSE '5_eleve'
           END AS tranche
    FROM velib_stations
    WHERE is_installed = 1 AND is_renting = 1 AND is_returning = 1
      AND num_bikes_available + num_docks_available > 0
)
GROUP BY tranche
ORDER BY tranche;