# Informe tÃ©cnico EER â€” `db_test_7b`

Archivo fuente: `Respaldos\Pratcica_3_finish.sql` (30,444,377 bytes, 4,524 lÃ­neas).
Fecha de ejecuciÃ³n: 2026-10-15. Fuente Ãºnica: respaldo SQL completo.
Motor/versiÃ³n: MySQL Community Server 8.0.42; tablas InnoDB. Juego de caracteres/collation por tabla: consta en las definiciones `CREATE TABLE` del catÃ¡logo JSON.

## Resumen

- Tablas: 26; columnas: 202; claves primarias: 26; claves forÃ¡neas: 34; Ã­ndices/keys declarados: 71.
- Relaciones confirmadas por FK: 7; relaciones inferidas aÃ±adidas: 0.
- Vistas: `vw_total_products_by_category`, `vw_trazabilidad_address_components`, `vw_trazabilidad_cancellation_items`, `vw_trazabilidad_cart_items`, `vw_trazabilidad_carts`, `vw_trazabilidad_categorias`, `vw_trazabilidad_categorizacion_productos`, `vw_trazabilidad_order_cancellations`, `vw_trazabilidad_order_items`, `vw_trazabilidad_orders`, `vw_trazabilidad_payment_methods`, `vw_trazabilidad_payment_methods_types`, `vw_trazabilidad_payment_transaction`, `vw_trazabilidad_payments`, `vw_trazabilidad_people`, `vw_trazabilidad_productos`, `vw_trazabilidad_products_users_providers`, `vw_trazabilidad_refunds`, `vw_trazabilidad_return_items`, `vw_trazabilidad_returns`, `vw_trazabilidad_shipments`, `vw_trazabilidad_user_addresses`, `vw_trazabilidad_user_payment_methods`, `vw_trazabilidad_users_wishlist_products`, `vw_trazabilidad_usuarios`. Sin procedimientos, funciones, triggers ni secuencias detectados. No se encontraron CHECK.
- No hay sentencias de modificaciÃ³n de los datos (UPDATE/DELETE/TRUNCATE) fuera de la carga INSERT; se recrean objetos con DROP/CREATE. El archivo usa `FOREIGN_KEY_CHECKS=0` durante la carga.
- Total sumado de filas incluidas en INSERT: 169,412. Es una suma homogÃ©nea de filas del respaldo; no certifica el estado de una instancia restaurada ni conteos actuales posteriores.
- El total de vistas indicado cubre objetos de aplicaciÃ³n; las referencias internas `mysql.role_edges` en dos vistas no son tablas de este respaldo ni se representan como entidad.

## Inventario de entidades

