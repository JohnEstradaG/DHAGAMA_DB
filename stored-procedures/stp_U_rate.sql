-- ----- EDITAR TARIFA -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_rate(
    IN pid INT(11),
    IN pname VARCHAR(150),
    IN pid_client INT(11),
    IN pid_delivery_destination INT(11),
    IN pid_unit_type INT(11),
    IN pamount DECIMAL(12,2),
    IN pdriver_payment DECIMAL(12,2)
)
BEGIN
    UPDATE tbl_rates
    SET name = pname,
        id_client = pid_client,
        id_delivery_destination = pid_delivery_destination,
        id_unit_type = pid_unit_type,
        amount = pamount,
        driver_payment = pdriver_payment
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
