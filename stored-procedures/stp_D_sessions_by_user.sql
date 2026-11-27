-- ----- CERRAR TODAS LAS SESIONES DE UN USUARIO (excepto una, o 0 para ninguna) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_D_sessions_by_user(
    IN pid_user INT(11),
    IN pexcept_session_id BIGINT(20)
)
BEGIN
    UPDATE tbl_sessions
    SET revoked_at = NOW()
    WHERE id_user = pid_user
      AND id <> pexcept_session_id
      AND revoked_at IS NULL;
END$$
DELIMITER ;
