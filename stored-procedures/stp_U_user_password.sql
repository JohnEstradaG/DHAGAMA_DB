-- ----- CAMBIAR CONTRASEÑA DESDE EL PERFIL (hash ya calculado por la API) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_password(
    IN pid INT(11),
    IN phash VARCHAR(255)
)
BEGIN
    UPDATE tbl_users
    SET password = phash,
        setup_token_hash = NULL,
        setup_token_expires = NULL,
        failed_attempts = 0,
        locked_until = NULL
    WHERE id = pid;
END$$
DELIMITER ;
