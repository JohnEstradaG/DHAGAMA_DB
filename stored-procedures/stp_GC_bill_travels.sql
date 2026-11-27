-- ----- VIAJES ASIGNADOS A UNA FACTURA -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_bill_travels(
    IN pid_bill INT(11)
)
BEGIN
    SELECT * FROM v_travels WHERE id_bill = pid_bill ORDER BY delivery_date ASC, id ASC;
END$$
DELIMITER ;
