-- ----- EDITAR USUARIO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_user(
    IN pid INT(11),
    IN pemail VARCHAR(255),
    IN pname VARCHAR(255),
    IN pfirst_name VARCHAR(255),
    IN plast_name VARCHAR(255),
    IN pid_role INT(11)
)
BEGIN
    UPDATE tbl_users
    SET email = pemail,
        name = pname,
        first_name = pfirst_name,
        last_name = plast_name,
        id_role = pid_role
    WHERE id = pid
      AND id_status IN (1, 2);
END$$
DELIMITER ;
