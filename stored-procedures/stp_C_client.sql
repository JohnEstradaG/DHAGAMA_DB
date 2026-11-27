-- ----- CREAR CLIENTE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_client(
    IN pname VARCHAR(150),
    IN pcontact_name VARCHAR(150),
    IN pphone VARCHAR(20),
    IN pcredit_days INT(11)
)
BEGIN
    INSERT INTO tbl_clients (name, contact_name, phone, credit_days, id_status)
    VALUES (pname, pcontact_name, pphone, pcredit_days, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
