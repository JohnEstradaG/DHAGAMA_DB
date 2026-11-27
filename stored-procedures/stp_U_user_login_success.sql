-- ----- LOGIN CORRECTO: reinicia intentos fallidos y bloqueo -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_login_success(
    IN pid INT(11)
)
BEGIN
    UPDATE tbl_users
    SET failed_attempts = 0,
        locked_until = NULL,
        last_login_at = NOW()
    WHERE id = pid;
END$$
DELIMITER ;
