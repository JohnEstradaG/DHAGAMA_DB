-- ----- VISTA DE TARIFAS (con cliente, destino de entrega y tipo de unidad) -----
CREATE OR REPLACE VIEW v_rates AS
SELECT
    r.id,
    r.name,
    r.id_client,
    c.name AS client_name,
    r.id_delivery_destination,
    d.short_name AS delivery_destination_name,
    r.id_unit_type,
    t.name AS unit_type,
    r.amount,
    r.driver_payment,
    r.id_status
FROM tbl_rates r
INNER JOIN tbl_clients c ON c.id = r.id_client
INNER JOIN tbl_destinations d ON d.id = r.id_delivery_destination
INNER JOIN tbl_unit_types t ON t.id = r.id_unit_type;