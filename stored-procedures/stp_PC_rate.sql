-- ----- DETALLE DE TARIFA (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_rate(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM v_rates
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
