-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Catálogos: clientes, destinos, propietarios, operadores, tipos de unidad, unidades, tarifas, tipos de gasto y parámetros.

-- Todos los catálogos usan id_status de tbl_status: 1 activo, 2 inactivo, 3 eliminado (baja lógica).
-- Los campos legacy_id guardan el id del documento de Firestore para poder repetir la migración de datos sin duplicar.

CREATE TABLE tbl_clients (
    id           INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(150)  NOT NULL,
    contact_name VARCHAR(150)  NULL,
    phone        VARCHAR(20)   NULL,
    credit_days  INT(11)       NOT NULL DEFAULT 0,
    id_status    INT(11)       NOT NULL DEFAULT 1,
    legacy_id    VARCHAR(40)   NULL UNIQUE,
    created_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_clients_credit CHECK (credit_days >= 0),
    CONSTRAINT fk_clients_status FOREIGN KEY (id_status) REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- type: 'delivery' (entrega) o 'load' (carga)
CREATE TABLE tbl_destinations (
    id         INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    short_name VARCHAR(100)  NOT NULL,
    address    VARCHAR(255)  NULL,
    type       VARCHAR(10)   NOT NULL,
    id_status  INT(11)       NOT NULL DEFAULT 1,
    legacy_id  VARCHAR(40)   NULL UNIQUE,
    created_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_destinations_type CHECK (type IN ('delivery', 'load')),
    CONSTRAINT fk_destinations_status FOREIGN KEY (id_status) REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- type: 'internal' (Interno), 'third' (Tercero) o 'external' (Externo)
-- commission: porcentaje que se descarga al propietario en viajes locales (0 a 100).
CREATE TABLE tbl_owners (
    id         INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(150)  NOT NULL,
    phone      VARCHAR(20)   NULL,
    commission DECIMAL(5,2)  NOT NULL DEFAULT 0,
    type       VARCHAR(10)   NOT NULL,
    id_status  INT(11)       NOT NULL DEFAULT 1,
    legacy_id  VARCHAR(40)   NULL UNIQUE,
    created_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_owners_commission CHECK (commission >= 0 AND commission <= 100),
    CONSTRAINT chk_owners_type CHECK (type IN ('internal', 'third', 'external')),
    CONSTRAINT fk_owners_status FOREIGN KEY (id_status) REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tbl_operators (
    id             INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100)  NOT NULL,
    middle_name    VARCHAR(100)  NULL,
    last_name      VARCHAR(100)  NULL,
    email          VARCHAR(255)  NULL,
    license_number VARCHAR(50)   NULL,
    phone          VARCHAR(20)   NULL,
    photo_path     VARCHAR(255)  NULL,
    id_status      INT(11)       NOT NULL DEFAULT 1,
    legacy_id      VARCHAR(40)   NULL UNIQUE,
    created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_operators_status FOREIGN KEY (id_status) REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tbl_unit_types (
    id   INT(11)     NOT NULL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tbl_unit_types (id, name) VALUES
    (1, 'Trailer'),
    (2, 'Torton'),
    (3, '3 1/2');

CREATE TABLE tbl_units (
    id            INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    plates        VARCHAR(20)   NOT NULL UNIQUE,
    brand         VARCHAR(100)  NULL,
    load_capacity VARCHAR(50)   NULL,
    description   VARCHAR(255)  NULL,
    id_unit_type  INT(11)       NOT NULL,
    id_owner      INT(11)       NOT NULL,
    id_status     INT(11)       NOT NULL DEFAULT 1,
    legacy_id     VARCHAR(40)   NULL UNIQUE,
    created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_units_owner (id_owner),
    CONSTRAINT fk_units_type   FOREIGN KEY (id_unit_type) REFERENCES tbl_unit_types (id),
    CONSTRAINT fk_units_owner  FOREIGN KEY (id_owner)     REFERENCES tbl_owners (id),
    CONSTRAINT fk_units_status FOREIGN KEY (id_status)    REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tarifa: precio de un viaje para un cliente y un destino de entrega.
-- amount: lo que se cobra al cliente (sin IVA). driver_payment: pago al operador en viajes locales.
CREATE TABLE tbl_rates (
    id                      INT(11)        NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name                    VARCHAR(150)   NOT NULL,
    id_client               INT(11)        NOT NULL,
    id_delivery_destination INT(11)        NOT NULL,
    id_unit_type            INT(11)        NOT NULL,
    amount                  DECIMAL(12,2)  NOT NULL,
    driver_payment          DECIMAL(12,2)  NOT NULL DEFAULT 0,
    id_status               INT(11)        NOT NULL DEFAULT 1,
    legacy_id               VARCHAR(40)    NULL UNIQUE,
    created_at              TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_rates_client (id_client),
    CONSTRAINT chk_rates_amount CHECK (amount >= 0 AND driver_payment >= 0),
    CONSTRAINT fk_rates_client      FOREIGN KEY (id_client)               REFERENCES tbl_clients (id),
    CONSTRAINT fk_rates_destination FOREIGN KEY (id_delivery_destination) REFERENCES tbl_destinations (id),
    CONSTRAINT fk_rates_unit_type   FOREIGN KEY (id_unit_type)            REFERENCES tbl_unit_types (id),
    CONSTRAINT fk_rates_status      FOREIGN KEY (id_status)               REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tipos de gasto de un viaje.
-- applies_retention: el gasto lleva retención. requires_comment: el comentario es obligatorio.
CREATE TABLE tbl_expense_types (
    id                INT(11)     NOT NULL PRIMARY KEY,
    name              VARCHAR(50) NOT NULL UNIQUE,
    applies_retention TINYINT(1)  NOT NULL DEFAULT 0,
    requires_comment  TINYINT(1)  NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tbl_expense_types (id, name, applies_retention, requires_comment) VALUES
    (1, 'Maniobra', 0, 0),
    (2, 'Estadías', 0, 0),
    (3, 'Casetas',  0, 0),
    (4, 'Extras',   1, 1);

-- Parámetros de cálculo. Antes estaban fijos en el código de la web.
--   iva_rate: IVA de viajes y gastos (0.16 = 16 %)
--   retention_rate: retención de viajes y de gastos que la aplican (0.04 = 4 %)
--   driver_foreign_rate: pago al operador en viajes foráneos, sobre el monto del viaje (0.15 = 15 %)
--   owner_foreign_deduction: importe que se descuenta al propietario en viajes foráneos
CREATE TABLE tbl_settings (
    code        VARCHAR(50)   NOT NULL PRIMARY KEY,
    value       DECIMAL(12,4) NOT NULL,
    description VARCHAR(255)  NOT NULL,
    updated_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tbl_settings (code, value, description) VALUES
    ('iva_rate',                0.1600, 'IVA de viajes y gastos (0.16 = 16 %)'),
    ('retention_rate',          0.0400, 'Retención de viajes y de gastos tipo Extras (0.04 = 4 %)'),
    ('driver_foreign_rate',     0.1500, 'Pago al operador en viajes foráneos, sobre el monto del viaje (0.15 = 15 %)'),
    ('owner_foreign_deduction', 650.0000, 'Importe que se descuenta al propietario en viajes foráneos');
