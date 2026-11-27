-- ----- LISTA DE TIPOS DE GASTO -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_expense_types()
BEGIN
    SELECT id, name, applies_retention, requires_comment FROM tbl_expense_types ORDER BY id ASC;
END$$
DELIMITER ;
