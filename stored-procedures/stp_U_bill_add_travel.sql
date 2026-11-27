-- ----- ASIGNAR UN VIAJE FOLIADO A UNA FACTURA -----
-- El viaje debe estar Foliado (2) y ser del mismo cliente. La factura debe estar en estado Creada.
-- El viaje pasa a Facturado (3) si la factura es Facturable, o a No se factura (4) en caso contrario.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_bill_add_travel(
    IN pid_bill INT(11),
    IN pid_travel INT(11)
)
BEGIN
    DECLARE vbill_status INT(11) DEFAULT NULL;
    DECLARE vbill_type VARCHAR(15);
    DECLARE vbill_client INT(11);
    DECLARE vtravel_status INT(11) DEFAULT NULL;
    DECLARE vtravel_client INT(11);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_bill_status, billing_type, id_client INTO vbill_status, vbill_type, vbill_client
    FROM tbl_bills WHERE id = pid_bill FOR UPDATE;
    IF vbill_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Factura no encontrada';
    END IF;
    IF vbill_status <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se agregan viajes a una factura en estado Creada';
    END IF;
    SELECT id_travel_status, id_client INTO vtravel_status, vtravel_client FROM tbl_travels WHERE id = pid_travel FOR UPDATE;
    IF vtravel_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viaje no encontrado';
    END IF;
    IF vtravel_status <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se pueden asignar viajes foliados que no estén en otra factura';
    END IF;
    IF vtravel_client <> vbill_client THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El viaje es de otro cliente';
    END IF;
    UPDATE tbl_travels
    SET id_bill = pid_bill,
        id_travel_status = IF(vbill_type = 'billable', 3, 4)
    WHERE id = pid_travel;
    COMMIT;
END$$
DELIMITER ;
