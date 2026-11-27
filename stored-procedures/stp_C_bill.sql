-- ----- CREAR FACTURA -----
-- La fecha de pago es la fecha de factura más los días de crédito del cliente.
-- pbilling_type: 'billable' (Facturable) o 'non_billable' (No se factura).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_bill(
    IN pinvoice_number VARCHAR(50),
    IN pbilling_type VARCHAR(15),
    IN pid_client INT(11),
    IN pinvoice_date DATE,
    IN pcounter_receipt_date DATE,
    IN pweek VARCHAR(30),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vcredit_days INT(11) DEFAULT NULL;

    IF pinvoice_number IS NULL OR TRIM(pinvoice_number) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El número de factura es obligatorio';
    END IF;
    IF pbilling_type NOT IN ('billable', 'non_billable') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de factura debe ser Facturable o No se factura';
    END IF;
    SELECT credit_days INTO vcredit_days FROM tbl_clients WHERE id = pid_client AND id_status = 1;
    IF vcredit_days IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no existe o está inactivo';
    END IF;

    INSERT INTO tbl_bills (invoice_number, billing_type, id_client, invoice_date, counter_receipt_date, payment_date, week, id_bill_status, id_user)
    VALUES (TRIM(pinvoice_number), pbilling_type, pid_client, pinvoice_date, pcounter_receipt_date,
            DATE_ADD(pinvoice_date, INTERVAL vcredit_days DAY), NULLIF(TRIM(COALESCE(pweek, '')), ''), 1, pid_user);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
