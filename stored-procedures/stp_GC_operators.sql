-- ----- LISTA DE OPERADORES -----
-- psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_operators(
    IN psearch VARCHAR(255),
    IN pid_status INT(11)
)
BEGIN
    SELECT *
    FROM tbl_operators
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR name LIKE CONCAT('%', psearch, '%') OR middle_name LIKE CONCAT('%', psearch, '%') OR last_name LIKE CONCAT('%', psearch, '%') OR license_number LIKE CONCAT('%', psearch, '%'))
    ORDER BY name ASC, last_name ASC, id ASC;
END$$
DELIMITER ;
