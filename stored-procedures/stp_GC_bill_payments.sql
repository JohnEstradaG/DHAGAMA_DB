-- ----- ABONOS DE UNA FACTURA -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_bill_payments(
    IN pid_bill INT(11)
)
BEGIN
    SELECT id, id_bill, amount, paid_at
    FROM tbl_bill_payments
    WHERE id_bill = pid_bill
    ORDER BY paid_at ASC, id ASC;
END$$
DELIMITER ;
