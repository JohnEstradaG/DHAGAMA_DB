-- ----- VISTA DE FACTURAS: monto, abonos, saldo y estado calculados -----
-- total   = suma del total de los viajes asignados (0 si está cancelada: sus viajes se liberan).
-- balance = total - abonos. Agregar o quitar viajes no borra los abonos.
-- effective_status (id de tbl_bill_status):
--   5 Cancelada       si se canceló
--   4 Pagada          si tiene monto y el saldo es 0
--   3 Vencida         si el usuario la marcó "Por vencer" y ya llegó la fecha de pago
--   2 Por vencer      si el usuario la marcó
--   1 Creada          en cualquier otro caso
CREATE OR REPLACE VIEW v_bills AS
SELECT
    b.id,
    b.invoice_number,
    b.billing_type,
    b.id_client,
    c.name AS client_name,
    b.invoice_date,
    b.counter_receipt_date,
    b.payment_date,
    b.week,
    GREATEST(DATEDIFF(b.payment_date, CURDATE()), 0) AS days_to_due,
    COALESCE(bt.travels_count, 0) AS travels_count,
    COALESCE(bt.total, 0) AS total,
    COALESCE(bp.paid, 0) AS paid,
    (COALESCE(bt.total, 0) - COALESCE(bp.paid, 0)) AS balance,
    b.id_bill_status AS stored_status,
    CASE
        WHEN b.id_bill_status = 5 THEN 5
        WHEN COALESCE(bt.total, 0) > 0 AND COALESCE(bt.total, 0) - COALESCE(bp.paid, 0) <= 0 THEN 4
        WHEN b.id_bill_status = 2 AND b.payment_date <= CURDATE() THEN 3
        ELSE b.id_bill_status
    END AS id_status,
    b.cancelled_at,
    b.created_at
FROM tbl_bills b
INNER JOIN tbl_clients c ON c.id = b.id_client
LEFT JOIN (
    SELECT id_bill, COUNT(*) AS travels_count, SUM(total) AS total
    FROM v_travels
    WHERE id_bill IS NOT NULL
    GROUP BY id_bill
) bt ON bt.id_bill = b.id
LEFT JOIN (
    SELECT id_bill, SUM(amount) AS paid
    FROM tbl_bill_payments
    GROUP BY id_bill
) bp ON bp.id_bill = b.id;