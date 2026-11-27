-- ----- OBTENER HASH DE CONTRASEÑA DE UN USUARIO ACTIVO (para validar la contraseña actual) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_user_password(
    IN pid INT(11)
)
BEGIN
    SELECT password AS user_hash
    FROM tbl_users
    WHERE id = pid
      AND id_status = 1;
END$$
DELIMITER ;
