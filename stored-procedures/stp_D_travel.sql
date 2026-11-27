-- ----- ELIMINAR VIAJE -----
-- Solo un viaje capturado (sin foliar). Sus gastos se eliminan con él.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_D_travel(
    IN pid INT(11)
)
BEGIN
    DECLARE vstatus INT(11) DEFAULT NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT id_travel_status INTO vstatus FROM tbl_travels WHERE id = pid FOR UPDATE;
    IF vstatus IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Viaje no encontrado';
    END IF;
    IF vstatus <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Solo se puede eliminar un viaje capturado, que aún no se folia';
    END IF;
    DELETE FROM tbl_travels WHERE id = pid;
    COMMIT;
END$$
DELIMITER ;
