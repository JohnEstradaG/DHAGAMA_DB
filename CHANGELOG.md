# Changelog de la base de datos

Generado con `npm run changelog` a partir del encabezado de cada migración. No lo edites a mano.

Cada versión corresponde a un archivo de `migrations/`. Para ver qué versión tiene una base y quién
aplicó cada cambio en ella, ejecuta `npm run status` (lo lee de la tabla `tbl_schema_version`).

## V007 · 2026-11-27 · Jonathan Estrada

Ajustes pedidos tras revisar el sistema anterior: faltaban los tipos de unidad

Archivo: `migrations/V007__ajustes_unidades.sql`

## V006 · 2026-11-27 · Jonathan Estrada

Pagos de nómina a operadores y propietarios, con el detalle de los viajes que cubre cada pago.

Archivo: `migrations/V006__nominas.sql`

## V005 · 2026-11-27 · Jonathan Estrada

Facturas y abonos. El monto y el saldo se calculan en la vista v_bills a partir de los viajes y los abonos.

Archivo: `migrations/V005__facturas.sql`

## V004 · 2026-11-27 · Jonathan Estrada

Viajes y gastos de viaje, con montos de IVA y retención guardados al momento de la captura.

Archivo: `migrations/V004__viajes.sql`

## V003 · 2026-11-27 · Jonathan Estrada

Catálogos: clientes, destinos, propietarios, operadores, tipos de unidad, unidades, tarifas, tipos de gasto y parámetros.

Archivo: `migrations/V003__catalogos.sql`

## V002 · 2026-11-27 · Jonathan Estrada

Datos iniciales: estados, roles (Administrador, Coordinador y Auxiliar) y el administrador inicial sin contraseña.

Archivo: `migrations/V002__datos_iniciales.sql`

## V001 · 2026-11-27 · Jonathan Estrada

Esquema inicial de autenticación: estados, roles, usuarios, sesiones y bitácora de accesos.

Archivo: `migrations/V001__autenticacion.sql`
