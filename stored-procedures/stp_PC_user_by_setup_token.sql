-- ----- VALIDAR ENLACE DEL CORREO (invitación o restablecimiento) -----
-- pending_setup = 1 cuando el usuario aún no tiene contraseña (invitación).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_user_by_setup_token(
    IN ptoken_hash CHAR(64)
)
BEGIN
    SELECT
        id,
        email,
        name,
        (password IS NULL) AS pending_setup
    FROM tbl_users
    WHERE setup_token_hash = ptoken_hash
      AND setup_token_expires > NOW()
      AND id_status = 1;
END$$
DELIMITER ;
