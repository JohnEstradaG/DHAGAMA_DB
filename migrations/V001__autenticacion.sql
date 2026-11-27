-- autor: Jonathan Estrada
-- fecha: 2026-11-27
-- descripcion: Esquema inicial de autenticación: estados, roles, usuarios, sesiones y bitácora de accesos.

-- ----- ESTADOS Y ROLES -----

CREATE TABLE tbl_status (
    id   INT(11)      NOT NULL PRIMARY KEY,
    name VARCHAR(50)  NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE tbl_roles (
    id          INT(11)      NOT NULL PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL UNIQUE,
    description VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----- USUARIOS -----
-- password es NULL hasta que el usuario define su contraseña desde el enlace del correo.
-- setup_token_hash: hash SHA-256 del token del enlace (invitación o restablecimiento).
-- Es de un solo uso y caduca en setup_token_expires.
CREATE TABLE tbl_users (
    id                  INT(11)      NOT NULL AUTO_INCREMENT PRIMARY KEY,
    email               VARCHAR(255) NOT NULL UNIQUE,
    password            VARCHAR(255) NULL,
    name                VARCHAR(255) NOT NULL,
    first_name          VARCHAR(255) NULL,
    last_name           VARCHAR(255) NULL,
    id_role             INT(11)      NOT NULL,
    id_status           INT(11)      NOT NULL DEFAULT 1,
    setup_token_hash    CHAR(64)     NULL UNIQUE,
    setup_token_expires DATETIME     NULL,
    failed_attempts     INT(11)      NOT NULL DEFAULT 0,
    locked_until        DATETIME     NULL,
    last_login_at       DATETIME     NULL,
    created_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role   FOREIGN KEY (id_role)   REFERENCES tbl_roles (id),
    CONSTRAINT fk_users_status FOREIGN KEY (id_status) REFERENCES tbl_status (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----- SESIONES -----
-- El cliente recibe un token aleatorio. Aquí solo se guarda su hash SHA-256,
-- así que un volcado de la base no permite suplantar sesiones.
CREATE TABLE tbl_sessions (
    id         BIGINT(20)   NOT NULL AUTO_INCREMENT PRIMARY KEY,
    token_hash CHAR(64)     NOT NULL UNIQUE,
    id_user    INT(11)      NOT NULL,
    client     VARCHAR(10)  NOT NULL DEFAULT 'web',
    ip         VARCHAR(45)  NULL,
    user_agent VARCHAR(255) NULL,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME     NOT NULL,
    revoked_at DATETIME     NULL,
    INDEX idx_sessions_user (id_user),
    INDEX idx_sessions_expires (expires_at),
    CONSTRAINT fk_sessions_user FOREIGN KEY (id_user) REFERENCES tbl_users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----- BITÁCORA DE INICIOS DE SESIÓN -----
-- event: success | wrong_password | unknown_user | not_activated | locked | logout
-- id_user es NULL cuando el correo no corresponde a un usuario activo.
CREATE TABLE tbl_login_log (
    id         BIGINT(20)   NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_user    INT(11)      NULL,
    email      VARCHAR(255) NOT NULL,
    event      VARCHAR(20)  NOT NULL,
    client     VARCHAR(10)  NOT NULL DEFAULT 'web',
    ip         VARCHAR(45)  NULL,
    user_agent VARCHAR(255) NULL,
    created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_login_log_created (created_at),
    INDEX idx_login_log_user (id_user),
    INDEX idx_login_log_email (email),
    CONSTRAINT fk_login_log_user FOREIGN KEY (id_user) REFERENCES tbl_users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
