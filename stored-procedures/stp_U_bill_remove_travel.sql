-- ----- QUITAR UN VIAJE DE SU FACTURA (regresa a Foliado) -----
-- La factura debe estar en estado Creada y el total que quede no puede ser menor a lo ya abonado.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_bill_remove_travel(
    IN pid_travel INT(11)
)
BEGIN
    DECLARE vid_bill INT(11) DEFAULT NULL;
    DECLARE vbill_status INT(11) DEFAULT NULL;
    DECLARE vtravel_total DECIMAL(12,2);
    DECLARE vbill_total DECIMAL(12,2);
    DECLARE vpaid DECIMAL(12,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_bill INTO vid_bill FROM tbl_travels WHERE id = pid_travel FOR UPDATE;
    IF vid_bill IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El viaje no está asignado a una factura';
    END IF;
    SELECT id_bill_status INTO vbill_status FROM tbl_bills WHERE id = vid_bill FOR UPDATE;
    IF vbill_status <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se quitan viajes de una factura en estado Creada';
    END IF;
    SELECT total INTO vtravel_total FROM v_travels WHERE id = pid_travel;
    SELECT total, paid INTO vbill_total, vpaid FROM v_bills WHERE id = vid_bill;
    IF vbill_total - vtravel_total < vpaid THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede quitar el viaje: el total de la factura quedaría menor a lo ya abonado';
    END IF;
    UPDATE tbl_travels SET id_bill = NULL, id_travel_status = 2 WHERE id = pid_travel;
    COMMIT;
END$$
DELIMITER ;
