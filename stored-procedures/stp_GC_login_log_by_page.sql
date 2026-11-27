-- ----- LISTA PAGINADA DE LA BITÁCORA DE ACCESOS -----
-- psearch: texto en correo o IP ('' = sin filtro). pevent: evento ('' = todos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_login_log_by_page(
    IN pindex INT(11),
    IN psize INT(11),
    IN psearch VARCHAR(255),
    IN pevent VARCHAR(20)
)
BEGIN
    DECLARE poffset INT(11);
    SET poffset = pindex * psize;

    SELECT
        l.id,
        l.id_user,
        l.email,
        u.name AS user_name,
        l.event,
        l.client,
        l.ip,
        l.user_agent,
        l.created_at
    FROM tbl_login_log l
    LEFT JOIN tbl_users u ON u.id = l.id_user
    WHERE (pevent = '' OR l.event = pevent)
      AND (psearch = '' OR l.email LIKE CONCAT('%', psearch, '%') OR l.ip LIKE CONCAT('%', psearch, '%'))
    ORDER BY l.created_at DESC, l.id DESC
    LIMIT psize OFFSET poffset;
END$$
DELIMITER ;
