-- ----- LISTA DE PARÁMETROS DE CÁLCULO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_settings()
BEGIN
    SELECT code, value, description, updated_at
    FROM tbl_settings
    ORDER BY code ASC;
END$$
DELIMITER ;
