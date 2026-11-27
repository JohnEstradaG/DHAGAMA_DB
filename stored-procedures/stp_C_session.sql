-- ----- CREAR SESIÓN -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_C_session(
    IN ptoken_hash CHAR(64),
    IN pid_user INT(11),
    IN pclient VARCHAR(10),
    IN pip VARCHAR(45),
    IN puser_agent VARCHAR(255),
    IN pttl_minutes INT(11)
)
BEGIN
    INSERT INTO tbl_sessions (token_hash, id_user, client, ip, user_agent, expires_at)
    VALUES (ptoken_hash, pid_user, pclient, pip, puser_agent, DATE_ADD(NOW(), INTERVAL pttl_minutes MINUTE));

    SELECT LAST_INSERT_ID() AS id_session;
END$$
DELIMITER ;