| ID | Tabla | Columnas | PK | FK salientes | FK entrantes | Filas INSERT | Estado |
|---|---|---:|---:|---:|---:|---:|---|
| E001 | `tb_buyer_orders` | 8 | 1 | 1 | 1 | 0 | Verificado en respaldo |
| E002 | `tb_carts` | 5 | 1 | 1 | 1 | 0 | Verificado en respaldo |
| E003 | `tb_logs` | 7 | 1 | 0 | 0 | 132,663 | Verificado en respaldo |
| E004 | `tb_order_cancellations` | 7 | 1 | 2 | 1 | 0 | Verificado en respaldo |
| E005 | `tb_orders` | 8 | 1 | 2 | 4 | 0 | Verificado en respaldo |
| E006 | `tb_payment_methods` | 7 | 1 | 0 | 1 | 0 | Verificado en respaldo |
| E007 | `tb_payment_transaction` | 10 | 1 | 1 | 0 | 0 | Verificado en respaldo |
| E008 | `tb_payments` | 9 | 1 | 2 | 2 | 0 | Verificado en respaldo |
| E009 | `tb_people` | 12 | 1 | 1 | 0 | 7,502 | Verificado en respaldo |
| E010 | `tb_products` | 9 | 1 | 0 | 3 | 7,008 | Verificado en respaldo |
| E011 | `tb_refunds` | 9 | 1 | 2 | 0 | 0 | Verificado en respaldo |
| E012 | `tb_returns` | 7 | 1 | 2 | 2 | 0 | Verificado en respaldo |
| E013 | `tb_shipments` | 9 | 1 | 1 | 0 | 0 | Verificado en respaldo |
| E014 | `tb_user_addresses` | 12 | 1 | 1 | 2 | 0 | Verificado en respaldo |
| E015 | `tb_users` | 8 | 1 | 0 | 10 | 7,513 | Verificado en respaldo |
| E016 | `tbc_categories` | 7 | 1 | 0 | 1 | 100 | Verificado en respaldo |
| E017 | `tbc_payment_methods_types` | 6 | 1 | 0 | 1 | 0 | Verificado en respaldo |
| E018 | `tbd_address_components` | 8 | 1 | 2 | 1 | 0 | Verificado en respaldo |
| E019 | `tbd_cancellation_items` | 5 | 2 | 2 | 0 | 0 | Verificado en respaldo |
| E020 | `tbd_cart_items` | 6 | 3 | 2 | 0 | 0 | Verificado en respaldo |
| E021 | `tbd_order_items` | 9 | 1 | 2 | 2 | 0 | Verificado en respaldo |
| E022 | `tbd_products_categories` | 5 | 2 | 2 | 0 | 14,626 | Verificado en respaldo |
| E023 | `tbd_products_users_providers` | 7 | 2 | 2 | 2 | 0 | Verificado en respaldo |
| E024 | `tbd_return_items` | 6 | 2 | 2 | 0 | 0 | Verificado en respaldo |
| E025 | `tbd_user_payment_methods` | 11 | 1 | 2 | 0 | 0 | Verificado en respaldo |
| E026 | `tbd_users_wishlist_products` | 5 | 2 | 2 | 0 | 0 | Verificado en respaldo |

## Relaciones declaradas

| ID | Origen | Columna(s) | Destino | Columna(s) | Unicidad de FK | Opcional | Regla referencial |
|---|---|---|---|---|---|---|---|
| R-001 | `tb_buyer_orders` | seller_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-002 | `tb_carts` | user_ID | `tb_users` | ID | Ãšnica (1:1 potencial) | No | RESTRICT (MySQL default) |
| R-003 | `tb_order_cancellations` | order_ID | `tb_orders` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-004 | `tb_order_cancellations` | requested_by | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-005 | `tb_orders` | shipping_address_ID | `tb_user_addresses` | ID | No Ãºnica (N:1) | SÃ­ | RESTRICT (MySQL default) |
| R-006 | `tb_orders` | buyer_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-007 | `tb_payment_transaction` | payment_ID | `tb_payments` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-008 | `tb_payments` | payment_method_ID | `tb_payment_methods` | ID | No Ãºnica (N:1) | SÃ­ | RESTRICT (MySQL default) |
| R-009 | `tb_payments` | order_ID | `tb_orders` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-010 | `tb_people` | user_ID | `tb_users` | ID | Ãšnica (1:1 potencial) | SÃ­ | RESTRICT (MySQL default) |
| R-011 | `tb_refunds` | payment_ID | `tb_payments` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-012 | `tb_refunds` | return_ID | `tb_returns` | ID | No Ãºnica (N:1) | SÃ­ | RESTRICT (MySQL default) |
| R-013 | `tb_returns` | order_ID | `tb_orders` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-014 | `tb_returns` | requested_by | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-015 | `tb_shipments` | order_ID | `tb_orders` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-016 | `tb_user_addresses` | user_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-017 | `tbd_address_components` | address_ID | `tb_user_addresses` | ID | No Ãºnica (N:1) | No | ON DELETE RESTRICT |
| R-018 | `tbd_address_components` | address_ID, address_sup_ID | `tbd_address_components` | address_ID, ID | No Ãºnica (N:1) | SÃ­ | ON DELETE RESTRICT |
| R-019 | `tbd_cancellation_items` | cancellation_ID | `tb_order_cancellations` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-020 | `tbd_cancellation_items` | order_item_ID | `tbd_order_items` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-021 | `tbd_cart_items` | cart_ID | `tb_carts` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-022 | `tbd_cart_items` | provider_ID, product_ID | `tbd_products_users_providers` | user_ID, product_ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-023 | `tbd_order_items` | seller_order_ID | `tb_buyer_orders` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-024 | `tbd_order_items` | provider_ID, product_ID | `tbd_products_users_providers` | user_ID, product_ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-025 | `tbd_products_categories` | categories_ID | `tbc_categories` | ID | No Ãºnica (N:1) | No | ON DELETE CASCADE ON UPDATE CASCADE |
| R-026 | `tbd_products_categories` | product_ID | `tb_products` | ID | No Ãºnica (N:1) | No | ON DELETE CASCADE ON UPDATE CASCADE |
| R-027 | `tbd_products_users_providers` | product_ID | `tb_products` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-028 | `tbd_products_users_providers` | user_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-029 | `tbd_return_items` | order_item_ID | `tbd_order_items` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-030 | `tbd_return_items` | return_ID | `tb_returns` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-031 | `tbd_user_payment_methods` | user_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-032 | `tbd_user_payment_methods` | payment_method_type_ID | `tbc_payment_methods_types` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-033 | `tbd_users_wishlist_products` | product_ID | `tb_products` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |
| R-034 | `tbd_users_wishlist_products` | user_ID | `tb_users` | ID | No Ãºnica (N:1) | No | RESTRICT (MySQL default) |

