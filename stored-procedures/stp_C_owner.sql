-- ----- CREAR PROPIETARIO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_owner(
    IN pname VARCHAR(150),
    IN pphone VARCHAR(20),
    IN pcommission DECIMAL(5,2),
    IN ptype VARCHAR(10)
)
BEGIN
    INSERT INTO tbl_owners (name, phone, commission, type, id_status)
    VALUES (pname, pphone, pcommission, ptype, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
