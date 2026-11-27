-- ----- EDITAR OPERADOR -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_operator(
    IN pid INT(11),
    IN pname VARCHAR(100),
    IN pmiddle_name VARCHAR(100),
    IN plast_name VARCHAR(100),
    IN pemail VARCHAR(255),
    IN plicense_number VARCHAR(50),
    IN pphone VARCHAR(20),
    IN pphoto_path VARCHAR(255)
)
BEGIN
    UPDATE tbl_operators
    SET name = pname,
        middle_name = pmiddle_name,
        last_name = plast_name,
        email = pemail,
        license_number = plicense_number,
        phone = pphone,
        photo_path = pphoto_path
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
