-- ----- ACTIVAR (1), DESACTIVAR (2) O ELIMINAR (3) PROPIETARIO -----
-- Un registro eliminado ya no se puede cambiar. Los viajes y facturas que lo usan conservan su referencia.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_U_owner_status(
    IN pid INT(11),
    IN pid_status INT(11)
)
BEGIN
    UPDATE tbl_owners
    SET id_status = pid_status
    WHERE id = pid
      AND id_status IN (1, 2)
      AND pid_status IN (1, 2, 3);
END$$
DELIMITER ;
