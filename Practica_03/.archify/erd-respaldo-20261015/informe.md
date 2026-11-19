# Informe técnico EER — `db_test_7b`

Archivo fuente: `Respaldos\respaldo 15-10.sql` (3,802,787 bytes, 974 líneas).
Fecha de ejecución: 2026-10-15. Fuente única: respaldo SQL completo.
Motor/versión: MySQL Community Server 8.0.42; tablas InnoDB. Juego de caracteres/collation por tabla: consta en las definiciones `CREATE TABLE` del catálogo JSON.

## Resumen

- Tablas: 8; columnas: 53; claves primarias: 8; claves foráneas: 7; índices/keys declarados: 18.
- Relaciones confirmadas por FK: 7; relaciones inferidas añadidas: 0.
- Vistas: `vw_total_products_by_category`, `vw_trazabilidad_categorias`, `vw_trazabilidad_categorizacion_productos`, `vw_trazabilidad_productos`, `vw_trazabilidad_usuarios`. Sin procedimientos, funciones, triggers ni secuencias detectados. No se encontraron CHECK.
- No hay sentencias de modificación de los datos (UPDATE/DELETE/TRUNCATE) fuera de la carga INSERT; se recrean objetos con DROP/CREATE. El archivo usa `FOREIGN_KEY_CHECKS=0` durante la carga.
- Total sumado de filas incluidas en INSERT: 19,238. Es una suma homogénea de filas del respaldo; no certifica el estado de una instancia restaurada ni conteos actuales posteriores.
- El total de vistas indicado cubre objetos de aplicación; las referencias internas `mysql.role_edges` en dos vistas no son tablas de este respaldo ni se representan como entidad.

## Inventario de entidades

| ID | Tabla | Columnas | PK | FK salientes | FK entrantes | Filas INSERT | Estado |
|---|---|---:|---:|---:|---:|---:|---|
| E001 | `tb_carts` | 5 | 1 | 1 | 0 | 0 | Verificado en respaldo |
| E002 | `tb_logs` | 7 | 1 | 0 | 0 | 9,625 | Verificado en respaldo |
| E003 | `tb_products` | 9 | 1 | 0 | 3 | 5,008 | Verificado en respaldo |
| E004 | `tb_users` | 8 | 1 | 0 | 3 | 11 | Verificado en respaldo |
| E005 | `tbc_categories` | 7 | 1 | 0 | 1 | 100 | Verificado en respaldo |
| E006 | `tbd_products_categories` | 5 | 2 | 2 | 0 | 4,494 | Verificado en respaldo |
| E007 | `tbd_products_users_providers` | 7 | 2 | 2 | 0 | 0 | Verificado en respaldo |
| E008 | `tbd_users_wishlist_products` | 5 | 2 | 2 | 0 | 0 | Verificado en respaldo |

## Relaciones declaradas

| ID | Origen | Columna(s) | Destino | Columna(s) | Unicidad de FK | Opcional | Regla referencial |
|---|---|---|---|---|---|---|---|
| R-001 | `tb_carts` | user_ID | `tb_users` | ID | Única (1:1 potencial) | No | RESTRICT (MySQL default) |
| R-002 | `tbd_products_categories` | categories_ID | `tbc_categories` | ID | No única (N:1) | No | ON DELETE CASCADE ON UPDATE CASCADE |
| R-003 | `tbd_products_categories` | product_ID | `tb_products` | ID | No única (N:1) | No | ON DELETE CASCADE ON UPDATE CASCADE |
| R-004 | `tbd_products_users_providers` | product_ID | `tb_products` | ID | No única (N:1) | No | RESTRICT (MySQL default) |
| R-005 | `tbd_products_users_providers` | user_ID | `tb_users` | ID | No única (N:1) | No | RESTRICT (MySQL default) |
| R-006 | `tbd_users_wishlist_products` | product_ID | `tb_products` | ID | No única (N:1) | No | RESTRICT (MySQL default) |
| R-007 | `tbd_users_wishlist_products` | user_ID | `tb_users` | ID | No única (N:1) | No | RESTRICT (MySQL default) |

## Columnas y claves

El archivo `catalog.json` conserva el orden ordinal, definición original, tipo, nulabilidad, default, AUTO_INCREMENT, comentario, roles de clave, referencias, índices compuestos, motores y reglas FK para cada tabla. Los tipos y marcas de clave aparecen también en las entidades del diagrama.

### E001 — `tb_carts` (0 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | — | pk | — |
| 2 | `user_ID` | `int NOT NULL` | No | — | uk, fk | tb_users.ID |
| 3 | `status` | `bit(1) DEFAULT b'1'` | Sí | `b'1'` | — | — |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 5 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí | `NULL` | — | — |
Índices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_cart_user` (`user_ID`)`.

