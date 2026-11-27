-- ----- LISTA DE TARIFAS -----
-- psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
-- pid_client: cliente o 0 (todos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_rates(
    IN psearch VARCHAR(255),
    IN pid_status INT(11),
    IN pid_client INT(11)
)
BEGIN
    SELECT *
    FROM v_rates
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR name LIKE CONCAT('%', psearch, '%') OR client_name LIKE CONCAT('%', psearch, '%') OR delivery_destination_name LIKE CONCAT('%', psearch, '%'))
      AND (pid_client = 0 OR id_client = pid_client)
    ORDER BY client_name ASC, name ASC, id ASC;
END$$
DELIMITER ;
