-- ----- LISTA DE CLIENTES -----
-- psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_clients(
    IN psearch VARCHAR(255),
    IN pid_status INT(11)
)
BEGIN
    SELECT *
    FROM tbl_clients
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR name LIKE CONCAT('%', psearch, '%') OR contact_name LIKE CONCAT('%', psearch, '%'))
    ORDER BY name ASC, id ASC;
END$$
DELIMITER ;
