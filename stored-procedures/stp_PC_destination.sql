-- ----- DETALLE DE DESTINO (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_destination(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM tbl_destinations
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
