-- ----- CAPTURAR VIAJE -----
-- Cliente, destino de entrega y monto salen de la tarifa. El propietario sale de la unidad.
-- IVA y retención se calculan con los parámetros vigentes y se guardan en el viaje.
-- ptrip_type: 'local' o 'foreign'. pperiod_month: 1 a 12.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_travel(
    IN ptrip_type VARCHAR(10),
    IN pid_rate INT(11),
    IN pid_unit INT(11),
    IN pid_load_destination INT(11),
    IN pid_operator INT(11),
    IN pupload_date DATE,
    IN pdelivery_date DATE,
    IN pperiod_month TINYINT(2),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vid_client INT(11) DEFAULT NULL;
    DECLARE vid_destination INT(11) DEFAULT NULL;
    DECLARE vid_owner INT(11) DEFAULT NULL;
    DECLARE vamount DECIMAL(12,2);
    DECLARE vdriver_payment DECIMAL(12,2);
    DECLARE vcommission DECIMAL(5,2);
    DECLARE viva_rate DECIMAL(12,4);
    DECLARE vretention_rate DECIMAL(12,4);

    IF ptrip_type NOT IN ('local', 'foreign') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de viaje debe ser local o foráneo';
    END IF;
    IF pperiod_month < 1 OR pperiod_month > 12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El periodo debe ser un mes de 1 a 12';
    END IF;
    IF pdelivery_date < pupload_date THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La fecha de entrega no puede ser anterior a la fecha de carga';
    END IF;

    SELECT id_client, id_delivery_destination, amount, driver_payment
    INTO vid_client, vid_destination, vamount, vdriver_payment
    FROM tbl_rates WHERE id = pid_rate AND id_status = 1;
    IF vid_client IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La tarifa no existe o está inactiva';
    END IF;

    SELECT u.id_owner, o.commission INTO vid_owner, vcommission
    FROM tbl_units u INNER JOIN tbl_owners o ON o.id = u.id_owner
    WHERE u.id = pid_unit AND u.id_status = 1;
    IF vid_owner IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La unidad no existe o está inactiva';
    END IF;

    IF (SELECT COUNT(*) FROM tbl_operators WHERE id = pid_operator AND id_status = 1) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El operador no existe o está inactivo';
    END IF;
    IF (SELECT COUNT(*) FROM tbl_destinations WHERE id = pid_load_destination AND id_status = 1 AND type = 'load') = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El destino de carga no existe, está inactivo o no es de tipo carga';
    END IF;

    SELECT value INTO viva_rate FROM tbl_settings WHERE code = 'iva_rate';
    SELECT value INTO vretention_rate FROM tbl_settings WHERE code = 'retention_rate';

    INSERT INTO tbl_travels (
        trip_type, id_rate, id_client, id_unit, id_owner, id_delivery_destination, id_load_destination, id_operator,
        upload_date, delivery_date, period_month, trip_amount, trip_iva, trip_retention, driver_payment, owner_commission,
        id_travel_status, id_user
    ) VALUES (
        ptrip_type, pid_rate, vid_client, pid_unit, vid_owner, vid_destination, pid_load_destination, pid_operator,
        pupload_date, pdelivery_date, pperiod_month, vamount, ROUND(vamount * viva_rate, 2), ROUND(vamount * vretention_rate, 2),
        vdriver_payment, vcommission, 1, pid_user
    );
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
