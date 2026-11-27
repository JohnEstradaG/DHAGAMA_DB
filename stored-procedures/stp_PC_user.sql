-- ----- OBTENER DATOS DE UN USUARIO ACTIVO (sesión actual) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_user(
    IN pid INT(11)
)
BEGIN
    SELECT *
    FROM v_users
    WHERE id = pid
      AND id_status = 1;
END$$
DELIMITER ;