## Columnas y claves

El archivo `catalog.json` conserva el orden ordinal, definiciÃ³n original, tipo, nulabilidad, default, AUTO_INCREMENT, comentario, roles de clave, referencias, Ã­ndices compuestos, motores y reglas FK para cada tabla. Los tipos y marcas de clave aparecen tambiÃ©n en las entidades del diagrama.

### E001 â€” `tb_buyer_orders` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `seller_ID` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 3 | `subtotal` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | â€” | â€” |
| 4 | `shipping_cost` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | â€” | â€” |
| 5 | `fulfillment_status` | `enum('Pending','Accepted','Preparing','Sent','Delivered','Canceled','Returned') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | â€” | â€” |
| 6 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 7 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 8 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `seller_ID` (`seller_ID`)`.

### E002 â€” `tb_carts` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `user_ID` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 3 | `status` | `bit(1) DEFAULT b'1'` | SÃ­ | `b'1'` | â€” | â€” |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 5 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_cart_user` (`user_ID`)`.

### E003 â€” `tb_logs` (132,663 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `table_name` | `varchar(80) NOT NULL` | No | â€” | uk | â€” |
| 3 | `table_operation` | `enum('Create','Read','Update','Delete') DEFAULT NULL` | SÃ­ | `NULL` | uk | â€” |
| 4 | `db_user` | `varchar(80) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `operation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 6 | `operation_description` | `text NOT NULL` | No | â€” | â€” | â€” |
| 7 | `operation_status` | `bit(1) DEFAULT b'1'` | SÃ­ | `b'1'` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_logs_tabla_operacion` (`table_name`,`table_operation`)`; `KEY `idx_logs_table_op` (`table_name`,`table_operation`)`.

