-- ----- REGISTRAR EVENTO DE INICIO O CIERRE DE SESIÓN -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_login_log(
    IN pid_user INT(11),
    IN pemail VARCHAR(255),
    IN pevent VARCHAR(20),
    IN pclient VARCHAR(10),
    IN pip VARCHAR(45),
    IN puser_agent VARCHAR(255)
)
BEGIN
    INSERT INTO tbl_login_log (id_user, email, event, client, ip, user_agent)
    VALUES (pid_user, pemail, pevent, pclient, pip, puser_agent);
END$$
DELIMITER ;
