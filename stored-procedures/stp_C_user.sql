-- ----- CREAR USUARIO -----
-- Se crea sin contraseña. La API genera después el enlace de invitación.
-- Un correo repetido lanza el error 1062 (clave única), que la API traduce a 409.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_user(
    IN pemail VARCHAR(255),
    IN pname VARCHAR(255),
    IN pfirst_name VARCHAR(255),
    IN plast_name VARCHAR(255),
    IN pid_role INT(11)
)
BEGIN
    INSERT INTO tbl_users (email, password, name, first_name, last_name, id_role, id_status)
    VALUES (pemail, NULL, pname, pfirst_name, plast_name, pid_role, 1);

    SELECT LAST_INSERT_ID() AS id;
END$$
DELIMITER ;
