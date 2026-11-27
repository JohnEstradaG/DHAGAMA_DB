-- ----- LOGIN: datos del usuario activo + hash + si la cuenta está bloqueada -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_get_user_for_login(
    IN pemail VARCHAR(255)
)
BEGIN
    SELECT
        vu.*,
        u.password AS user_hash,
        (u.locked_until IS NOT NULL AND u.locked_until > NOW()) AS is_locked
    FROM v_users vu
    INNER JOIN tbl_users u ON u.id = vu.id
    WHERE vu.id_status = 1
      AND vu.email = pemail;
END$$
DELIMITER ;
