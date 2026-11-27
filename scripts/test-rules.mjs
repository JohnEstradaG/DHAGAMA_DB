// Prueba las reglas de negocio contra una base temporal (dhagama_test), que se crea y se borra sola.
//   npm test
// Usa las credenciales de .env (DB_USER debe poder crear bases).
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';
import mysql from 'mysql2/promise';

dotenv.config({ quiet: true });
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const TEST_DB = 'dhagama_test';
const { DB_HOST = 'localhost', DB_PORT = '3306', DB_USER = 'root', DB_PASSWORD = '' } = process.env;

// ---------------------------------------------------------------- base de pruebas
console.log(`\n  Creando ${TEST_DB} con las migraciones...`);
execFileSync(process.execPath, [path.join(root, 'scripts', 'migrate.mjs'), 'reset', '--yes'], {
    cwd: root,
    env: { ...process.env, DB_DATABASE: TEST_DB, DB_APP_USER: '', DB_APP_PASSWORD: '', NODE_ENV: 'test' },
    stdio: 'ignore',
});

const db = await mysql.createConnection({
    host: DB_HOST, port: Number(DB_PORT), user: DB_USER, password: DB_PASSWORD, database: TEST_DB,
    charset: 'UTF8MB4_UNICODE_CI', dateStrings: true, decimalNumbers: true,
});

// ---------------------------------------------------------------- utilidades
let passed = 0;
const failures = [];
const check = (name, actual, expected) => {
    const ok = JSON.stringify(actual) === JSON.stringify(expected);
    if (ok) passed++;
    else failures.push(`${name}\n        esperado: ${JSON.stringify(expected)}\n        obtenido: ${JSON.stringify(actual)}`);
};
/** Ejecuta un procedimiento y devuelve las filas del primer resultado. */
const call = async (name, ...args) => {
    const [result] = await db.query(`CALL ${name}(${args.map(() => '?').join(', ')})`, args);
    return Array.isArray(result) && Array.isArray(result[0]) ? result[0] : result;
};
const id = async (name, ...args) => Number((await call(name, ...args))[0].id);
/** El procedimiento debe fallar con un mensaje que contenga el texto indicado. */
const rejects = async (name, text, fn) => {
    try {
        await fn();
        failures.push(`${name}\n        debía fallar con "${text}" pero se ejecutó`);
    } catch (err) {
        if (String(err.message).includes(text)) passed++;
        else failures.push(`${name}\n        debía fallar con "${text}"\n        obtenido: ${err.message}`);
    }
};
const one = async (sql, params = []) => (await db.query(sql, params))[0][0];

