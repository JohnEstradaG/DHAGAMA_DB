-- ----- CANCELAR FACTURA -----
-- Sus viajes regresan a Foliado (2) y quedan libres para otra factura.
-- Una factura con abonos no se cancela: ya se recibió dinero a cuenta de ella.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_bill_cancel(
    IN pid INT(11),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_bill_status INTO vstatus FROM tbl_bills WHERE id = pid FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura no encontrada';
    END IF;
    IF vstatus = 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura ya está cancelada';
    END IF;
    IF (SELECT COUNT(*) FROM tbl_bill_payments WHERE id_bill = pid) > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura tiene abonos y no se puede cancelar';
    END IF;
    UPDATE tbl_travels SET id_bill = NULL, id_travel_status = 2 WHERE id_bill = pid;
    UPDATE tbl_bills SET id_bill_status = 5, cancelled_at = NOW(), cancelled_by = pid_user WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
