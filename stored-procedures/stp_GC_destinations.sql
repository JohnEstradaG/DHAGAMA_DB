-- ----- LISTA DE DESTINOS -----
-- psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
-- ptype: 'delivery', 'load' o '' (todos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_destinations(
    IN psearch VARCHAR(255),
    IN pid_status INT(11),
    IN ptype VARCHAR(10)
)
BEGIN
    SELECT *
    FROM tbl_destinations
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR short_name LIKE CONCAT('%', psearch, '%') OR address LIKE CONCAT('%', psearch, '%'))
      AND (ptype = '' OR type = ptype)
    ORDER BY short_name ASC, id ASC;
END$$
DELIMITER ;
