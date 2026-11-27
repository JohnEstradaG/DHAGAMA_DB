-- ----- TOTAL DE PAGOS DE NÓMINA PARA LA PAGINACIÓN Y EL REPORTE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_payroll_payments_count(
    IN ptype VARCHAR(10),
    IN pid_person INT(11),
    IN pfrom DATE,
    IN pto DATE
)
BEGIN
    SELECT COUNT(*) AS total, COALESCE(SUM(amount), 0) AS sum_amount
    FROM v_payroll_payments
    WHERE (ptype = '' OR type = ptype)
      AND (pid_person = 0 OR (type = 'driver' AND id_operator = pid_person) OR (type = 'owner' AND id_owner = pid_person))
      AND (pfrom IS NULL OR DATE(paid_at) >= pfrom)
      AND (pto IS NULL OR DATE(paid_at) <= pto);
END$$
DELIMITER ;
