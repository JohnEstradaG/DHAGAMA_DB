-- ----- LISTA DE FACTURAS PAGINADA (también sirve al reporte de facturas) -----
-- Los filtros con 0, '' o NULL no se aplican. pid_status es el estado calculado (1 a 5).
-- Las fechas filtran por fecha de factura, inclusive. psearch: número de factura, cliente o semana.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_bills_by_page(
    IN pindex INT(11),
    IN psize INT(11),
    IN psearch VARCHAR(255),
    IN pid_client INT(11),
    IN pid_status INT(11),
    IN pweek VARCHAR(30),
    IN pfrom DATE,
    IN pto DATE
)
BEGIN
    DECLARE poffset INT(11);
    SET poffset = pindex * psize;
    SELECT *
    FROM v_bills
    WHERE (psearch = '' OR invoice_number LIKE CONCAT('%', psearch, '%') OR client_name LIKE CONCAT('%', psearch, '%')
           OR week LIKE CONCAT('%', psearch, '%'))
      AND (pid_client = 0 OR id_client = pid_client)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (pweek = '' OR week = pweek)
      AND (pfrom IS NULL OR invoice_date >= pfrom)
      AND (pto IS NULL OR invoice_date <= pto)
    ORDER BY invoice_date DESC, id DESC
    LIMIT psize OFFSET poffset;
END$$
DELIMITER ;
