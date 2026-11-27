# DHAGAMA_DB

Base de datos de **Dhagama Transportes** (MariaDB): migraciones versionadas, vistas y procedimientos almacenados.
La API solo ejecuta procedimientos con el usuario `dhagama_app` (permiso EXECUTE).

Estructura y herramienta de migración tomadas de `king_moon_db`.

## Requisitos

- MariaDB 10.6 o más nuevo
- Node.js 20 o más nuevo

## Instalación

```bash
npm install
cp .env.example .env   # y llena las contraseñas
npm run migrate        # crea la base, aplica migraciones, vistas y procedimientos, y el usuario de la API
npm run admin-link     # enlace para que el administrador defina su contraseña
```

## Scripts

| Script | Qué hace |
|---|---|
| `npm run status` | Versión actual y quién aplicó cada migración |
| `npm run migrate` | Aplica las migraciones pendientes y los procedimientos que cambiaron (`-- --to N` para llegar a una versión) |
| `npm run new -- "descripcion"` | Crea la siguiente migración `migrations/V###__descripcion.sql` |
| `npm run changelog` | Regenera `CHANGELOG.md` |
| `npm run baseline -- --version N` | Marca una base existente como versión N sin ejecutar nada |
| `npm run reset -- --yes` | Borra y vuelve a crear la base (**solo desarrollo**) |
| `npm run admin-link` | Enlace de acceso para el administrador |
| `npm test` | Prueba las reglas de negocio en una base temporal `dhagama_test` (se crea y se borra sola) |

## Estructura

- `migrations/`: cambios de esquema versionados (`V###__descripcion.sql`, con encabezado `autor`, `fecha`, `descripcion`). Nunca se editan una vez aplicados.
- `views/` y `stored-procedures/`: se vuelven a aplicar cuando cambia su contenido. Si una vista depende de otra, el migrador la reintenta.
- `CHANGELOG.md`: generado; no se edita a mano.
- Tablas de control: `tbl_schema_version` y `tbl_schema_repeatable`.

Prefijos de procedimientos: `stp_C_` crear, `stp_U_` actualizar, `stp_D_` eliminar, `stp_GC_` lista, `stp_PC_` detalle de un registro.

## Modelo

| Área | Tablas |
|---|---|
| Acceso | `tbl_users`, `tbl_roles`, `tbl_sessions`, `tbl_login_log` |
| Catálogos | `tbl_clients`, `tbl_destinations`, `tbl_owners`, `tbl_operators`, `tbl_units`, `tbl_unit_types`, `tbl_rates`, `tbl_expense_types` |
| Parámetros | `tbl_settings`: IVA, retención, % de pago al operador foráneo y descuento al propietario foráneo |
| Viajes | `tbl_travels`, `tbl_travel_expenses`, `tbl_travel_status` |
| Facturas | `tbl_bills`, `tbl_bill_payments`, `tbl_bill_status` |
| Nómina | `tbl_payroll_payments`, `tbl_payroll_payment_travels` |

Vistas con los cálculos: `v_travels` (totales y pagos de nómina), `v_bills` (monto, abonos, saldo y estado), `v_payroll_payments`, `v_units`, `v_rates`, `v_users`.

## Reglas de negocio

Están en `DHAGAMA_API/docs/reglas-de-negocio.md`. Las reglas con cifras se verifican con `npm test`.

Estados de viaje: 1 Capturado, 2 Foliado, 3 Facturado, 4 No se factura.
Estados de factura: 1 Creada, 2 Por vencer, 3 Vencida, 4 Pagada, 5 Cancelada. Vencida y Pagada se calculan en `v_bills`.

Los estados cambiaron respecto a Firestore: viaje 0 pasa a 1, y las facturas 0 a 4 pasan a 1 a 5.
