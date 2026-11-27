-- ----- VISTA DE UNIDADES (con tipo y propietario) -----
CREATE OR REPLACE VIEW v_units AS
SELECT
    u.id,
    u.plates,
    u.brand,
    u.model,
    u.load_capacity,
    u.color,
    u.year,
    u.description,
    u.id_unit_type,
    t.name AS unit_type,
    u.id_owner,
    o.name AS owner_name,
    u.id_status
FROM tbl_units u
INNER JOIN tbl_unit_types t ON t.id = u.id_unit_type
INNER JOIN tbl_owners o ON o.id = u.id_owner;
