-- ----- CREAR UNIDAD -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_unit(
    IN pplates VARCHAR(20),
    IN pbrand VARCHAR(100),
    IN pload_capacity VARCHAR(50),
    IN pdescription VARCHAR(255),
    IN pid_unit_type INT(11),
    IN pid_owner INT(11)
)
BEGIN
    INSERT INTO tbl_units (plates, brand, load_capacity, description, id_unit_type, id_owner, id_status)
    VALUES (pplates, pbrand, pload_capacity, pdescription, pid_unit_type, pid_owner, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
