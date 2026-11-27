-- ----- DETALLE DE OPERADOR (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_operator(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM tbl_operators
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
