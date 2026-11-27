-- ----- DETALLE DE PROPIETARIO (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_owner(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM tbl_owners
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
