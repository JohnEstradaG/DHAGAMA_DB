-- ----- CREAR TARIFA -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_rate(
    IN pname VARCHAR(150),
    IN pid_client INT(11),
    IN pid_delivery_destination INT(11),
    IN pid_unit_type INT(11),
    IN pamount DECIMAL(12,2),
    IN pdriver_payment DECIMAL(12,2)
)
BEGIN
    INSERT INTO tbl_rates (name, id_client, id_delivery_destination, id_unit_type, amount, driver_payment, id_status)
    VALUES (pname, pid_client, pid_delivery_destination, pid_unit_type, pamount, pdriver_payment, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
