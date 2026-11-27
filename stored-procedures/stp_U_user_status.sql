-- ----- ACTIVAR / DESACTIVAR USUARIO (1 activo, 2 inactivo) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_status(
    IN pid INT(11),
    IN pid_status INT(11)
)
BEGIN
    UPDATE tbl_users
    SET id_status = pid_status
    WHERE id = pid
      AND id_status IN (1, 2)
      AND pid_status IN (1, 2);
END$$
DELIMITER ;
