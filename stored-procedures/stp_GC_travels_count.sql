-- ----- TOTAL DE VIAJES Y SUMAS PARA LA PAGINACIÓN Y EL REPORTE -----
-- Mismos filtros que stp_GC_travels_by_page.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_travels_count(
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
    SELECT
        COUNT(*) AS total,
        COALESCE(SUM(trip_total), 0) AS sum_trip_total,
        COALESCE(SUM(expenses_total), 0) AS sum_expenses_total,
        COALESCE(SUM(total), 0) AS sum_total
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
      AND (pto IS NULL OR delivery_date <= pto);
END$$
DELIMITER ;
