-- ----- REGISTRAR ABONO A UNA FACTURA -----
-- El abono debe ser mayor a 0 y no puede exceder el saldo pendiente. No se abona a una factura cancelada.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_bill_payment(
    IN pid_bill INT(11),
    IN pamount DECIMAL(12,2),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE vbalance DECIMAL(12,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF pamount IS NULL OR pamount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El abono debe ser mayor a 0';
    END IF;
    START TRANSACTION;
    SELECT id_bill_status INTO vstatus FROM tbl_bills WHERE id = pid_bill FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura no encontrada';
    END IF;
    IF vstatus = 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede abonar a una factura cancelada';
    END IF;
    SELECT balance INTO vbalance FROM v_bills WHERE id = pid_bill;
    IF pamount > vbalance THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El abono no puede ser mayor al saldo pendiente';
    END IF;
    INSERT INTO tbl_bill_payments (id_bill, amount, id_user) VALUES (pid_bill, pamount, pid_user);
    SELECT LAST_INSERT_ID() AS id;
    COMMIT;
END$$
DELIMITER ;
