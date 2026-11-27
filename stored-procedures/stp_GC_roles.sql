-- ----- LISTA DE ROLES -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_roles()
BEGIN
    SELECT id, name, description
    FROM tbl_roles
    ORDER BY id ASC;
END$$
DELIMITER ;
