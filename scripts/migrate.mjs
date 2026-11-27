// Versionamiento de la base de datos de DHAGAMA.
//
//   npm run status                     Versión actual, cambios aplicados y pendientes.
//   npm run migrate                    Aplica las migraciones pendientes (hasta la última).
//   npm run migrate -- --to 3          Aplica las migraciones pendientes hasta la versión 3.
//   npm run new -- "agregar productos" Crea la siguiente migración con su encabezado.
//   npm run changelog                  Regenera CHANGELOG.md a partir de los encabezados.
//   npm run baseline -- --version 2    Marca una base ya existente como si estuviera en la versión 2.
//   npm run reset -- --yes             Solo desarrollo: borra la base y la crea desde cero.
//   npm run admin-link                 Genera un enlace nuevo para que el administrador inicial defina su contraseña.
//
// Migraciones (migrations/V###__descripcion.sql): se ejecutan una sola vez, en orden.
//   Una vez aplicadas no se editan: cualquier cambio va en una migración nueva.
// Vistas y procedimientos (views/, stored-procedures/): usan CREATE OR REPLACE y se vuelven
//   a aplicar cuando su archivo cambia.

import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import mysql from 'mysql2/promise';

dotenv.config({ quiet: true });

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const MIGRATIONS_DIR = path.join(root, 'migrations');
const REPEATABLE_DIRS = ['views', 'stored-procedures'];
const MIGRATION_FILE = /^V(\d{3,})__([a-z0-9_]+)\.sql$/;

const {
    DB_HOST = 'localhost',
    DB_PORT = '3306',
    DB_USER = 'root',
    DB_PASSWORD = '',
    DB_DATABASE,
    DB_APP_USER,
    DB_APP_PASSWORD,
    WEB_URL = 'http://localhost:4201',
    ADMIN_EMAIL = 'admin@dhagama.com',
    NODE_ENV,
} = process.env;

// ---------------------------------------------------------------- utilidades

const args = process.argv.slice(2);
const command = args[0] ?? 'status';
const option = (name) => {
    const i = args.indexOf(`--${name}`);
    return i === -1 ? undefined : (args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : true);
};

const fail = (message) => {
    console.error(`\n  ERROR: ${message}\n`);
    process.exit(1);
};

const sha256 = (text) => crypto.createHash('sha256').update(text).digest('hex');
const readSql = (file) => fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '').replace(/\r\n/g, '\n');
const relative = (file) => path.relative(root, file).replace(/\\/g, '/');
const pad = (n) => String(n).padStart(3, '0');
const formatDate = (d) => (d ? new Date(d).toLocaleString('es-MX', { dateStyle: 'short', timeStyle: 'short' }) : '');

/** Quién ejecuta el cambio: usuario del sistema y equipo. */
const executor = () => `${os.userInfo().username}@${os.hostname()}`.slice(0, 255);

