-- ----- VIAJES CUBIERTOS POR UN PAGO DE NÓMINA -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_payroll_payment_travels(
    IN pid_payment INT(11)
)
BEGIN
    SELECT t.*, pt.amount AS paid_amount
    FROM tbl_payroll_payment_travels pt
    INNER JOIN v_travels t ON t.id = pt.id_travel
    WHERE pt.id_payment = pid_payment
    ORDER BY t.delivery_date ASC, t.id ASC;
END$$
DELIMITER ;
