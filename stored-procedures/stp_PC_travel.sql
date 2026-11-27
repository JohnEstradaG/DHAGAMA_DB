-- ----- DETALLE DE VIAJE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_travel(
    IN pid INT(11)
)
BEGIN
    SELECT * FROM v_travels WHERE id = pid;
END$$
DELIMITER ;
