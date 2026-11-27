-- ----- LISTA DE VIAJES PAGINADA (también sirve al reporte de viajes) -----
-- Los filtros con 0, '' o NULL no se aplican. Las fechas filtran por fecha de entrega, inclusive.
-- psearch: folio, id del viaje, placas, cliente u operador.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_travels_by_page(
    IN pindex INT(11),
    IN psize INT(11),
    IN psearch VARCHAR(255),
    IN pid_travel_status INT(11),
    IN pid_client INT(11),
    IN pid_unit INT(11),
    IN pid_delivery_destination INT(11),
    IN pid_operator INT(11),
    IN pperiod_month INT(11),
    IN pfrom DATE,
    IN pto DATE
)
BEGIN
    DECLARE poffset INT(11);
    SET poffset = pindex * psize;
    SELECT *
    FROM v_travels
    WHERE (psearch = '' OR CAST(id AS CHAR) = psearch OR invoice_folio LIKE CONCAT('%', psearch, '%')
           OR unit_plates LIKE CONCAT('%', psearch, '%') OR client_name LIKE CONCAT('%', psearch, '%')
           OR operator_name LIKE CONCAT('%', psearch, '%'))
      AND (pid_travel_status = 0 OR id_travel_status = pid_travel_status)
      AND (pid_client = 0 OR id_client = pid_client)
      AND (pid_unit = 0 OR id_unit = pid_unit)
      AND (pid_delivery_destination = 0 OR id_delivery_destination = pid_delivery_destination)
      AND (pid_operator = 0 OR id_operator = pid_operator)
      AND (pperiod_month = 0 OR period_month = pperiod_month)
      AND (pfrom IS NULL OR delivery_date >= pfrom)
      AND (pto IS NULL OR delivery_date <= pto)
    ORDER BY delivery_date DESC, id DESC
    LIMIT psize OFFSET poffset;
END$$
DELIMITER ;
