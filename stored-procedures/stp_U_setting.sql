-- ----- CAMBIAR UN PARÁMETRO DE CÁLCULO -----
-- Solo afecta a los viajes que se capturen después y a los pagos de nómina que aún no se hacen.
-- Los viajes ya capturados conservan su IVA y retención.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_setting(
    IN pcode VARCHAR(50),
    IN pvalue DECIMAL(12,4)
)
BEGIN
    IF pvalue < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El valor no puede ser negativo';
    END IF;
    IF pcode IN ('iva_rate', 'retention_rate', 'driver_foreign_rate') AND pvalue > 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Las tasas se escriben como fracción (0.16 = 16 %) y no pueden ser mayores a 1';
    END IF;
    UPDATE tbl_settings SET value = pvalue WHERE code = pcode;
    IF ROW_COUNT() = 0 AND (SELECT COUNT(*) FROM tbl_settings WHERE code = pcode) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Parámetro no encontrado';
    END IF;
END$$
DELIMITER ;
