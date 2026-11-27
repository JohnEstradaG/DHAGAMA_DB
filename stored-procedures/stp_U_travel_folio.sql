-- ----- FOLIAR VIAJE: asigna el folio y lo pasa de Capturado (1) a Foliado (2) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_travel_folio(
    IN pid INT(11),
    IN pfolio VARCHAR(50)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF pfolio IS NULL OR TRIM(pfolio) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El folio es obligatorio';
    END IF;
    START TRANSACTION;
    SELECT id_travel_status INTO vstatus FROM tbl_travels WHERE id = pid FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viaje no encontrado';
    END IF;
    IF vstatus <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede foliar un viaje capturado';
    END IF;
    UPDATE tbl_travels SET invoice_folio = TRIM(pfolio), id_travel_status = 2 WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
