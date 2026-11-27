-- ----- EDITAR FACTURA -----
-- No cambia el cliente ni el número. El tipo solo cambia mientras la factura no tenga viajes asignados.
-- Recalcula la fecha de pago con los días de crédito actuales del cliente.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_bill(
    IN pid INT(11),
    IN pbilling_type VARCHAR(15),
    IN pinvoice_date DATE,
    IN pcounter_receipt_date DATE,
    IN pweek VARCHAR(30)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE vtype VARCHAR(15);
    DECLARE vid_client INT(11);
    DECLARE vcredit_days INT(11) DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF pbilling_type NOT IN ('billable', 'non_billable') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de factura debe ser Facturable o No se factura';
    END IF;
    START TRANSACTION;
    SELECT id_bill_status, billing_type, id_client INTO vstatus, vtype, vid_client FROM tbl_bills WHERE id = pid FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura no encontrada';
    END IF;
    IF vstatus = 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una factura cancelada no se puede editar';
    END IF;
    IF vtype <> pbilling_type AND (SELECT COUNT(*) FROM tbl_travels WHERE id_bill = pid) > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede cambiar el tipo de una factura que ya tiene viajes asignados';
    END IF;
    SELECT credit_days INTO vcredit_days FROM tbl_clients WHERE id = vid_client;

    UPDATE tbl_bills
    SET billing_type = pbilling_type,
        invoice_date = pinvoice_date,
        counter_receipt_date = pcounter_receipt_date,
        payment_date = DATE_ADD(pinvoice_date, INTERVAL vcredit_days DAY),
        week = NULLIF(TRIM(COALESCE(pweek, '')), '')
    WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
