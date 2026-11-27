-- ----- CERRAR UNA SESIÓN -----
-- Devuelve el usuario dueño de la sesión (si seguía vigente) para registrar el cierre en la bitácora.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_D_session(
    IN ptoken_hash CHAR(64)
)
BEGIN
    SELECT s.id_user, u.email
    FROM tbl_sessions s
    INNER JOIN tbl_users u ON u.id = s.id_user
    WHERE s.token_hash = ptoken_hash
      AND s.revoked_at IS NULL;

    UPDATE tbl_sessions
    SET revoked_at = NOW()
    WHERE token_hash = ptoken_hash
      AND revoked_at IS NULL;
END$$
DELIMITER ;
