-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Datos iniciales: estados, roles (Administrador, Coordinador y Auxiliar) y el administrador inicial sin contraseña.

INSERT IGNORE INTO tbl_status (id, name) VALUES
    (1, 'Activo'),
    (2, 'Inactivo'),
    (3, 'Eliminado');

INSERT IGNORE INTO tbl_roles (id, name, description) VALUES
    (1, 'Administrador', 'Acceso total al sistema'),
    (2, 'Coordinador',   'Opera viajes, facturas y catálogos. No administra usuarios ni nóminas'),
    (3, 'Auxiliar',      'Captura viajes y gastos, y consulta');

-- Sin contraseña: `npm run migrate` muestra el enlace para que la defina.
INSERT IGNORE INTO tbl_users (email, password, name, id_role, id_status) VALUES
    ('admin@dhagama.com', NULL, 'Administrador', 1, 1);