try {
    // ------------------------------------------------------------ catálogos
    const clientA = await id('stp_C_client', 'Cliente A', 'Contacto A', '5551111111', 30);
    const clientB = await id('stp_C_client', 'Cliente B', 'Contacto B', '5552222222', 15);
    const delivery = await id('stp_C_destination', 'Entrega Norte', 'Calle 1', 'delivery');
    const load = await id('stp_C_destination', 'Carga Sur', 'Calle 2', 'load');
    const ownerA = await id('stp_C_owner', 'Propietario A', '5553333333', 10, 'third');
    const ownerB = await id('stp_C_owner', 'Propietario B', '5554444444', 20, 'external');
    const opA = await id('stp_C_operator', 'Juan', 'Perez', 'Lopez', 'juan@example.com', 'LIC1', '5555555555', null);
    const opB = await id('stp_C_operator', 'Luis', null, 'Gomez', null, 'LIC2', null, null);
    const unitA = await id('stp_C_unit', 'AAA-111', 'Kenworth', 'T800', '30t', 'Blanco', 2020, null, 1, ownerA);
    const unitB = await id('stp_C_unit', 'BBB-222', 'Freightliner', 'Cascadia', '20t', 'Rojo', 2019, null, 2, ownerB);
    const rateA = await id('stp_C_rate', 'Norte Trailer', clientA, delivery, 1, 10000, 1200);
    const rateB = await id('stp_C_rate', 'Norte Torton', clientB, delivery, 2, 5000, 700);

    await rejects('placas únicas', 'Duplicate', () => call('stp_C_unit', 'AAA-111', null, null, null, null, null, null, 1, ownerA));
    check('lista de unidades filtrada por propietario', (await call('stp_GC_units', '', 0, ownerA)).map((u) => u.plates), ['AAA-111']);

    // ------------------------------------------------------------ viajes: cálculo
    const t1 = await id('stp_C_travel', 'local', rateA, unitA, load, opA, '2026-01-05', '2026-01-08', 1, null);
    let t = (await call('stp_PC_travel', t1))[0];
    check('viaje: IVA 16 %', t.trip_iva, 1600);
    check('viaje: retención 4 %', t.trip_retention, 400);
    check('viaje: total = monto + IVA - retención', t.trip_total, 11200);
    check('viaje: cliente y destino salen de la tarifa', [t.id_client, t.id_delivery_destination, t.id_owner], [clientA, delivery, ownerA]);
    check('viaje: estado Capturado', t.id_travel_status, 1);

    await rejects('fechas', 'anterior', () => call('stp_C_travel', 'local', rateA, unitA, load, opA, '2026-01-09', '2026-01-08', 1, null));
    await rejects('tipo de viaje', 'local o foráneo', () => call('stp_C_travel', 'otro', rateA, unitA, load, opA, '2026-01-05', '2026-01-08', 1, null));
    await rejects('destino de carga', 'destino de carga', () => call('stp_C_travel', 'local', rateA, unitA, delivery, opA, '2026-01-05', '2026-01-08', 1, null));

    // ------------------------------------------------------------ gastos
    await call('stp_C_travel_expense', t1, 3, 500, null, null); // Casetas
    await rejects('Extras exige comentario', 'comentario es obligatorio', () => call('stp_C_travel_expense', t1, 4, 1000, '', null));
    await call('stp_C_travel_expense', t1, 4, 1000, 'Maniobra extra', null); // Extras
    const expenses = await call('stp_GC_travel_expenses', t1);
    check('gasto Casetas: IVA 16 %, sin retención, comentario N/A', [expenses[0].iva_amount, expenses[0].retention_amount, expenses[0].comment], [80, 0, 'N/A']);
    check('gasto Extras: IVA 16 % y retención 4 %', [expenses[1].iva_amount, expenses[1].retention_amount], [160, 40]);
    t = (await call('stp_PC_travel', t1))[0];
    check('total del viaje con gastos (11200 + 580 + 1120)', t.total, 12900);
    check('IVA acumulado (viaje + gastos)', t.iva, 1840);
    check('retención acumulada (viaje + gastos)', t.retention, 440);

    // ------------------------------------------------------------ nómina calculada
    check('pago al operador local = pago por viaje de la tarifa', t.driver_pay, 1200);
    check('pago al propietario local = monto - comisión + gastos', t.owner_pay, 10500);

    const tForeign = await id('stp_C_travel', 'foreign', rateA, unitA, load, opA, '2026-01-10', '2026-01-12', 1, null);
    const tf = (await call('stp_PC_travel', tForeign))[0];
    check('pago al operador foráneo = 15 % del monto', tf.driver_pay, 1500);
    check('pago al propietario foráneo = monto - 650', tf.owner_pay, 9350);

    // ------------------------------------------------------------ foliar y editar
    await rejects('folio obligatorio', 'folio es obligatorio', () => call('stp_U_travel_folio', t1, ' '));
    await call('stp_U_travel_folio', t1, 'F-100');
    check('foliar: estado Foliado', (await call('stp_PC_travel', t1))[0].id_travel_status, 2);
    await rejects('no se foliar dos veces', 'Solo se puede foliar', () => call('stp_U_travel_folio', t1, 'F-101'));
    await rejects('no se edita un viaje foliado', 'Solo se puede editar', () => call('stp_U_travel', t1, 'local', rateA, unitA, load, opA, '2026-01-05', '2026-01-08', 1));
    await rejects('no se elimina un viaje foliado', 'Solo se puede eliminar', () => call('stp_D_travel', t1));

    // ------------------------------------------------------------ facturas
    const bill = await id('stp_C_bill', 'FAC-1', 'billable', clientA, '2026-01-10', '2026-01-12', 'S2', null);
    let b = (await call('stp_PC_bill', bill))[0];
    check('factura: fecha de pago = fecha + días de crédito (30)', b.payment_date, '2026-02-09');
    check('factura: estado Creada', b.id_status, 1);

    const tOther = await id('stp_C_travel', 'local', rateB, unitB, load, opB, '2026-01-05', '2026-01-06', 1, null);
    await call('stp_U_travel_folio', tOther, 'F-200');
    await rejects('viaje de otro cliente', 'otro cliente', () => call('stp_U_bill_add_travel', bill, tOther));
    await rejects('viaje sin foliar', 'foliados', () => call('stp_U_bill_add_travel', bill, tForeign));

    await call('stp_U_bill_add_travel', bill, t1);
    check('viaje en factura Facturable pasa a Facturado (3)', (await call('stp_PC_travel', t1))[0].id_travel_status, 3);
    b = (await call('stp_PC_bill', bill))[0];
    check('factura: total = suma de viajes', [b.total, b.balance, b.travels_count], [12900, 12900, 1]);

    await rejects('abono mayor al saldo', 'mayor al saldo', () => call('stp_C_bill_payment', bill, 13000, null));
    await rejects('abono cero', 'mayor a 0', () => call('stp_C_bill_payment', bill, 0, null));
    await call('stp_C_bill_payment', bill, 5000, null);
    b = (await call('stp_PC_bill', bill))[0];
    check('abono resta del saldo', [b.paid, b.balance, b.id_status], [5000, 7900, 1]);
    await rejects('no se quita un viaje si el total queda bajo lo abonado', 'menor a lo ya abonado', () => call('stp_U_bill_remove_travel', t1));
    await rejects('no se cancela con abonos', 'abonos', () => call('stp_U_bill_cancel', bill, null));

    await call('stp_U_bill_mark_due', bill);
    b = (await call('stp_PC_bill', bill))[0];
    check('factura marcada: Por vencer (2) o Vencida (3) según la fecha de pago', b.id_status, 3);
    await rejects('no se agregan viajes después de marcar', 'estado Creada', () => call('stp_U_bill_add_travel', bill, tOther));

    await call('stp_C_bill_payment', bill, 7900, null);
    b = (await call('stp_PC_bill', bill))[0];
    check('saldo 0: factura Pagada (4)', [b.balance, b.id_status], [0, 4]);

    // factura sin abonos: cancelar libera viajes; "No se factura" manda viajes a estado 4
    const bill2 = await id('stp_C_bill', 'FAC-2', 'non_billable', clientB, '2026-01-10', null, null, null);
    await call('stp_U_bill_add_travel', bill2, tOther);
    check('viaje en factura No se factura pasa a estado 4', (await call('stp_PC_travel', tOther))[0].id_travel_status, 4);
    await call('stp_U_bill_cancel', bill2, null);
    const cancelled = (await call('stp_PC_bill', bill2))[0];
    check('cancelar: factura Cancelada, total 0', [cancelled.id_status, cancelled.total], [5, 0]);
    const released = (await call('stp_PC_travel', tOther))[0];
    check('cancelar: viaje vuelve a Foliado y sin factura', [released.id_travel_status, released.id_bill], [2, null]);
    await rejects('no se abona a una factura cancelada', 'cancelada', () => call('stp_C_bill_payment', bill2, 1, null));

    // quitar un viaje sin abonos devuelve la factura a su total anterior
    const bill3 = await id('stp_C_bill', 'FAC-3', 'billable', clientB, '2026-03-01', null, null, null);
    await call('stp_U_bill_add_travel', bill3, tOther);
    await call('stp_U_bill_remove_travel', tOther);
    check('quitar viaje: factura queda en 0', (await call('stp_PC_bill', bill3))[0].total, 0);

    // reporte de clientes: solo facturas Por vencer o Vencidas
    const bill4 = await id('stp_C_bill', 'FAC-4', 'billable', clientB, '2026-03-01', null, null, null);
    await call('stp_U_bill_add_travel', bill4, tOther);
    check('reporte de clientes: una factura Creada no cuenta', (await call('stp_GC_report_clients_balance')).length, 0);
    await call('stp_U_bill_mark_due', bill4);
    const owed = await call('stp_GC_report_clients_balance');
    check('reporte de clientes: factura Por vencer cuenta', [owed.length, owed[0].client_name, owed[0].balance], [1, 'Cliente B', 5600]);

    // ------------------------------------------------------------ nómina
    // t1 (opA, ownerA, local), tForeign (opA, ownerA, sin foliar), tOther (opB, ownerB, local, facturado)
    const pending = await call('stp_GC_payroll_pending', 'driver');
    check('nómina operadores: solo cuentan viajes foliados o facturados',
        pending.map((p) => [p.person_name, p.travels_count, p.amount]), [['Juan Perez Lopez', 1, 1200], ['Luis Gomez', 1, 700]]);

    await rejects('monto distinto al pendiente', 'igual al total pendiente', () => call('stp_C_payroll_payment', 'driver', opA, 999, null));
    await rejects('persona sin viajes pendientes', 'No hay viajes pendientes', () => call('stp_C_payroll_payment', 'driver', 999999, 100, null));
    const payment = await id('stp_C_payroll_payment', 'driver', opA, 1200, null);
    check('el pago marca solo los viajes de ese operador',
        [(await call('stp_PC_travel', t1))[0].driver_paid, (await call('stp_PC_travel', tOther))[0].driver_paid], [1, 0]);
    check('el pago guarda el detalle por viaje', (await call('stp_GC_payroll_payment_travels', payment)).map((r) => r.paid_amount), [1200]);
    await rejects('no se paga dos veces', 'No hay viajes pendientes', () => call('stp_C_payroll_payment', 'driver', opA, 1200, null));
    check('nómina operadores: queda pendiente solo el otro operador',
        (await call('stp_GC_payroll_pending', 'driver')).map((p) => p.person_name), ['Luis Gomez']);

    const ownerPending = await call('stp_GC_payroll_pending', 'owner');
    check('nómina propietarios: monto por propietario',
        ownerPending.map((p) => [p.person_name, p.amount]), [['Propietario A', 10500], ['Propietario B', 4000]]);
    await call('stp_C_payroll_payment', 'owner', ownerA, 10500, null);
    check('pagar a un propietario no toca al otro', (await call('stp_GC_payroll_pending', 'owner')).map((p) => p.person_name), ['Propietario B']);
    await rejects('no se agregan gastos a un viaje ya pagado al propietario', 'ya se pagó al propietario', () => call('stp_C_travel_expense', t1, 3, 100, null, null));

    check('reporte de pagos: filtro por tipo y persona', (await call('stp_GC_payroll_payments_by_page', 0, 50, 'driver', opA, null, null)).length, 1);
    check('reporte de pagos: total', (await call('stp_GC_payroll_payments_count', '', 0, null, null))[0].sum_amount, 11700);

    // ------------------------------------------------------------ parámetros y catálogos
    await call('stp_U_setting', 'owner_foreign_deduction', 700);
    check('parámetro cambiado afecta el cálculo de viajes no pagados', (await call('stp_PC_travel', tForeign))[0].owner_pay, 9300);
    await rejects('tasa mayor a 1', 'fracción', () => call('stp_U_setting', 'iva_rate', 16));
    await call('stp_U_client_status', clientA, 3);
    check('cliente eliminado no aparece en la lista', (await call('stp_GC_clients', '', 0)).map((c) => c.name), ['Cliente B']);

    // ------------------------------------------------------------ paginación
    check('viajes paginados y filtrados por cliente', (await call('stp_GC_travels_by_page', 0, 10, '', 0, clientB, 0, 0, 0, 0, null, null)).length, 1);
    check('conteo de viajes', (await call('stp_GC_travels_count', '', 0, 0, 0, 0, 0, 0, null, null))[0].total, 3);

    const [[row]] = await db.query('SELECT COUNT(*) AS n FROM tbl_users');
    check('administrador inicial sembrado', row.n, 1);
} finally {
    await db.end();
    const admin = await mysql.createConnection({ host: DB_HOST, port: Number(DB_PORT), user: DB_USER, password: DB_PASSWORD });
    await admin.query(`DROP DATABASE IF EXISTS \`${TEST_DB}\``);
    await admin.end();
}

console.log(`\n  ${passed} comprobaciones correctas, ${failures.length} con error.\n`);
if (failures.length) {
    failures.forEach((f) => console.log(`  ✘ ${f}\n`));
    process.exit(1);
}
