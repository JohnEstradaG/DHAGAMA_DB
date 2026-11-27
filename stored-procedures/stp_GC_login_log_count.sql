-- ----- TOTAL DE REGISTROS DE LA BITÁCORA PARA LA PAGINACIÓN -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_login_log_count(
    IN psearch VARCHAR(255),
    IN pevent VARCHAR(20)
)
BEGIN
    SELECT COUNT(*) AS total
    FROM tbl_login_log l
    WHERE (pevent = '' OR l.event = pevent)
      AND (psearch = '' OR l.email LIKE CONCAT('%', psearch, '%') OR l.ip LIKE CONCAT('%', psearch, '%'));
END$$
DELIMITER ;