### E004 â€” `tb_order_cancellations` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `order_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tb_orders.ID |
| 3 | `requested_by` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 4 | `reason` | `varchar(500) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `cancellation_status` | `enum('Requested','Approved','Rejected','Completed') NOT NULL DEFAULT 'Requested'` | No | `'Requested'` | â€” | â€” |
| 6 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 7 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_cancellations_order` (`order_ID`)`; `KEY `idx_cancellations_user` (`requested_by`)`.

### E005 â€” `tb_orders` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `buyer_ID` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 3 | `shipping_address_ID` | `bigint unsigned DEFAULT NULL` | SÃ­ | `NULL` | uk, fk | tb_user_addresses.ID |
| 4 | `subtotal` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | â€” | â€” |
| 5 | `shipping_cost` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | â€” | â€” |
| 6 | `order_status` | `enum('Pending','Paid','Processing','Shipped','Delivered','Canceled','Returned') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | â€” | â€” |
| 7 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | uk | â€” |
| 8 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_orders_buyer_created` (`buyer_ID`,`created_at`)`; `KEY `idx_orders_address` (`shipping_address_ID`)`.

### E006 â€” `tb_payment_methods` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `code` | `varchar(40) NOT NULL` | No | â€” | uk | â€” |
| 3 | `name` | `varchar(100) NOT NULL` | No | â€” | â€” | â€” |
| 4 | `description` | `varchar(500) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 5 | `is_active` | `tinyint(1) NOT NULL DEFAULT '1'` | No | `'1'` | uk | â€” |
| 6 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 7 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_methods_code` (`code`)`; `KEY `idx_payment_methods_active` (`is_active`)`.

### E007 â€” `tb_payment_transaction` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `payment_ID` | `bigint unsigned NOT NULL` | No | â€” | uk, fk | tb_payments.ID |
| 3 | `transaction_ref` | `varchar(150) NOT NULL` | No | â€” | uk | â€” |
| 4 | `transaction_type` | `enum('Authorize','Capture','Void','Charge','Refund') NOT NULL` | No | â€” | â€” | â€” |
| 5 | `transaction_status` | `enum('Pending','Succeeded','Failed') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | â€” | â€” |
| 6 | `amount` | `decimal(12,2) NOT NULL` | No | â€” | â€” | â€” |
| 7 | `gateway` | `varchar(80) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `response_code` | `varchar(80) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 9 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | uk | â€” |
| 10 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_transaction_ref` (`transaction_ref`)`; `KEY `idx_payment_transaction_payment_date` (`payment_ID`,`created_at`)`.

### E008 â€” `tb_payments` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `order_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tb_orders.ID |
| 3 | `payment_method_ID` | `int unsigned DEFAULT NULL` | SÃ­ | `NULL` | uk, fk | tb_payment_methods.ID |
| 4 | `amount` | `decimal(12,2) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `currency` | `char(3) NOT NULL DEFAULT 'MXN'` | No | `'MXN'` | â€” | â€” |
| 6 | `payment_status` | `enum('Pending','Authorized','Paid','Failed','PartiallyRefunded','Refunded') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | uk | â€” |
| 7 | `paid_at` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | uk | â€” |
| 9 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_payments_order` (`order_ID`)`; `KEY `idx_payments_method` (`payment_method_ID`)`; `KEY `idx_payments_status_created` (`payment_status`,`created_at`)`.

### E009 â€” `tb_people` (7,502 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `person_ID` | `bigint NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `user_ID` | `int DEFAULT NULL` | SÃ­ | `NULL` | uk, fk | tb_users.ID |
| 3 | `courtesy_title` | `varchar(20) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 4 | `given_names` | `varchar(150) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `family_names` | `varchar(150) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 6 | `birth_date` | `date DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `gender` | `enum('Hombre','Mujer','Prefiero no decirlo') NOT NULL DEFAULT 'Prefiero no decirlo'` | No | `'Prefiero no decirlo'` | â€” | â€” |
| 8 | `country_code` | `char(2) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 9 | `phone` | `varchar(25) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 10 | `status` | `bit(1) DEFAULT b'1'` | SÃ­ | `b'1'` | â€” | â€” |
| 11 | `creation_date` | `datetime DEFAULT CURRENT_TIMESTAMP` | SÃ­ | `CURRENT_TIMESTAMP` | â€” | â€” |
| 12 | `last_update` | `datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`person_ID`)`; `UNIQUE KEY `user_ID` (`user_ID`)`.

