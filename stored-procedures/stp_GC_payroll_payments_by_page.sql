-- ----- PAGOS DE NÓMINA PAGINADOS (también sirve a los reportes de pagos) -----
-- ptype: 'driver', 'owner' o '' (todos). pid_person: 0 = todos. Las fechas filtran por fecha de pago, inclusive.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_payroll_payments_by_page(
    IN pindex INT(11),
    IN psize INT(11),
    IN ptype VARCHAR(10),
    IN pid_person INT(11),
    IN pfrom DATE,
    IN pto DATE
)
BEGIN
    DECLARE poffset INT(11);
    SET poffset = pindex * psize;
    SELECT *
    FROM v_payroll_payments
    WHERE (ptype = '' OR type = ptype)
      AND (pid_person = 0 OR (type = 'driver' AND id_operator = pid_person) OR (type = 'owner' AND id_owner = pid_person))
      AND (pfrom IS NULL OR DATE(paid_at) >= pfrom)
      AND (pto IS NULL OR DATE(paid_at) <= pto)
    ORDER BY paid_at DESC, id DESC
    LIMIT psize OFFSET poffset;
END$$
DELIMITER ;
