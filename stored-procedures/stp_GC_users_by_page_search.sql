-- ----- LISTA DE USUARIOS PAGINADA -----
-- pindex: página desde 0. psearch: texto ('' = sin filtro). pid_status: 1, 2 o 0 (activos e inactivos).
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_users_by_page_search(
    IN pindex INT(11),
    IN psize INT(11),
    IN psearch VARCHAR(255),
    IN pid_status INT(11)
)
BEGIN
    DECLARE poffset INT(11);
    SET poffset = pindex * psize;

    SELECT *
    FROM v_users
    WHERE id_status IN (1, 2)
      AND (pid_status = 0 OR id_status = pid_status)
      AND (psearch = '' OR name LIKE CONCAT('%', psearch, '%') OR email LIKE CONCAT('%', psearch, '%'))
    ORDER BY name ASC, id ASC
    LIMIT psize OFFSET poffset;
END$$
DELIMITER ;
