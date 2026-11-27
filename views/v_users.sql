-- ----- VISTA DE USUARIOS (sin contraseña ni token) -----
-- pending_setup = 1 cuando el usuario aún no ha definido su contraseña.
CREATE OR REPLACE VIEW v_users AS
SELECT
    u.id,
    u.email,
    u.name,
    u.first_name,
    u.last_name,
    u.id_role,
    r.name AS role,
    u.id_status,
    (u.password IS NULL) AS pending_setup,
    u.setup_token_expires,
    u.last_login_at,
    u.created_at
FROM tbl_users u
INNER JOIN tbl_roles r ON r.id = u.id_role;
