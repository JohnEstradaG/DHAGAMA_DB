-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Pagos de nómina a operadores y propietarios, con el detalle de los viajes que cubre cada pago.

-- type: 'driver' (operador) o 'owner' (propietario). Exactamente uno de id_operator e id_owner tiene valor.
CREATE TABLE tbl_payroll_payments (
    id          INT(11)       NOT NULL AUTO_INCREMENT PRIMARY KEY,
    type        VARCHAR(10)   NOT NULL,
    id_operator INT(11)       NULL,
    id_owner    INT(11)       NULL,
    amount      DECIMAL(12,2) NOT NULL,
    paid_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_user     INT(11)       NULL,
    legacy_id   VARCHAR(40)   NULL UNIQUE,
    INDEX idx_payroll_paid_at (paid_at),
    INDEX idx_payroll_operator (id_operator),
    INDEX idx_payroll_owner (id_owner),
    CONSTRAINT chk_payroll_type CHECK (
        (type = 'driver' AND id_operator IS NOT NULL AND id_owner IS NULL)
        OR (type = 'owner' AND id_owner IS NOT NULL AND id_operator IS NULL)
    ),
    CONSTRAINT chk_payroll_amount CHECK (amount > 0),
    CONSTRAINT fk_payroll_operator FOREIGN KEY (id_operator) REFERENCES tbl_operators (id),
    CONSTRAINT fk_payroll_owner    FOREIGN KEY (id_owner)    REFERENCES tbl_owners (id),
    CONSTRAINT fk_payroll_user     FOREIGN KEY (id_user)     REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lo que correspondió pagar por cada viaje dentro del pago (queda guardado aunque cambien los parámetros).
CREATE TABLE tbl_payroll_payment_travels (
    id_payment INT(11)       NOT NULL,
    id_travel  INT(11)       NOT NULL,
    amount     DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (id_payment, id_travel),
    INDEX idx_payroll_travels_travel (id_travel),
    CONSTRAINT fk_payroll_travels_payment FOREIGN KEY (id_payment) REFERENCES tbl_payroll_payments (id) ON DELETE CASCADE,
    CONSTRAINT fk_payroll_travels_travel  FOREIGN KEY (id_travel)  REFERENCES tbl_travels (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE tbl_travels
    ADD CONSTRAINT fk_travels_driver_payment FOREIGN KEY (id_driver_payment) REFERENCES tbl_payroll_payments (id),
    ADD CONSTRAINT fk_travels_owner_payment  FOREIGN KEY (id_owner_payment)  REFERENCES tbl_payroll_payments (id);
