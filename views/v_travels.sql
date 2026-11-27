-- ----- VISTA DE VIAJES: nombres, totales y pagos de nómina calculados -----
-- Una sola fórmula para todo el sistema:
--   trip_total      = monto + IVA - retención del viaje
--   expenses_total  = suma de (monto + IVA - retención) de cada gasto
--   total           = trip_total + expenses_total
-- Nómina (los parámetros salen de tbl_settings):
--   driver_pay  foráneo = monto * driver_foreign_rate;  local = pago por viaje de la tarifa (driver_payment)
--   owner_pay   foráneo = monto - owner_foreign_deduction + gastos (sin IVA)
--               local   = monto - monto * comisión / 100 + gastos (sin IVA)
-- driver_paid / owner_paid: el viaje ya se incluyó en un pago de nómina.
CREATE OR REPLACE VIEW v_travels AS
SELECT
    t.id,
    t.trip_type,
    t.id_rate,
    r.name AS rate_name,
    t.id_client,
    c.name AS client_name,
    t.id_unit,
    u.plates AS unit_plates,
    t.id_owner,
    ow.name AS owner_name,
    t.id_delivery_destination,
    dd.short_name AS delivery_destination_name,
    t.id_load_destination,
    ld.short_name AS load_destination_name,
    t.id_operator,
    TRIM(CONCAT_WS(' ', op.name, op.middle_name, op.last_name)) AS operator_name,
    t.upload_date,
    t.delivery_date,
    t.period_month,
    t.trip_amount,
    t.trip_iva,
    t.trip_retention,
    (t.trip_amount + t.trip_iva - t.trip_retention) AS trip_total,
    COALESCE(e.expenses_amount, 0) AS expenses_amount,
    COALESCE(e.expenses_iva, 0) AS expenses_iva,
    COALESCE(e.expenses_retention, 0) AS expenses_retention,
    (COALESCE(e.expenses_amount, 0) + COALESCE(e.expenses_iva, 0) - COALESCE(e.expenses_retention, 0)) AS expenses_total,
    (t.trip_iva + COALESCE(e.expenses_iva, 0)) AS iva,
    (t.trip_retention + COALESCE(e.expenses_retention, 0)) AS retention,
    (t.trip_amount + t.trip_iva - t.trip_retention
        + COALESCE(e.expenses_amount, 0) + COALESCE(e.expenses_iva, 0) - COALESCE(e.expenses_retention, 0)) AS total,
    CASE WHEN t.trip_type = 'foreign'
         THEN ROUND(t.trip_amount * (SELECT value FROM tbl_settings WHERE code = 'driver_foreign_rate'), 2)
         ELSE t.driver_payment END AS driver_pay,
    CASE WHEN t.trip_type = 'foreign'
         THEN t.trip_amount - (SELECT value FROM tbl_settings WHERE code = 'owner_foreign_deduction') + COALESCE(e.expenses_amount, 0)
         ELSE t.trip_amount - ROUND(t.trip_amount * t.owner_commission / 100, 2) + COALESCE(e.expenses_amount, 0) END AS owner_pay,
    t.id_travel_status,
    s.name AS travel_status,
    t.invoice_folio,
    t.id_bill,
    b.invoice_number AS bill_invoice_number,
    (t.id_driver_payment IS NOT NULL) AS driver_paid,
    (t.id_owner_payment IS NOT NULL) AS owner_paid,
    t.id_driver_payment,
    t.id_owner_payment,
    t.created_at
FROM tbl_travels t
INNER JOIN tbl_travel_status s ON s.id = t.id_travel_status
INNER JOIN tbl_rates r ON r.id = t.id_rate
INNER JOIN tbl_clients c ON c.id = t.id_client
INNER JOIN tbl_units u ON u.id = t.id_unit
INNER JOIN tbl_owners ow ON ow.id = t.id_owner
INNER JOIN tbl_destinations dd ON dd.id = t.id_delivery_destination
INNER JOIN tbl_destinations ld ON ld.id = t.id_load_destination
INNER JOIN tbl_operators op ON op.id = t.id_operator
LEFT JOIN tbl_bills b ON b.id = t.id_bill
LEFT JOIN (
    SELECT id_travel,
           SUM(amount) AS expenses_amount,
           SUM(iva_amount) AS expenses_iva,
           SUM(retention_amount) AS expenses_retention
    FROM tbl_travel_expenses
    GROUP BY id_travel
) e ON e.id_travel = t.id;