-- ----- CREAR OPERADOR -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_operator(
    IN pname VARCHAR(100),
    IN pmiddle_name VARCHAR(100),
    IN plast_name VARCHAR(100),
    IN pemail VARCHAR(255),
    IN plicense_number VARCHAR(50),
    IN pphone VARCHAR(20),
    IN pphoto_path VARCHAR(255)
)
BEGIN
    INSERT INTO tbl_operators (name, middle_name, last_name, email, license_number, phone, photo_path, id_status)
    VALUES (pname, pmiddle_name, plast_name, pemail, plicense_number, pphone, pphoto_path, 1);
    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