### E002 — `tb_logs` (9,625 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int NOT NULL AUTO_INCREMENT` | No | — | pk | — |
| 2 | `table_name` | `varchar(80) NOT NULL` | No | — | uk | — |
| 3 | `table_operation` | `enum('Create','Read','Update','Delete') DEFAULT NULL` | Sí | `NULL` | uk | — |
| 4 | `db_user` | `varchar(80) NOT NULL` | No | — | — | — |
| 5 | `operation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 6 | `operation_description` | `text NOT NULL` | No | — | — | — |
| 7 | `operation_status` | `bit(1) DEFAULT b'1'` | Sí | `b'1'` | — | — |
Índices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_logs_tabla_operacion` (`table_name`,`table_operation`)`.

### E003 — `tb_products` (5,008 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | — | pk | — |
| 2 | `SKU` | `varchar(50) NOT NULL` | No | — | uk | — |
| 3 | `name` | `varchar(250) NOT NULL` | No | — | — | — |
| 4 | `description` | `text` | Sí | — | — | — |
| 5 | `current_price` | `decimal(10,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | — | — |
| 6 | `current_stock` | `int unsigned NOT NULL DEFAULT '0'` | No | `'0'` | — | — |
| 7 | `status` | `bit(1) DEFAULT b'1'` | Sí | `b'1'` | — | — |
| 8 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 9 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
Índices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `SKU` (`SKU`)`.

### E004 — `tb_users` (11 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int NOT NULL AUTO_INCREMENT` | No | — | pk | — |
| 2 | `email` | `varchar(100) NOT NULL` | No | — | uk | — |
| 3 | `nick` | `varchar(50) NOT NULL` | No | — | uk | — |
| 4 | `password` | `varchar(255) NOT NULL` | No | — | — | — |
| 5 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 6 | `last_update` | `datetime DEFAULT NULL` | Sí | `NULL` | — | — |
| 7 | `last_login` | `datetime DEFAULT NULL` | Sí | `NULL` | — | — |
| 8 | `status` | `bit(1) DEFAULT b'1'` | Sí | `b'1'` | — | — |
Índices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `email` (`email`)`; `UNIQUE KEY `nick` (`nick`)`.

### E005 — `tbc_categories` (100 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | — | pk | — |
| 2 | `name` | `varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL` | No | — | uk | — |
| 3 | `description` | `text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci` | Sí | — | — | — |
| 4 | `sup_id_category` | `int unsigned DEFAULT NULL` | Sí | `NULL` | — | — |
| 5 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | — | — |
| 6 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 7 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí | `NULL` | — | — |
Índices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `name_UNIQUE` (`name`)`.

### E006 — `tbd_products_categories` (4,494 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `product_ID` | `int unsigned NOT NULL` | No | — | pk, uk, fk | tb_products.ID |
| 2 | `categories_ID` | `int unsigned NOT NULL` | No | — | pk, uk, fk | tbc_categories.ID |
| 3 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | — | — |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 5 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
Índices/keys: `PRIMARY KEY (`product_ID`,`categories_ID`)`; `KEY `fk_tbd_pc_category` (`categories_ID`)`; `KEY `idx_pc_producto_categoria` (`product_ID`,`categories_ID`)`.

### E007 — `tbd_products_users_providers` (0 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `user_ID` | `int NOT NULL` | No | — | pk, fk | tb_users.ID |
| 2 | `product_ID` | `int unsigned NOT NULL` | No | — | pk, uk, fk | tb_products.ID |
| 3 | `type_ownership` | `enum('Owner','Reseller','Distributor') DEFAULT NULL` | Sí | `NULL` | — | — |
| 4 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | — | — |
| 5 | `available_date` | `datetime NOT NULL` | No | — | — | — |
| 6 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 7 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
Índices/keys: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products2` (`product_ID`)`.

### E008 — `tbd_users_wishlist_products` (0 filas en el respaldo)

| # | Columna | Definición original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `user_ID` | `int NOT NULL` | No | — | pk, fk | tb_users.ID |
| 2 | `product_ID` | `int unsigned NOT NULL` | No | — | pk, uk, fk | tb_products.ID |
| 3 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | — | — |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | — | — |
| 5 | `last_update` | `datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP` | No | — | — | — |
Índices/keys: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products3` (`product_ID`)`.

## Limitaciones y validación

Los conteos son exactos como número de tuplas literales de `INSERT` identificadas por tabla en este respaldo. No se consultó una instancia restaurada, por lo que el estado actual en servidor, la integridad de valores FK y las filas huérfanas no se verificaron. Las relaciones y cardinalidades del diagrama provienen de las restricciones FK; para una FK no única, varios registros de origen pueden apuntar al mismo destino. La obligatoriedad en origen deriva de `NOT NULL`. No se añadieron relaciones inferidas.

Archify validó la especificación, la entrega y el navegador automáticamente. No se realizó revisión perceptual; sus diagnósticos señalan desvíos largos en R-001, R-005 y R-007.
