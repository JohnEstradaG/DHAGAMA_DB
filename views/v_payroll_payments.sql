-- ----- VISTA DE PAGOS DE NÓMINA (con el nombre del operador o propietario) -----
CREATE OR REPLACE VIEW v_payroll_payments AS
SELECT
    p.id,
    p.type,
    p.id_operator,
    p.id_owner,
    CASE WHEN p.type = 'driver'
         THEN TRIM(CONCAT_WS(' ', op.name, op.middle_name, op.last_name))
         ELSE ow.name END AS person_name,
    p.amount,
    p.paid_at,
    p.id_user,
    (SELECT COUNT(*) FROM tbl_payroll_payment_travels pt WHERE pt.id_payment = p.id) AS travels_count
FROM tbl_payroll_payments p
LEFT JOIN tbl_operators op ON op.id = p.id_operator
LEFT JOIN tbl_owners ow ON ow.id = p.id_owner;