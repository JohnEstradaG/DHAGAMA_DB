-- ----- GASTOS DE UN VIAJE -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_travel_expenses(
    IN pid_travel INT(11)
)
BEGIN
    SELECT
        e.id,
        e.id_travel,
        e.id_expense_type,
        t.name AS expense_type,
        e.amount,
        e.iva_amount,
        e.retention_amount,
        (e.amount + e.iva_amount - e.retention_amount) AS total,
        e.comment,
        e.created_at
    FROM tbl_travel_expenses e
    INNER JOIN tbl_expense_types t ON t.id = e.id_expense_type
    WHERE e.id_travel = pid_travel
    ORDER BY e.id ASC;
END$$
DELIMITER ;
