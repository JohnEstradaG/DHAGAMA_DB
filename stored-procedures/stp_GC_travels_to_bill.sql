-- ----- VIAJES FOLIADOS DISPONIBLES PARA UNA FACTURA (mismo cliente que la factura) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_travels_to_bill(
    IN pid_bill INT(11)
)
BEGIN
    SELECT t.*
    FROM v_travels t
    INNER JOIN tbl_bills b ON b.id = pid_bill AND b.id_client = t.id_client
    WHERE t.id_travel_status = 2
    ORDER BY t.delivery_date ASC, t.id ASC;
END$$
DELIMITER ;
