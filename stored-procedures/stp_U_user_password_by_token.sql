-- ----- DEFINIR CONTRASEÑA CON EL ENLACE DEL CORREO -----
-- Usa el token una sola vez: al guardar la contraseña se borra.
-- Devuelve el id del usuario, o NULL si el enlace no es válido o ya venció.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_password_by_token(
    IN ptoken_hash CHAR(64),
    IN phash VARCHAR(255)
)
BEGIN
    DECLARE vid INT(11) DEFAULT NULL;

    SELECT id INTO vid
    FROM tbl_users
    WHERE setup_token_hash = ptoken_hash
      AND setup_token_expires > NOW()
      AND id_status = 1
    LIMIT 1;

    IF vid IS NOT NULL THEN
        -- La condición sobre el token evita que dos peticiones simultáneas lo usen dos veces.
        UPDATE tbl_users
        SET password = phash,
            setup_token_hash = NULL,
            setup_token_expires = NULL,
            failed_attempts = 0,
            locked_until = NULL
        WHERE id = vid
          AND setup_token_hash = ptoken_hash;

        IF ROW_COUNT() = 0 THEN
            SET vid = NULL;
        END IF;
    END IF;

    SELECT vid AS id;
END$$
DELIMITER ;
