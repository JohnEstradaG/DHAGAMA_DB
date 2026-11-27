-- ----- CREAR DESTINO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_destination(
    IN pshort_name VARCHAR(100),
    IN paddress VARCHAR(255),
    IN ptype VARCHAR(10)
)
BEGIN
    INSERT INTO tbl_destinations (short_name, address, type, id_status)
    VALUES (pshort_name, paddress, ptype, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
