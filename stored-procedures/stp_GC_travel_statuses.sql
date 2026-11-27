-- ----- LISTA DE ESTADOS DE VIAJE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_travel_statuses()
BEGIN
    SELECT id, name FROM tbl_travel_status ORDER BY id ASC;
END$$
DELIMITER ;