### E010 â€” `tb_products` (7,008 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `SKU` | `varchar(50) NOT NULL` | No | â€” | uk | â€” |
| 3 | `name` | `varchar(250) NOT NULL` | No | â€” | â€” | â€” |
| 4 | `description` | `text` | SÃ­ | â€” | â€” | â€” |
| 5 | `current_price` | `decimal(10,2) NOT NULL DEFAULT '0.00'` | No | `'0.00'` | â€” | â€” |
| 6 | `current_stock` | `int unsigned NOT NULL DEFAULT '0'` | No | `'0'` | â€” | â€” |
| 7 | `status` | `bit(1) DEFAULT b'1'` | SÃ­ | `b'1'` | â€” | â€” |
| 8 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 9 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `SKU` (`SKU`)`.

### E011 â€” `tb_refunds` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `payment_ID` | `bigint unsigned NOT NULL` | No | â€” | uk, fk | tb_payments.ID |
| 3 | `return_ID` | `bigint unsigned DEFAULT NULL` | SÃ­ | `NULL` | uk, fk | tb_returns.ID |
| 4 | `amount` | `decimal(12,2) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `refund_status` | `enum('Pending','Processing','Succeeded','Failed') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | uk | â€” |
| 6 | `reason` | `varchar(500) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `refunded_at` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 9 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_refunds_payment` (`payment_ID`)`; `KEY `idx_refunds_return` (`return_ID`)`; `KEY `idx_refunds_status` (`refund_status`)`.

### E012 â€” `tb_returns` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `order_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tb_orders.ID |
| 3 | `requested_by` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 4 | `return_status` | `enum('Requested','Approved','Rejected','InTransit','Received','Completed') NOT NULL DEFAULT 'Requested'` | No | `'Requested'` | uk | â€” |
| 5 | `reason` | `varchar(500) NOT NULL` | No | â€” | â€” | â€” |
| 6 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 7 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_returns_order` (`order_ID`)`; `KEY `idx_returns_user` (`requested_by`)`; `KEY `idx_returns_status` (`return_status`)`.

### E013 â€” `tb_shipments` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `order_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tb_orders.ID |
| 3 | `carrier` | `varchar(100) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 4 | `tracking_number` | `varchar(150) DEFAULT NULL` | SÃ­ | `NULL` | uk | â€” |
| 5 | `shipment_status` | `enum('Pending','Ready','InTransit','Delivered','Lost','Returned') NOT NULL DEFAULT 'Pending'` | No | `'Pending'` | uk | â€” |
| 6 | `shipped_at` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `delivered_at` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 9 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_shipments_tracking` (`tracking_number`)`; `KEY `idx_shipments_order` (`order_ID`)`; `KEY `idx_shipments_status` (`shipment_status`)`.

### E014 â€” `tb_user_addresses` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `user_ID` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 3 | `address_label` | `varchar(100) NOT NULL` | No | â€” | â€” | â€” |
| 4 | `recipient_name` | `varchar(150) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 5 | `recipient_phone` | `varchar(25) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 6 | `delivery_instructions` | `varchar(500) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `latitude` | `decimal(10,7) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `longitude` | `decimal(10,7) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 9 | `is_default` | `tinyint(1) NOT NULL DEFAULT '0'` | No | `'0'` | â€” | â€” |
| 10 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 11 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 12 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `idx_user_addresses` (`user_ID`)`.

### E015 â€” `tb_users` (7,513 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `email` | `varchar(100) NOT NULL` | No | â€” | uk | â€” |
| 3 | `nick` | `varchar(50) NOT NULL` | No | â€” | uk | â€” |
| 4 | `password` | `varchar(255) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 6 | `last_update` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `last_login` | `datetime DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `status` | `bit(1) DEFAULT b'1'` | SÃ­ | `b'1'` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `email` (`email`)`; `UNIQUE KEY `nick` (`nick`)`.

