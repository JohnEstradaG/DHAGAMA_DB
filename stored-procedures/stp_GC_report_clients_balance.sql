-- ----- REPORTE DE CLIENTES: SALDO PENDIENTE POR CLIENTE -----
-- Suma el saldo de las facturas Por vencer (2) y Vencidas (3). Las Creadas todavía no cuentan como cuenta por cobrar.
DELIMITER $$
CREATE OR REPLACE PROCEDURE stp_GC_report_clients_balance()
BEGIN
    SELECT
        id_client,
        client_name,
        COUNT(*) AS bills_count,
        SUM(balance) AS balance
    FROM v_bills
    WHERE id_status IN (2, 3)
    GROUP BY id_client, client_name
    ORDER BY client_name ASC;
END$$
DELIMITER ;
