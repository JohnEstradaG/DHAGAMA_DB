-- ----- EDITAR DESTINO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_destination(
    IN pid INT(11),
    IN pshort_name VARCHAR(100),
    IN paddress VARCHAR(255),
    IN ptype VARCHAR(10)
)
BEGIN
    UPDATE tbl_destinations
    SET short_name = pshort_name,
        address = paddress,
        type = ptype
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
