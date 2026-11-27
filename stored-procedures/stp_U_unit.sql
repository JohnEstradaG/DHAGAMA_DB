-- ----- EDITAR UNIDAD -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_unit(
    IN pid INT(11),
    IN pplates VARCHAR(20),
    IN pbrand VARCHAR(100),
    IN pload_capacity VARCHAR(50),
    IN pdescription VARCHAR(255),
    IN pid_unit_type INT(11),
    IN pid_owner INT(11)
)
BEGIN
    UPDATE tbl_units
    SET plates = pplates,
        brand = pbrand,
        load_capacity = pload_capacity,
        description = pdescription,
        id_unit_type = pid_unit_type,
        id_owner = pid_owner
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
