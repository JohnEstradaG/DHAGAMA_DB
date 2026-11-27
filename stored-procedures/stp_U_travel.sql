-- ----- EDITAR VIAJE -----
-- Solo se edita un viaje capturado (sin foliar). Los gastos ya capturados se conservan.
-- Recalcula monto, IVA y retención con la tarifa y los parámetros vigentes.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_travel(
    IN pid INT(11),
    IN ptrip_type VARCHAR(10),
    IN pid_rate INT(11),
    IN pid_unit INT(11),
    IN pid_load_destination INT(11),
    IN pid_operator INT(11),
    IN pupload_date DATE,
    IN pdelivery_date DATE,
    IN pperiod_month TINYINT(2)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE vid_client INT(11) DEFAULT NULL;
    DECLARE vid_destination INT(11) DEFAULT NULL;
    DECLARE vid_owner INT(11) DEFAULT NULL;
    DECLARE vamount DECIMAL(12,2);
    DECLARE vdriver_payment DECIMAL(12,2);
    DECLARE vcommission DECIMAL(5,2);
    DECLARE viva_rate DECIMAL(12,4);
    DECLARE vretention_rate DECIMAL(12,4);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_travel_status INTO vstatus FROM tbl_travels WHERE id = pid FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viaje no encontrado';
    END IF;
    IF vstatus <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede editar un viaje capturado, que aún no se folia';
    END IF;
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

    UPDATE tbl_travels
    SET trip_type = ptrip_type,
        id_rate = pid_rate,
        id_client = vid_client,
        id_unit = pid_unit,
        id_owner = vid_owner,
        id_delivery_destination = vid_destination,
        id_load_destination = pid_load_destination,
        id_operator = pid_operator,
        upload_date = pupload_date,
        delivery_date = pdelivery_date,
        period_month = pperiod_month,
        trip_amount = vamount,
        trip_iva = ROUND(vamount * viva_rate, 2),
        trip_retention = ROUND(vamount * vretention_rate, 2),
        driver_payment = vdriver_payment,
        owner_commission = vcommission
    WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
