-- ----- AGREGAR GASTO A UN VIAJE -----
-- IVA = tasa de IVA * monto. Retención solo en los tipos que la aplican (Extras).
-- El comentario es obligatorio en los tipos que lo requieren; en los demás, vacío se guarda como 'N/A'.
-- No se agregan gastos cuando el viaje ya se pagó al propietario, porque ese pago ya no los incluiría.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_travel_expense(
    IN pid_travel INT(11),
    IN pid_expense_type INT(11),
    IN pamount DECIMAL(12,2),
    IN pcomment VARCHAR(255),
    IN pid_user INT(11)
)
BEGIN
    DECLARE vowner_payment INT(11) DEFAULT NULL;
    DECLARE vfound INT(11) DEFAULT NULL;
    DECLARE vapplies_retention TINYINT(1) DEFAULT NULL;
    DECLARE vrequires_comment TINYINT(1) DEFAULT NULL;
    DECLARE viva_rate DECIMAL(12,4);
    DECLARE vretention_rate DECIMAL(12,4);
    DECLARE vcomment VARCHAR(255);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF pamount IS NULL OR pamount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto del gasto debe ser mayor a 0';
    END IF;
    START TRANSACTION;
    SELECT id, id_owner_payment INTO vfound, vowner_payment FROM tbl_travels WHERE id = pid_travel FOR UPDATE;
    IF vfound IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viaje no encontrado';
    END IF;
    IF vowner_payment IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El viaje ya se pagó al propietario y no admite más gastos';
    END IF;
    SELECT applies_retention, requires_comment INTO vapplies_retention, vrequires_comment
    FROM tbl_expense_types WHERE id = pid_expense_type;
    IF vapplies_retention IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tipo de gasto no válido';
    END IF;
    SET vcomment = NULLIF(TRIM(COALESCE(pcomment, '')), '');
    IF vrequires_comment = 1 AND vcomment IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El comentario es obligatorio para este tipo de gasto';
    END IF;
    IF vrequires_comment = 0 THEN
        SET vcomment = COALESCE(vcomment, 'N/A');
    END IF;

    SELECT value INTO viva_rate FROM tbl_settings WHERE code = 'iva_rate';
    SELECT value INTO vretention_rate FROM tbl_settings WHERE code = 'retention_rate';

    INSERT INTO tbl_travel_expenses (id_travel, id_expense_type, amount, iva_amount, retention_amount, comment, id_user)
    VALUES (pid_travel, pid_expense_type, pamount, ROUND(pamount * viva_rate, 2),
            IF(vapplies_retention = 1, ROUND(pamount * vretention_rate, 2), 0), vcomment, pid_user);
    SELECT LAST_INSERT_ID() AS id;
    COMMIT;
END$$
DELIMITER ;
