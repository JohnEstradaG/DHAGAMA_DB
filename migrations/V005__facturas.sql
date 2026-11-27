-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Facturas y abonos. El monto y el saldo se calculan en la vista v_bills a partir de los viajes y los abonos.

-- Estados de la factura (en Firestore eran 0 a 4; aquí 1 a 5):
--   1 Creada, 2 Por vencer, 3 Vencida, 4 Pagada, 5 Cancelada
-- La tabla solo guarda 1, 2 y 5. Vencida y Pagada se calculan en v_bills.
CREATE TABLE tbl_bill_status (
    id   INT(11)     NOT NULL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tbl_bill_status (id, name) VALUES
    (1, 'Creada'),
    (2, 'Por vencer'),
    (3, 'Vencida'),
    (4, 'Pagada'),
    (5, 'Cancelada');

-- billing_type: 'billable' (Facturable) o 'non_billable' (No se factura)
-- payment_date: fecha de factura + días de crédito del cliente (la calcula la API al capturar).
-- week: semana de la factura, texto libre como en el sistema anterior.
CREATE TABLE tbl_bills (
    id                  INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    invoice_number      VARCHAR(50)   NOT NULL,
    billing_type        VARCHAR(15)   NOT NULL,
    id_client           INT(11)       NOT NULL,
    invoice_date        DATE          NOT NULL,
    counter_receipt_date DATE         NULL,
    payment_date        DATE          NOT NULL,
    week                VARCHAR(30)   NULL,
    id_bill_status      INT(11)       NOT NULL DEFAULT 1,
    cancelled_at        DATETIME      NULL,
    cancelled_by        INT(11)       NULL,
    id_user             INT(11)       NULL COMMENT 'Quién creó la factura',
    legacy_id           VARCHAR(40)   NULL UNIQUE,
    created_at          TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_bills_number (invoice_number),
    INDEX idx_bills_client (id_client),
    INDEX idx_bills_payment_date (payment_date),
    CONSTRAINT chk_bills_type CHECK (billing_type IN ('billable', 'non_billable')),
    CONSTRAINT chk_bills_stored_status CHECK (id_bill_status IN (1, 2, 5)),
    CONSTRAINT fk_bills_client FOREIGN KEY (id_client)      REFERENCES tbl_clients (id),
    CONSTRAINT fk_bills_status FOREIGN KEY (id_bill_status) REFERENCES tbl_bill_status (id),
    CONSTRAINT fk_bills_user   FOREIGN KEY (id_user)        REFERENCES tbl_users (id) ON DELETE SET NULL,
    CONSTRAINT fk_bills_cancelled_by FOREIGN KEY (cancelled_by) REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tbl_bill_payments (
    id         INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_bill    INT(11)       NOT NULL,
    amount     DECIMAL(12,2) NOT NULL,
    paid_at    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_user    INT(11)       NULL,
    INDEX idx_bill_payments_bill (id_bill),
    CONSTRAINT chk_bill_payments_amount CHECK (amount > 0),
    CONSTRAINT fk_bill_payments_bill FOREIGN KEY (id_bill) REFERENCES tbl_bills (id),
    CONSTRAINT fk_bill_payments_user FOREIGN KEY (id_user) REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE tbl_travels
    ADD CONSTRAINT fk_travels_bill FOREIGN KEY (id_bill) REFERENCES tbl_bills (id);
