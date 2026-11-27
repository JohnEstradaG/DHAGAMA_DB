-- ----- CREAR UNIDAD -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_unit(
    IN pplates VARCHAR(20),
    IN pbrand VARCHAR(100),
    IN pmodel VARCHAR(50),
    IN pload_capacity VARCHAR(50),
    IN pcolor VARCHAR(50),
    IN pyear SMALLINT(4),
    IN pdescription VARCHAR(255),
    IN pid_unit_type INT(11),
    IN pid_owner INT(11)
)
BEGIN
    INSERT INTO tbl_units (plates, brand, model, load_capacity, color, year, description, id_unit_type, id_owner, id_status)
    VALUES (pplates, pbrand, pmodel, pload_capacity, pcolor, pyear, pdescription, pid_unit_type, pid_owner, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