/** Autor para migraciones nuevas: nombre de git, o el usuario del sistema. */
const gitAuthor = () => {
    const read = (key) => {
        try {
            return execSync(`git config ${key}`, { stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim();
        } catch {
            return '';
        }
    };
    return read('user.name') || os.userInfo().username || read('user.email') || 'desconocido';
};

/** Lee el encabezado de una migración: líneas "-- clave: valor" al inicio del archivo. */
const parseHeader = (sql) => {
    const meta = {};
    for (const line of sql.split('\n')) {
        if (!line.trim()) continue;
        const match = line.match(/^--\s*(autor|fecha|descripcion)\s*:\s*(.+)$/i);
        if (match) {
            meta[match[1].toLowerCase()] = match[2].trim();
        } else if (!line.startsWith('--')) {
            break;
        }
    }
    return meta;
};

/**
 * Divide un archivo en sentencias. Entiende DELIMITER, así que una migración puede
 * incluir procedimientos. Las líneas de comentario nunca cierran una sentencia.
 */
const splitStatements = (sql) => {
    const statements = [];
    let delimiter = ';';
    let buffer = [];
    const flush = () => {
        const text = buffer.join('\n').trim();
        const hasCode = text.split('\n').some((l) => l.trim() && !l.trim().startsWith('--'));
        if (hasCode) statements.push(text);
        buffer = [];
    };

    for (const line of sql.split('\n')) {
        const change = line.match(/^\s*DELIMITER\s+(\S+)\s*$/i);
        if (change) {
            flush();
            delimiter = change[1];
            continue;
        }
        if (line.trim().startsWith('--')) {
            buffer.push(line);
            continue;
        }
        const trimmed = line.trimEnd();
        if (trimmed.endsWith(delimiter)) {
            buffer.push(trimmed.slice(0, -delimiter.length));
            flush();
        } else {
            buffer.push(line);
        }
    }
    flush();
    return statements;
};

// ---------------------------------------------------------------- archivos

const listMigrations = () => {
    if (!fs.existsSync(MIGRATIONS_DIR)) return [];
    const migrations = [];
    for (const file of fs.readdirSync(MIGRATIONS_DIR).sort()) {
        if (!file.endsWith('.sql')) continue;
        const match = file.match(MIGRATION_FILE);
        if (!match) fail(`"migrations/${file}" no sigue el formato V###__descripcion.sql (minúsculas, números y guion bajo).`);
        const fullPath = path.join(MIGRATIONS_DIR, file);
        const sql = readSql(fullPath);
        migrations.push({ version: Number(match[1]), file, fullPath, sql, checksum: sha256(sql), meta: parseHeader(sql) });
    }
    migrations.sort((a, b) => a.version - b.version);
    for (let i = 1; i < migrations.length; i++) {
        if (migrations[i].version === migrations[i - 1].version) {
            fail(`Hay dos migraciones con la versión ${pad(migrations[i].version)}: ${migrations[i - 1].file} y ${migrations[i].file}.`);
        }
    }
    return migrations;
};

const listRepeatables = () =>
    REPEATABLE_DIRS.flatMap((dir) => {
        const full = path.join(root, dir);
        if (!fs.existsSync(full)) return [];
        return fs
            .readdirSync(full)
            .filter((f) => f.endsWith('.sql'))
            .sort()
            .map((f) => {
                const sql = readSql(path.join(full, f));
                return { name: `${dir}/${f}`, sql, checksum: sha256(sql) };
            });
    });

// ---------------------------------------------------------------- base de datos

if (!DB_DATABASE || !/^[A-Za-z0-9_]+$/.test(DB_DATABASE)) {
    fail('DB_DATABASE es obligatorio y solo admite letras, números y guion bajo.');
}

const connect = async (withDatabase = true) => {
    const connection = await mysql.createConnection({
        host: DB_HOST,
        port: Number(DB_PORT),
        user: DB_USER,
        password: DB_PASSWORD,
        // Misma collation que la base: los procedimientos la heredan de la conexión.
        charset: 'UTF8MB4_UNICODE_CI',
    });
    if (withDatabase) {
        await connection.query(
            `CREATE DATABASE IF NOT EXISTS \`${DB_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`
        );
        await connection.query(`USE \`${DB_DATABASE}\``);
        await ensureHistoryTables(connection);
    }
    return connection;
};

/** Tablas donde la base guarda su propio historial de cambios. */
const ensureHistoryTables = async (connection) => {
    await connection.query(`
        CREATE TABLE IF NOT EXISTS tbl_schema_version (
            version      INT(11)      NOT NULL PRIMARY KEY,
            description  VARCHAR(255) NOT NULL,
            file_name    VARCHAR(255) NOT NULL,
            checksum     CHAR(64)     NOT NULL,
            author       VARCHAR(255) NOT NULL COMMENT 'Quién escribió el cambio (encabezado del archivo)',
            applied_by   VARCHAR(255) NOT NULL COMMENT 'Usuario y equipo que lo ejecutó',
            db_user      VARCHAR(255) NOT NULL COMMENT 'Usuario de MariaDB con el que se ejecutó',
            applied_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
            execution_ms INT(11)      NOT NULL DEFAULT 0,
            baseline     TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1 = marcada como aplicada sin ejecutarse'
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`);
    await connection.query(`
        CREATE TABLE IF NOT EXISTS tbl_schema_repeatable (
            file_name  VARCHAR(255) NOT NULL PRIMARY KEY,
            checksum   CHAR(64)     NOT NULL,
            applied_by VARCHAR(255) NOT NULL,
            applied_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`);
};

const loadState = async (connection) => {
    const [applied] = await connection.query('SELECT * FROM tbl_schema_version ORDER BY version');
    const [repeatables] = await connection.query('SELECT * FROM tbl_schema_repeatable');
    return {
        applied: new Map(applied.map((row) => [row.version, row])),
        repeatables: new Map(repeatables.map((row) => [row.file_name, row])),
        current: applied.length ? applied[applied.length - 1].version : 0,
    };
};

/** Problemas que impiden migrar con seguridad. */
const checkIntegrity = (migrations, state) => {
    const problems = [];
    const files = new Map(migrations.map((m) => [m.version, m]));
    for (const [version, row] of state.applied) {
        const migration = files.get(version);
        if (!migration) {
            problems.push(`La versión ${pad(version)} (${row.file_name}) está aplicada pero su archivo ya no existe.`);
        } else if (migration.checksum !== row.checksum) {
            problems.push(`${migration.file} se modificó después de aplicarse. No edites migraciones aplicadas: crea una nueva.`);
        }
    }
    for (const migration of migrations) {
        if (migration.version < state.current && !state.applied.has(migration.version)) {
            problems.push(`${migration.file} es anterior a la versión actual (${pad(state.current)}) y nunca se aplicó. Renómbrala con una versión mayor.`);
        }
    }
    return problems;
};

const applyRepeatables = async (connection, state, all) => {
    const changed = listRepeatables().filter((r) => all || state.repeatables.get(r.name)?.checksum !== r.checksum);
    // Una vista puede depender de otra que se aplica despues (orden alfabetico):
    // si falla porque falta una tabla o vista (1146, 1356), se reintenta cuando las demas ya existen.
    const DEPENDENCY_ERRORS = new Set([1146, 1356]);
    let queue = changed;
    while (queue.length > 0) {
        const deferred = [];
        let lastError = null;
        for (const repeatable of queue) {
            try {
                await applyRepeatable(connection, repeatable);
            } catch (err) {
                if (!DEPENDENCY_ERRORS.has(err.errno)) throw err;
                deferred.push(repeatable);
                lastError = err;
            }
        }
        if (deferred.length === queue.length) throw lastError;
        queue = deferred;
    }
    return changed.length;
};
const applyRepeatable = async (connection, repeatable) => {
    for (const statement of splitStatements(repeatable.sql)) {
        await connection.query(statement);
    }
    await connection.query(
        `INSERT INTO tbl_schema_repeatable (file_name, checksum, applied_by) VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE checksum = VALUES(checksum), applied_by = VALUES(applied_by), applied_at = CURRENT_TIMESTAMP`,
        [repeatable.name, repeatable.checksum, executor()]
    );
    console.log(`  ↻  ${repeatable.name}`);
};
/** Usuario de la API con permisos mínimos: solo ejecuta procedimientos almacenados. */
const grantAppUser = async (connection) => {
    if (!DB_APP_USER || !DB_APP_PASSWORD) return;
    for (const host of ['localhost', '127.0.0.1', '::1']) {
        await connection.query('CREATE USER IF NOT EXISTS ?@? IDENTIFIED BY ?', [DB_APP_USER, host, DB_APP_PASSWORD]);
        await connection.query('ALTER USER ?@? IDENTIFIED BY ?', [DB_APP_USER, host, DB_APP_PASSWORD]);
        await connection.query(`GRANT EXECUTE ON \`${DB_DATABASE}\`.* TO ?@?`, [DB_APP_USER, host]);
    }
    await connection.query('FLUSH PRIVILEGES');
    console.log(`  ✔  Usuario ${DB_APP_USER} con permiso EXECUTE`);
};

/**
 * Mientras el administrador inicial no tenga contraseña, genera su enlace para definirla.
 * Sin force, no reemplaza un enlace vigente (lo invalidaría si ya se compartió).
 */
const printAdminLink = async (connection, force = false) => {
    const [rows] = await connection.query('SHOW TABLES LIKE ?', ['tbl_users']);
    if (rows.length === 0) return;
    const [pending] = await connection.query(
        `SELECT id, (setup_token_expires IS NOT NULL AND setup_token_expires > NOW()) AS has_valid_link
         FROM tbl_users WHERE email = ? AND password IS NULL AND id_status = 1`,
        [ADMIN_EMAIL]
    );
    if (pending.length === 0) {
        if (force) console.log(`\n  ${ADMIN_EMAIL} ya tiene contraseña. Si la olvidó, usa "¿Olvidaste tu contraseña?" en la web.`);
        return;
    }
    if (!force && Number(pending[0].has_valid_link) === 1) {
        console.log(`\n  El administrador ${ADMIN_EMAIL} tiene un enlace vigente para definir su contraseña.`);
        console.log('  Si lo perdiste, genera otro con: npm run admin-link');
        return;
    }
    const token = crypto.randomBytes(32).toString('base64url');
    await connection.query(
        'UPDATE tbl_users SET setup_token_hash = ?, setup_token_expires = DATE_ADD(NOW(), INTERVAL 48 HOUR) WHERE id = ?',
        [sha256(token), pending[0].id]
    );
    console.log(`\n  El administrador ${ADMIN_EMAIL} aún no tiene contraseña. Abre este enlace para definirla (vence en 48 horas):`);
    console.log(`  ${WEB_URL.replace(/\/$/, '')}/set-password/${token}`);
};

// ---------------------------------------------------------------- comandos

const status = async () => {
    const migrations = listMigrations();
    const connection = await connect();
    const state = await loadState(connection);
    const latest = migrations.at(-1)?.version ?? 0;

    console.log(`\n  Base de datos: ${DB_DATABASE} (${DB_HOST}:${DB_PORT})`);
    console.log(`  Versión actual: ${pad(state.current)}   ·   Última disponible: ${pad(latest)}\n`);

    for (const migration of migrations) {
        const row = state.applied.get(migration.version);
        if (row) {
            const flag = row.baseline ? ' (baseline)' : '';
            const edited = row.checksum !== migration.checksum ? '   ⚠ MODIFICADA DESPUÉS DE APLICARSE' : '';
            console.log(`  ✔  ${migration.file}`);
            console.log(`       autor: ${row.author} · aplicada ${formatDate(row.applied_at)} por ${row.applied_by}${flag}${edited}`);
        } else {
            console.log(`  ·  ${migration.file}   PENDIENTE   (autor: ${migration.meta.autor ?? 'sin autor'})`);
        }
    }

    const changed = listRepeatables().filter((r) => state.repeatables.get(r.name)?.checksum !== r.checksum);
    console.log(`\n  Vistas y procedimientos por aplicar: ${changed.length}`);
    changed.forEach((r) => console.log(`     ${r.name}`));

    const problems = checkIntegrity(migrations, state);
    problems.forEach((p) => console.log(`\n  ⚠  ${p}`));
    console.log('');
    await connection.end();
};

const migrate = async () => {
    const migrations = listMigrations();
    const latest = migrations.at(-1)?.version ?? 0;
    const toOption = option('to');
    const target = toOption === undefined ? latest : Number(toOption);
    if (!Number.isInteger(target) || target < 0) fail('--to debe ser un número de versión.');
    if (target > latest) fail(`La versión ${pad(target)} no existe. La última es ${pad(latest)}.`);

    const connection = await connect();
    const state = await loadState(connection);

    const problems = checkIntegrity(migrations, state);
    if (problems.length) {
        await connection.end();
        fail(problems.join('\n         '));
    }
    if (target < state.current) {
        await connection.end();
        fail(`La base ya está en la versión ${pad(state.current)}. Las migraciones no se deshacen: para revertir algo, crea una migración nueva.`);
    }

    const pending = migrations.filter((m) => m.version > state.current && m.version <= target);
    for (const migration of pending) {
        if (!migration.meta.autor || !migration.meta.descripcion) {
            await connection.end();
            fail(`${migration.file} necesita en su encabezado las líneas "-- autor:" y "-- descripcion:".`);
        }
    }

    console.log(`\n  Base de datos: ${DB_DATABASE}   ·   versión ${pad(state.current)} → ${pad(target)}\n`);
    if (pending.length === 0) console.log('  No hay migraciones pendientes.');

    const [[{ dbUser }]] = await connection.query('SELECT CURRENT_USER() AS dbUser');
    for (const migration of pending) {
        const statements = splitStatements(migration.sql);
        const started = Date.now();
        for (let i = 0; i < statements.length; i++) {
            try {
                await connection.query(statements[i]);
            } catch (err) {
                await connection.end();
                fail(
                    `${migration.file} falló en la sentencia ${i + 1} de ${statements.length}: ${err.message}\n` +
                    `         MariaDB no deshace los cambios de estructura (CREATE, ALTER): revisa qué sentencias\n` +
                    `         anteriores sí se aplicaron, corrige el archivo y vuelve a ejecutar.`
                );
            }
        }
        await connection.query(
            `INSERT INTO tbl_schema_version (version, description, file_name, checksum, author, applied_by, db_user, execution_ms)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [
                migration.version,
                migration.meta.descripcion.slice(0, 255),
                migration.file,
                migration.checksum,
                migration.meta.autor.slice(0, 255),
                executor(),
                dbUser,
                Date.now() - started,
            ]
        );
        console.log(`  ✔  ${migration.file}   (${Date.now() - started} ms)`);
    }

    // Vistas y procedimientos describen el estado de la última versión: con --to a una
    // versión anterior podrían depender de tablas que aún no existen.
    if (target === latest) {
        const reapplied = await applyRepeatables(connection, await loadState(connection), option('all') === true);
        if (reapplied === 0) console.log('  Vistas y procedimientos sin cambios.');
        await grantAppUser(connection);
        await printAdminLink(connection);
    } else {
        console.log(`  Vistas y procedimientos no se aplicaron: la base no está en la última versión (${pad(latest)}).`);
    }

    console.log('\n  Listo.\n');
    await connection.end();
};

const baseline = async () => {
    const version = Number(option('version'));
    const migrations = listMigrations();
    if (!Number.isInteger(version) || !migrations.some((m) => m.version === version)) {
        fail('Indica una versión existente: npm run baseline -- --version 2');
    }
    const connection = await connect();
    const state = await loadState(connection);
    if (state.applied.size > 0) {
        await connection.end();
        fail(`La base ya tiene historial (versión ${pad(state.current)}). El baseline solo se usa en bases sin historial.`);
    }
    const [[{ dbUser }]] = await connection.query('SELECT CURRENT_USER() AS dbUser');
    for (const migration of migrations.filter((m) => m.version <= version)) {
        await connection.query(
            `INSERT INTO tbl_schema_version (version, description, file_name, checksum, author, applied_by, db_user, baseline)
             VALUES (?, ?, ?, ?, ?, ?, ?, 1)`,
            [
                migration.version,
                (migration.meta.descripcion ?? migration.file).slice(0, 255),
                migration.file,
                migration.checksum,
                (migration.meta.autor ?? 'desconocido').slice(0, 255),
                executor(),
                dbUser,
            ]
        );
        console.log(`  ✔  ${migration.file}   marcada como aplicada (sin ejecutarse)`);
    }
    console.log(`\n  La base ${DB_DATABASE} quedó en la versión ${pad(version)}. Ejecuta "npm run migrate" para aplicar lo que falte.\n`);
    await connection.end();
};

const createMigration = () => {
    const description = args.slice(1).filter((a) => !a.startsWith('--')).join(' ').trim();
    if (!description) fail('Escribe una descripción: npm run new -- "agregar tabla de productos"');

    const slug = description
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, '_')
        .replace(/^_|_$/g, '')
        .slice(0, 60);
    const next = (listMigrations().at(-1)?.version ?? 0) + 1;
    const file = path.join(MIGRATIONS_DIR, `V${pad(next)}__${slug}.sql`);
    const today = new Date().toISOString().slice(0, 10);

    fs.mkdirSync(MIGRATIONS_DIR, { recursive: true });
    fs.writeFileSync(
        file,
        `-- autor: ${gitAuthor()}\n-- fecha: ${today}\n-- descripcion: ${description}\n\n-- Escribe aquí los cambios (CREATE TABLE, ALTER TABLE, INSERT...).\n-- Recuerda: una vez aplicada, esta migración no se edita.\n\n`,
        'utf8'
    );
    console.log(`\n  Creada: ${relative(file)}\n  Después ejecuta: npm run changelog\n`);
};

const changelog = () => {
    const migrations = listMigrations();
    const lines = [
        '# Changelog de la base de datos',
        '',
        'Generado con `npm run changelog` a partir del encabezado de cada migración. No lo edites a mano.',
        '',
        'Cada versión corresponde a un archivo de `migrations/`. Para ver qué versión tiene una base y quién',
        'aplicó cada cambio en ella, ejecuta `npm run status` (lo lee de la tabla `tbl_schema_version`).',
        '',
    ];
    for (const migration of [...migrations].reverse()) {
        lines.push(`## V${pad(migration.version)} · ${migration.meta.fecha ?? 'sin fecha'} · ${migration.meta.autor ?? 'sin autor'}`);
        lines.push('');
        lines.push(migration.meta.descripcion ?? '_Sin descripción._');
        lines.push('');
        lines.push(`Archivo: \`migrations/${migration.file}\``);
        lines.push('');
    }
    fs.writeFileSync(path.join(root, 'CHANGELOG.md'), lines.join('\n'), 'utf8');
    console.log(`\n  CHANGELOG.md actualizado (${migrations.length} versiones).\n`);
};

const reset = async () => {
    if (NODE_ENV === 'production') fail('reset no se permite con NODE_ENV=production.');
    if (option('yes') !== true) fail(`Esto borra la base ${DB_DATABASE} y todos sus datos. Confirma con: npm run reset -- --yes`);
    const connection = await connect(false);
    await connection.query(`DROP DATABASE IF EXISTS \`${DB_DATABASE}\``);
    await connection.end();
    console.log(`\n  Base ${DB_DATABASE} eliminada.`);
    await migrate();
};

const adminLink = async () => {
    const connection = await connect();
    await printAdminLink(connection, true);
    console.log('');
    await connection.end();
};

const commands = { status, migrate, baseline, new: createMigration, changelog, reset, 'admin-link': adminLink };
if (!commands[command]) fail(`Comando desconocido "${command}". Usa: ${Object.keys(commands).join(', ')}.`);

try {
    await commands[command]();
} catch (err) {
    fail(err.message);
}
