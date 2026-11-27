-- ----- EDITAR CLIENTE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_client(
    IN pid INT(11),
    IN pname VARCHAR(150),
    IN pcontact_name VARCHAR(150),
    IN pphone VARCHAR(20),
    IN pcredit_days INT(11)
)
BEGIN
    UPDATE tbl_clients
    SET name = pname,
        contact_name = pcontact_name,
        phone = pphone,
        credit_days = pcredit_days
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
