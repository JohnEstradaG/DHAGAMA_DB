-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Viajes y gastos de viaje, con montos de IVA y retención guardados al momento de la captura.

-- Estados del viaje (en Firestore eran 0, 2, 3 y 4; aquí 1, 2, 3 y 4):
--   1 Capturado, 2 Foliado, 3 Facturado, 4 En factura "No se factura"
CREATE TABLE tbl_travel_status (
    id   INT(11)     NOT NULL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tbl_travel_status (id, name) VALUES
    (1, 'Capturado'),
    (2, 'Foliado'),
    (3, 'Facturado'),
    (4, 'No se factura');

-- trip_type: 'local' o 'foreign' (foráneo)
-- trip_amount, trip_iva, trip_retention, driver_payment y owner_commission son copias de la tarifa, del propietario y de
-- los parámetros al capturar el viaje: si el catálogo cambia después, los viajes ya capturados no se mueven.
-- invoice_folio: folio que se asigna al "foliar" el viaje.
-- id_bill, id_driver_payment e id_owner_payment se enlazan con sus tablas en V005 y V006.
CREATE TABLE tbl_travels (
    id                      INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    trip_type               VARCHAR(10)   NOT NULL,
    id_rate                 INT(11)       NOT NULL,
    id_client               INT(11)       NOT NULL,
    id_unit                 INT(11)       NOT NULL,
    id_owner                INT(11)       NOT NULL,
    id_delivery_destination INT(11)       NOT NULL,
    id_load_destination     INT(11)       NOT NULL,
    id_operator             INT(11)       NOT NULL,
    upload_date             DATE          NOT NULL,
    delivery_date           DATE          NOT NULL,
    period_month            TINYINT(2)    NOT NULL,
    trip_amount             DECIMAL(12,2) NOT NULL,
    trip_iva                DECIMAL(12,2) NOT NULL,
    trip_retention          DECIMAL(12,2) NOT NULL,
    driver_payment          DECIMAL(12,2) NOT NULL DEFAULT 0,
    owner_commission        DECIMAL(5,2)  NOT NULL DEFAULT 0,
    id_travel_status        INT(11)       NOT NULL DEFAULT 1,
    invoice_folio           VARCHAR(50)   NULL,
    id_bill                 INT(11)       NULL,
    id_driver_payment       INT(11)       NULL,
    id_owner_payment        INT(11)       NULL,
    id_user                 INT(11)       NULL COMMENT 'Quién capturó el viaje',
    legacy_id               VARCHAR(40)   NULL UNIQUE,
    legacy_trip_id          VARCHAR(20)   NULL,
    created_at              TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_travels_client (id_client),
    INDEX idx_travels_unit (id_unit),
    INDEX idx_travels_owner (id_owner),
    INDEX idx_travels_operator (id_operator),
    INDEX idx_travels_status (id_travel_status),
    INDEX idx_travels_bill (id_bill),
    INDEX idx_travels_delivery_date (delivery_date),
    CONSTRAINT chk_travels_type CHECK (trip_type IN ('local', 'foreign')),
    CONSTRAINT chk_travels_month CHECK (period_month BETWEEN 1 AND 12),
    CONSTRAINT chk_travels_dates CHECK (delivery_date >= upload_date),
    CONSTRAINT fk_travels_rate        FOREIGN KEY (id_rate)                 REFERENCES tbl_rates (id),
    CONSTRAINT fk_travels_client      FOREIGN KEY (id_client)               REFERENCES tbl_clients (id),
    CONSTRAINT fk_travels_unit        FOREIGN KEY (id_unit)                 REFERENCES tbl_units (id),
    CONSTRAINT fk_travels_owner       FOREIGN KEY (id_owner)                REFERENCES tbl_owners (id),
    CONSTRAINT fk_travels_delivery    FOREIGN KEY (id_delivery_destination) REFERENCES tbl_destinations (id),
    CONSTRAINT fk_travels_load        FOREIGN KEY (id_load_destination)     REFERENCES tbl_destinations (id),
    CONSTRAINT fk_travels_operator    FOREIGN KEY (id_operator)             REFERENCES tbl_operators (id),
    CONSTRAINT fk_travels_status      FOREIGN KEY (id_travel_status)        REFERENCES tbl_travel_status (id),
    CONSTRAINT fk_travels_user        FOREIGN KEY (id_user)                 REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Gastos del viaje: monto, IVA y retención (solo los tipos con applies_retention) guardados al capturar el gasto.
CREATE TABLE tbl_travel_expenses (
    id                INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_travel         INT(11)       NOT NULL,
    id_expense_type   INT(11)       NOT NULL,
    amount            DECIMAL(12,2) NOT NULL,
    iva_amount        DECIMAL(12,2) NOT NULL,
    retention_amount  DECIMAL(12,2) NOT NULL DEFAULT 0,
    comment           VARCHAR(255)  NULL,
    id_user           INT(11)       NULL,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_expenses_travel (id_travel),
    CONSTRAINT chk_expenses_amount CHECK (amount > 0),
    CONSTRAINT fk_expenses_travel FOREIGN KEY (id_travel)       REFERENCES tbl_travels (id) ON DELETE CASCADE,
    CONSTRAINT fk_expenses_type   FOREIGN KEY (id_expense_type) REFERENCES tbl_expense_types (id),
    CONSTRAINT fk_expenses_user   FOREIGN KEY (id_user)         REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