### E016 â€” `tbc_categories` (100 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `name` | `varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL` | No | â€” | uk | â€” |
| 3 | `description` | `text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci` | SÃ­ | â€” | â€” | â€” |
| 4 | `sup_id_category` | `int unsigned DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 5 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 6 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 7 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `name_UNIQUE` (`name`)`.

### E017 â€” `tbc_payment_methods_types` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `code` | `varchar(30) NOT NULL` | No | â€” | uk | â€” |
| 3 | `description` | `text NOT NULL` | No | â€” | â€” | â€” |
| 4 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 5 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 6 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `code` (`code`)`.

### E018 â€” `tbd_address_components` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk, uk | â€” |
| 2 | `address_ID` | `bigint unsigned NOT NULL` | No | â€” | uk, fk | tb_user_addresses.ID |
| 3 | `value` | `varchar(255) NOT NULL` | No | â€” | â€” | â€” |
| 4 | `component_type` | `varchar(50) NOT NULL` | No | â€” | â€” | â€” |
| 5 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 6 | `address_sup_ID` | `bigint unsigned DEFAULT NULL` | SÃ­ | `NULL` | uk, fk | tbd_address_components.ID |
| 7 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 8 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_address_component` (`address_ID`,`ID`)`; `KEY `idx_address_parent` (`address_ID`,`address_sup_ID`)`.

### E019 â€” `tbd_cancellation_items` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `cancellation_ID` | `bigint unsigned NOT NULL` | No | â€” | pk, fk | tb_order_cancellations.ID |
| 2 | `order_item_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tbd_order_items.ID |
| 3 | `quantity` | `int unsigned NOT NULL` | No | â€” | â€” | â€” |
| 4 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 5 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`cancellation_ID`,`order_item_ID`)`; `KEY `idx_cancellation_items_order_item` (`order_item_ID`)`.

### E020 â€” `tbd_cart_items` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `cart_ID` | `int unsigned NOT NULL` | No | â€” | pk, fk | tb_carts.ID |
| 2 | `provider_ID` | `int NOT NULL` | No | â€” | pk, uk, fk | tbd_products_users_providers.user_ID |
| 3 | `product_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tbd_products_users_providers.product_ID |
| 4 | `quantity` | `int unsigned NOT NULL DEFAULT '1'` | No | `'1'` | â€” | â€” |
| 5 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 6 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`cart_ID`,`provider_ID`,`product_ID`)`; `KEY `idx_cart_items_provider_product` (`provider_ID`,`product_ID`)`.

### E021 â€” `tbd_order_items` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `seller_order_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tb_buyer_orders.ID |
| 3 | `product_ID` | `int unsigned NOT NULL` | No | â€” | uk, fk | tbd_products_users_providers.product_ID |
| 4 | `provider_ID` | `int NOT NULL` | No | â€” | uk, fk | tbd_products_users_providers.user_ID |
| 5 | `product_name` | `varchar(255) NOT NULL` | No | â€” | â€” | â€” |
| 6 | `quantity` | `int unsigned NOT NULL` | No | â€” | â€” | â€” |
| 7 | `unit_price` | `decimal(12,2) NOT NULL` | No | â€” | â€” | â€” |
| 8 | `subtotal` | `decimal(12,2) GENERATED ALWAYS AS ((`quantity` * `unit_price`)) STORED` | SÃ­ | â€” | â€” | â€” |
| 9 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `KEY `seller_order_ID` (`seller_order_ID`)`; `KEY `idx_order_item_provider_product` (`provider_ID`,`product_ID`)`.

### E022 â€” `tbd_products_categories` (14,626 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `product_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tb_products.ID |
| 2 | `categories_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tbc_categories.ID |
| 3 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 5 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`product_ID`,`categories_ID`)`; `KEY `fk_tbd_pc_category` (`categories_ID`)`; `KEY `idx_pc_producto_categoria` (`product_ID`,`categories_ID`)`.

