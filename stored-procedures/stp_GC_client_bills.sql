-- ----- FACTURAS DE UN CLIENTE (detalle del reporte de clientes) -----
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_client_bills(
    IN pid_client INT(11)
)
BEGIN
    SELECT * FROM v_bills WHERE id_client = pid_client ORDER BY invoice_date DESC, id DESC;
END$$
DELIMITER ;
