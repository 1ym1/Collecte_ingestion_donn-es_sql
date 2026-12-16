-- À exécuter depuis la connexion oracle-free-staging (F5) :
-- c'est le propriétaire de la table qui donne le droit de lecture.

GRANT SELECT ON velib_station_status_raw TO integration;
