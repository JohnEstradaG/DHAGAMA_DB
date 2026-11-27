-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Ajustes pedidos tras revisar el sistema anterior: faltaban los tipos de unidad
--   Camioneta 3.5 y Camioneta 1.5, y datos de la unidad para informar a los clientes (modelo,
--   color y año de fabricación; la marca ya existía desde V003).

INSERT INTO tbl_unit_types (id, name) VALUES
    (4, 'Camioneta 3.5'),
    (5, 'Camioneta 1.5');

ALTER TABLE tbl_units
    ADD COLUMN model VARCHAR(50) NULL        AFTER brand,
    ADD COLUMN color VARCHAR(50) NULL        AFTER load_capacity,
    ADD COLUMN year  SMALLINT(4) NULL        AFTER color,
    ADD CONSTRAINT chk_units_year CHECK (year IS NULL OR year BETWEEN 1980 AND 2100);
