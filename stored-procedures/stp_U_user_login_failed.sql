-- ----- LOGIN FALLIDO: suma un intento y bloquea al llegar al máximo -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user_login_failed(
    IN pid INT(11),
    IN pmax_attempts INT(11),
    IN plock_minutes INT(11)
)
BEGIN
    -- MariaDB evalúa las asignaciones de izquierda a derecha:
    -- en locked_until, failed_attempts ya incluye el intento actual.
    UPDATE tbl_users
    SET failed_attempts = failed_attempts + 1,
        locked_until = IF(failed_attempts >= pmax_attempts,
                          DATE_ADD(NOW(), INTERVAL plock_minutes MINUTE),
                          locked_until)
    WHERE id = pid;
END$$
DELIMITER ;
