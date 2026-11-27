-- ----- TOTAL DE FACTURAS Y SUMAS PARA LA PAGINACIÓN Y EL REPORTE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_bills_count(
    IN psearch VARCHAR(255),
    IN pid_client INT(11),
    IN pid_status INT(11),
    IN pweek VARCHAR(30),
    IN pfrom DATE,
    IN pto DATE
)
BEGIN
    SELECT
        COUNT(*) AS total,
        COALESCE(SUM(total), 0) AS sum_total,
        COALESCE(SUM(paid), 0) AS sum_paid,
        COALESCE(SUM(balance), 0) AS sum_balance
    FROM v_bills
    WHERE (psearch = '' OR invoice_number LIKE CONCAT('%', psearch, '%') OR client_name LIKE CONCAT('%', psearch, '%')
           OR week LIKE CONCAT('%', psearch, '%'))
      AND (pid_client = 0 OR id_client = pid_client)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (pweek = '' OR week = pweek)
      AND (pfrom IS NULL OR invoice_date >= pfrom)
      AND (pto IS NULL OR invoice_date <= pto);
END$$
DELIMITER ;
