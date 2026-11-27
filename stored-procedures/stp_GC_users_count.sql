-- ----- TOTAL DE USUARIOS PARA LA PAGINACIÓN -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_users_count(
    IN psearch VARCHAR(255),
    IN pid_status INT(11)
)
BEGIN
    SELECT COUNT(*) AS total
    FROM v_users
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR name LIKE CONCAT('%', psearch, '%') OR email LIKE CONCAT('%', psearch, '%'));
END$$
DELIMITER ;
