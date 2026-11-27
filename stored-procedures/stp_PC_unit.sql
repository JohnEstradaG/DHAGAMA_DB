-- ----- DETALLE DE UNIDAD (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_unit(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM v_units
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
