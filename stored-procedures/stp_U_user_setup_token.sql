-- ----- GUARDAR TOKEN DEL ENLACE DE ACCESO (invitación o restablecimiento) -----
-- Un enlace nuevo reemplaza al anterior, que deja de funcionar.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_setup_token(
    IN pid INT(11),
    IN ptoken_hash CHAR(64),
    IN pttl_minutes INT(11)
)
BEGIN
    UPDATE tbl_users
    SET setup_token_hash = ptoken_hash,
        setup_token_expires = DATE_ADD(NOW(), INTERVAL pttl_minutes MINUTE)
    WHERE id = pid
      AND id_status = 1;
END$$
DELIMITER ;
