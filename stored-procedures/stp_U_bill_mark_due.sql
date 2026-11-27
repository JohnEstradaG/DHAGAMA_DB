-- ----- MARCAR FACTURA COMO "POR VENCER" (de Creada a Por vencer) -----
-- A partir de aquí ya no se agregan ni se quitan viajes.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_bill_mark_due(
    IN pid INT(11)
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
    IF vstatus <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo una factura creada se puede marcar como por vencer';
    END IF;
    IF (SELECT COUNT(*) FROM tbl_travels WHERE id_bill = pid) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La factura no tiene viajes asignados';
    END IF;
    UPDATE tbl_bills SET id_bill_status = 2 WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
