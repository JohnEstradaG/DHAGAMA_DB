-- ----- LISTA DE UNIDADES -----
-- psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
-- pid_owner: propietario o 0 (todos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_units(
    IN psearch VARCHAR(255),
    IN pid_status INT(11),
    IN pid_owner INT(11)
)
BEGIN
    SELECT *
    FROM v_units
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR plates LIKE CONCAT('%', psearch, '%') OR brand LIKE CONCAT('%', psearch, '%') OR owner_name LIKE CONCAT('%', psearch, '%'))
      AND (pid_owner = 0 OR id_owner = pid_owner)
    ORDER BY plates ASC, id ASC;
END$$
DELIMITER ;
