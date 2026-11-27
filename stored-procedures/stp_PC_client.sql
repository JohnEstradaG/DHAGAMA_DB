-- ----- DETALLE DE CLIENTE (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_client(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM tbl_clients
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
