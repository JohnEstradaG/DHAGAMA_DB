-- ----- DETALLE DE USUARIO (activo o inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_user_detail(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM v_users
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
