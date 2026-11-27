-- ----- REGISTRAR PAGO DE NÓMINA -----
-- Paga todos los viajes pendientes de UNA persona (operador o propietario). El monto debe ser
-- exactamente la suma pendiente de esa persona. Los viajes de las demás personas no se tocan.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_payroll_payment(
    IN ptype VARCHAR(10),
    IN pid_person INT(11),
    IN pamount DECIMAL(12,2),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vcount INT(11);
    DECLARE vexpected DECIMAL(12,2);
    DECLARE vid_payment INT(11);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF ptype NOT IN ('driver', 'owner') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de nómina debe ser driver u owner';
    END IF;
    IF pamount IS NULL OR pamount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto del pago debe ser mayor a 0';
    END IF;

    START TRANSACTION;
    -- Bloquea los viajes pendientes para que dos pagos simultáneos no los cuenten dos veces.
    IF ptype = 'driver' THEN
        SELECT COUNT(*) INTO vcount FROM (
            SELECT id FROM tbl_travels
            WHERE id_operator = pid_person AND id_travel_status BETWEEN 2 AND 4 AND id_driver_payment IS NULL
            FOR UPDATE
        ) locked;
        SELECT COALESCE(SUM(driver_pay), 0) INTO vexpected FROM v_travels
        WHERE id_operator = pid_person AND id_travel_status BETWEEN 2 AND 4 AND driver_paid = 0;
    ELSE
        SELECT COUNT(*) INTO vcount FROM (
            SELECT id FROM tbl_travels
            WHERE id_owner = pid_person AND id_travel_status BETWEEN 2 AND 4 AND id_owner_payment IS NULL
            FOR UPDATE
        ) locked;
        SELECT COALESCE(SUM(owner_pay), 0) INTO vexpected FROM v_travels
        WHERE id_owner = pid_person AND id_travel_status BETWEEN 2 AND 4 AND owner_paid = 0;
    END IF;

    IF vcount = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No hay viajes pendientes de pago para esta persona';
    END IF;
    IF ROUND(pamount, 2) <> ROUND(vexpected, 2) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto debe ser igual al total pendiente de pago';
    END IF;

    IF ptype = 'driver' THEN
        INSERT INTO tbl_payroll_payments (type, id_operator, amount, id_user) VALUES ('driver', pid_person, vexpected, pid_user);
        SET vid_payment = LAST_INSERT_ID();
        INSERT INTO tbl_payroll_payment_travels (id_payment, id_travel, amount)
        SELECT vid_payment, id, driver_pay FROM v_travels
        WHERE id_operator = pid_person AND id_travel_status BETWEEN 2 AND 4 AND driver_paid = 0;
        UPDATE tbl_travels SET id_driver_payment = vid_payment
        WHERE id_operator = pid_person AND id_travel_status BETWEEN 2 AND 4 AND id_driver_payment IS NULL;
    ELSE
        INSERT INTO tbl_payroll_payments (type, id_owner, amount, id_user) VALUES ('owner', pid_person, vexpected, pid_user);
        SET vid_payment = LAST_INSERT_ID();
        INSERT INTO tbl_payroll_payment_travels (id_payment, id_travel, amount)
        SELECT vid_payment, id, owner_pay FROM v_travels
        WHERE id_owner = pid_person AND id_travel_status BETWEEN 2 AND 4 AND owner_paid = 0;
        UPDATE tbl_travels SET id_owner_payment = vid_payment
        WHERE id_owner = pid_person AND id_travel_status BETWEEN 2 AND 4 AND id_owner_payment IS NULL;
    END IF;
    COMMIT;
    SELECT vid_payment AS id;
END$$
DELIMITER ;
