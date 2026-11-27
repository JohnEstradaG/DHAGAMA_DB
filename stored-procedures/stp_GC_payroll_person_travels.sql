-- ----- VIAJES DE UN OPERADOR O PROPIETARIO PARA LA NÓMINA -----
-- ponly_pending = 1: solo los pendientes de pago. 0: todos los suyos.
-- pay es lo que corresponde pagar por el viaje (pago del operador o del propietario según ptype).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_payroll_person_travels(
    IN ptype VARCHAR(10),
    IN pid_person INT(11),
    IN ponly_pending TINYINT(1)
)
BEGIN
    IF ptype = 'driver' THEN
        SELECT t.*, t.driver_pay AS pay
        FROM v_travels t
        WHERE t.id_operator = pid_person
          AND t.id_travel_status BETWEEN 2 AND 4
          AND (ponly_pending = 0 OR t.driver_paid = 0)
        ORDER BY t.delivery_date ASC, t.id ASC;
    ELSEIF ptype = 'owner' THEN
        SELECT t.*, t.owner_pay AS pay
        FROM v_travels t
        WHERE t.id_owner = pid_person
          AND t.id_travel_status BETWEEN 2 AND 4
          AND (ponly_pending = 0 OR t.owner_paid = 0)
        ORDER BY t.delivery_date ASC, t.id ASC;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de nómina debe ser driver u owner';
    END IF;
END$$
DELIMITER ;
