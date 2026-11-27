-- ----- VALIDAR SESIÓN: devuelve el usuario si la sesión es vigente y el usuario sigue activo -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_PC_session(
    IN ptoken_hash CHAR(64)
)
BEGIN
    SELECT
        s.id AS id_session,
        vu.*
    FROM tbl_sessions s
    INNER JOIN v_users vu ON vu.id = s.id_user
    WHERE s.token_hash = ptoken_hash
      AND s.revoked_at IS NULL
      AND s.expires_at > NOW()
      AND vu.id_status = 1;
END$$
DELIMITER ;