### E023 â€” `tbd_products_users_providers` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `user_ID` | `int NOT NULL` | No | â€” | pk, fk | tb_users.ID |
| 2 | `product_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tb_products.ID |
| 3 | `type_ownership` | `enum('Owner','Reseller','Distributor') DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 4 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 5 | `available_date` | `datetime NOT NULL` | No | â€” | â€” | â€” |
| 6 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 7 | `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products2` (`product_ID`)`.

### E024 â€” `tbd_return_items` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `return_ID` | `bigint unsigned NOT NULL` | No | â€” | pk, fk | tb_returns.ID |
| 2 | `order_item_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tbd_order_items.ID |
| 3 | `quantity` | `int unsigned NOT NULL` | No | â€” | â€” | â€” |
| 4 | `condition_note` | `varchar(500) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 5 | `created_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 6 | `updated_at` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`return_ID`,`order_item_ID`)`; `KEY `idx_return_items_order_item` (`order_item_ID`)`.

### E025 â€” `tbd_user_payment_methods` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | â€” | pk | â€” |
| 2 | `user_ID` | `int NOT NULL` | No | â€” | uk, fk | tb_users.ID |
| 3 | `payment_method_type_ID` | `int NOT NULL` | No | â€” | uk, fk | tbc_payment_methods_types.ID |
| 4 | `provider` | `varchar(60) NOT NULL` | No | â€” | uk | â€” |
| 5 | `provider_method_ref` | `varchar(255) NOT NULL` | No | â€” | uk | â€” |
| 6 | `label` | `varchar(100) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 7 | `last_four` | `char(4) DEFAULT NULL` | SÃ­ | `NULL` | â€” | â€” |
| 8 | `is_default` | `tinyint(1) NOT NULL DEFAULT '0'` | No | `'0'` | â€” | â€” |
| 9 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 10 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 11 | `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | SÃ­ | `NULL` | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_provider_method` (`provider`,`provider_method_ref`)`; `KEY `user_ID` (`user_ID`)`; `KEY `payment_method_type_ID` (`payment_method_type_ID`)`.

### E026 â€” `tbd_users_wishlist_products` (0 filas en el respaldo)

| # | Columna | DefiniciÃ³n original | Nullable | Default | PK/FK/UK | Referencia |
|---:|---|---|---|---|---|---|
| 1 | `user_ID` | `int NOT NULL` | No | â€” | pk, fk | tb_users.ID |
| 2 | `product_ID` | `int unsigned NOT NULL` | No | â€” | pk, uk, fk | tb_products.ID |
| 3 | `status` | `bit(1) NOT NULL DEFAULT b'1'` | No | `b'1'` | â€” | â€” |
| 4 | `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No | `CURRENT_TIMESTAMP` | â€” | â€” |
| 5 | `last_update` | `datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP` | No | â€” | â€” | â€” |
Ãndices/keys: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products3` (`product_ID`)`.

## Limitaciones y validaciÃ³n

Los conteos son exactos como nÃºmero de tuplas literales de `INSERT` identificadas por tabla en este respaldo. No se consultÃ³ una instancia restaurada, por lo que el estado actual en servidor, la integridad de valores FK y las filas huÃ©rfanas no se verificaron. Las relaciones y cardinalidades del diagrama provienen de las restricciones FK; para una FK no Ãºnica, varios registros de origen pueden apuntar al mismo destino. La obligatoriedad en origen deriva de `NOT NULL`. No se aÃ±adieron relaciones inferidas.

Archify validÃ³ la especificaciÃ³n, la entrega y el navegador automÃ¡ticamente. No se realizÃ³ revisiÃ³n perceptual; sus diagnÃ³sticos seÃ±alan desvÃ­os largos en R-001, R-005 y R-007.
