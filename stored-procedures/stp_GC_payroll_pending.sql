-- ----- NÓMINA PENDIENTE POR PERSONA -----
-- ptype: 'driver' (operadores) o 'owner' (propietarios). Suma los viajes foliados, facturados o sin factura
-- (estado 2 a 4) que aún no se incluyen en un pago de ese tipo.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_payroll_pending(
    IN ptype VARCHAR(10)
)
BEGIN
    IF ptype = 'driver' THEN
        SELECT id_operator AS id_person, operator_name AS person_name, COUNT(*) AS travels_count, SUM(driver_pay) AS amount
        FROM v_travels
        WHERE id_travel_status BETWEEN 2 AND 4 AND driver_paid = 0
        GROUP BY id_operator, operator_name
        ORDER BY operator_name ASC;
    ELSEIF ptype = 'owner' THEN
        SELECT id_owner AS id_person, owner_name AS person_name, COUNT(*) AS travels_count, SUM(owner_pay) AS amount
        FROM v_travels
        WHERE id_travel_status BETWEEN 2 AND 4 AND owner_paid = 0
        GROUP BY id_owner, owner_name
        ORDER BY owner_name ASC;
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El tipo de nómina debe ser driver u owner';
    END IF;
END$$
DELIMITER ;
