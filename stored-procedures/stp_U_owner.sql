-- ----- EDITAR PROPIETARIO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_owner(
    IN pid INT(11),
    IN pname VARCHAR(150),
    IN pphone VARCHAR(20),
    IN pcommission DECIMAL(5,2),
    IN ptype VARCHAR(10)
)
BEGIN
    UPDATE tbl_owners
    SET name = pname,
        phone = pphone,
        commission = pcommission,
        type = ptype
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
