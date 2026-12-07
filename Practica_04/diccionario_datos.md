# Diccionario de datos — `db_test_7b` · Práctica 04

## Alcance y procedencia

Esquema base: `Respaldos/5casos_de_compra.sql` (archivo disponible; no existe `5casos_de_prueba.sql`). Se incorporan los cambios DDL y los datos de prueba de `Correcciones.sql`. No se alteró ningún SQL fuente. Los conteos son tuplas INSERT identificadas sintácticamente.

## Resumen

- Tablas: 28; columnas: 218; claves foráneas: 40.

## `tb_buyer_orders`

- Filas INSERT del respaldo y semillas de correcciones: **5**.
- FK salientes: `seller_ID` → `tb_users` (`ID`); `order_ID` → `tb_orders` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `seller_ID` | `int` | UK, FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `subtotal` | `decimal(12,2)` | NOT NULL | `'0.00'` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | Importe monetario asociado a la operación. |
| `shipping_cost` | `decimal(12,2)` | NOT NULL | `'0.00'` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | Importe monetario asociado a la operación. |
| `fulfillment_status` | `enum('Pending','Accepted','Preparing','Sent','Delivered','Canceled','Returned')` | NOT NULL | `'Pending'` | `enum('Pending','Accepted','Preparing','Sent','Delivered','Canceled','Returned') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `order_ID` | `INT UNSIGNED` | UK, FK, NULL | `NULL` | `INT UNSIGNED DEFAULT NULL` | Referencia a tb_orders.ID. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `seller_ID` (`seller_ID`)`; `KEY idx_buyer_orders_order (order_ID)`; `UNIQUE KEY uk_buyer_order_seller (order_ID,seller_ID)`; `CONSTRAINT `tb_buyer_orders_chk_1` CHECK ((`subtotal` >= 0))`; `CONSTRAINT `tb_buyer_orders_chk_2` CHECK ((`shipping_cost` >= 0))`.

## `tb_carts`

- Filas INSERT del respaldo y semillas de correcciones: **5**.
- FK salientes: `user_ID` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `user_ID` | `int` | UK, FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `status` | `bit(1)` | NULL | `b'1'` | `bit(1) DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_cart_user` (`user_ID`)`.

## `tb_logs`

- Filas INSERT del respaldo y semillas de correcciones: **132,891**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int` | PK, NOT NULL, AUTO_INCREMENT | — | `int NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `table_name` | `varchar(80)` | NOT NULL | — | `varchar(80) NOT NULL` | Nombre o código usado para identificar el registro. |
| `table_operation` | `enum('Create','Read','Update','Delete')` | NULL | `NULL` | `enum('Create','Read','Update','Delete') DEFAULT NULL` | Atributo de negocio table_operation de tb_logs. |
| `db_user` | `varchar(80)` | NOT NULL | — | `varchar(80) NOT NULL` | Atributo de negocio db_user de tb_logs. |
| `operation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `operation_description` | `text` | NOT NULL | — | `text NOT NULL` | Información descriptiva o de localización. |
| `operation_status` | `bit(1)` | NULL | `b'1'` | `bit(1) DEFAULT b'1'` | Estado o indicador operativo del registro. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_logs_tabla_operacion` (`table_name`,`table_operation`)`; `KEY `idx_logs_table_op` (`table_name`,`table_operation`)`.

## `tb_order_cancellations`

- Filas INSERT del respaldo y semillas de correcciones: **2**.
- FK salientes: `order_ID` → `tb_orders` (`ID`); `requested_by` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `order_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tb_orders.ID. |
| `requested_by` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `reason` | `varchar(500)` | NOT NULL | — | `varchar(500) NOT NULL` | Atributo de negocio reason de tb_order_cancellations. |
| `cancellation_status` | `enum('Requested','Approved','Rejected','Completed')` | NOT NULL | `'Requested'` | `enum('Requested','Approved','Rejected','Completed') NOT NULL DEFAULT 'Requested'` | Estado o indicador operativo del registro. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_cancellations_order` (`order_ID`)`; `KEY `idx_cancellations_user` (`requested_by`)`.

## `tb_orders`

- Filas INSERT del respaldo y semillas de correcciones: **5**.
- FK salientes: `shipping_address_ID` → `tb_user_addresses` (`ID`); `buyer_ID` → `tb_users` (`ID`); `coupon_ID` → `tb_gift_coupons` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `buyer_ID` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `shipping_address_ID` | `bigint unsigned` | FK, NULL | `NULL` | `bigint unsigned DEFAULT NULL` | Referencia a tb_user_addresses.ID. |
| `subtotal` | `decimal(12,2)` | NOT NULL | `'0.00'` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | Importe monetario asociado a la operación. |
| `shipping_cost` | `decimal(12,2)` | NOT NULL | `'0.00'` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | Importe monetario asociado a la operación. |
| `order_status` | `enum('Pending','Paid','Processing','Shipped','Delivered','Canceled','Returned')` | NOT NULL | `'Pending'` | `enum('Pending','Paid','Processing','Shipped','Delivered','Canceled','Returned') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `coupon_ID` | `BIGINT UNSIGNED` | FK, NULL | `NULL` | `BIGINT UNSIGNED DEFAULT NULL` | Referencia a tb_gift_coupons.ID. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_orders_buyer_created` (`buyer_ID`,`created_at`)`; `KEY `idx_orders_address` (`shipping_address_ID`)`; `CONSTRAINT `chk_orders_amounts` CHECK (((`subtotal` >= 0) and (`shipping_cost` >= 0)))`.

## `tb_payment_methods`

- Filas INSERT del respaldo y semillas de correcciones: **13**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `code` | `varchar(40)` | UK, NOT NULL | — | `varchar(40) NOT NULL` | Nombre o código usado para identificar el registro. |
| `name` | `varchar(100)` | NOT NULL | — | `varchar(100) NOT NULL` | Nombre o código usado para identificar el registro. |
| `description` | `varchar(500)` | NULL | `NULL` | `varchar(500) DEFAULT NULL` | Información descriptiva o de localización. |
| `is_active` | `tinyint(1)` | NOT NULL | `'1'` | `tinyint(1) NOT NULL DEFAULT '1'` | Atributo de negocio is_active de tb_payment_methods. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_methods_code` (`code`)`; `KEY `idx_payment_methods_active` (`is_active`)`.

## `tb_payment_transaction`

- Filas INSERT del respaldo y semillas de correcciones: **10**.
- FK salientes: `payment_ID` → `tb_payments` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `payment_ID` | `bigint unsigned` | FK, NOT NULL | — | `bigint unsigned NOT NULL` | Referencia a tb_payments.ID. |
| `transaction_ref` | `varchar(150)` | UK, NOT NULL | — | `varchar(150) NOT NULL` | Atributo de negocio transaction_ref de tb_payment_transaction. |
| `transaction_type` | `enum('Authorize','Capture','Void','Charge','Refund')` | NOT NULL | — | `enum('Authorize','Capture','Void','Charge','Refund') NOT NULL` | Atributo de negocio transaction_type de tb_payment_transaction. |
| `transaction_status` | `enum('Pending','Succeeded','Failed')` | NOT NULL | `'Pending'` | `enum('Pending','Succeeded','Failed') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `amount` | `decimal(12,2)` | NOT NULL | — | `decimal(12,2) NOT NULL` | Importe monetario asociado a la operación. |
| `gateway` | `varchar(80)` | NULL | `NULL` | `varchar(80) DEFAULT NULL` | Atributo de negocio gateway de tb_payment_transaction. |
| `response_code` | `varchar(80)` | NULL | `NULL` | `varchar(80) DEFAULT NULL` | Nombre o código usado para identificar el registro. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_transaction_ref` (`transaction_ref`)`; `KEY `idx_payment_transaction_payment_date` (`payment_ID`,`created_at`)`; `CONSTRAINT `chk_payment_transaction_amount` CHECK ((`amount` >= 0))`.

## `tb_payments`

- Filas INSERT del respaldo y semillas de correcciones: **10**.
- FK salientes: `payment_method_ID` → `tb_payment_methods` (`ID`); `order_ID` → `tb_orders` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `order_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tb_orders.ID. |
| `payment_method_ID` | `int unsigned` | FK, NULL | `NULL` | `int unsigned DEFAULT NULL` | Referencia a tb_payment_methods.ID. |
| `amount` | `decimal(12,2)` | NOT NULL | — | `decimal(12,2) NOT NULL` | Importe monetario asociado a la operación. |
| `currency` | `char(3)` | NOT NULL | `'MXN'` | `char(3) NOT NULL DEFAULT 'MXN'` | Atributo de negocio currency de tb_payments. |
| `payment_status` | `enum('Pending','Authorized','Paid','Failed','PartiallyRefunded','Refunded')` | NOT NULL | `'Pending'` | `enum('Pending','Authorized','Paid','Failed','PartiallyRefunded','Refunded') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `paid_at` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Atributo de negocio paid_at de tb_payments. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_payments_order` (`order_ID`)`; `KEY `idx_payments_method` (`payment_method_ID`)`; `KEY `idx_payments_status_created` (`payment_status`,`created_at`)`; `CONSTRAINT `chk_payments_amount` CHECK ((`amount` >= 0))`.

## `tb_people`

- Filas INSERT del respaldo y semillas de correcciones: **7,504**.
- FK salientes: `user_ID` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `person_ID` | `bigint` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `user_ID` | `int` | UK, FK, NULL | `NULL` | `int DEFAULT NULL` | Referencia a tb_users.ID. |
| `courtesy_title` | `varchar(20)` | NULL | `NULL` | `varchar(20) DEFAULT NULL` | Nombre o código usado para identificar el registro. |
| `given_names` | `varchar(150)` | NOT NULL | — | `varchar(150) NOT NULL` | Nombre o código usado para identificar el registro. |
| `family_names` | `varchar(150)` | NULL | `NULL` | `varchar(150) DEFAULT NULL` | Nombre o código usado para identificar el registro. |
| `birth_date` | `date` | NULL | `NULL` | `date DEFAULT NULL` | Fecha u hora de creación, actualización o evento. |
| `gender` | `enum('Hombre','Mujer','Prefiero no decirlo')` | NOT NULL | `'Prefiero no decirlo'` | `enum('Hombre','Mujer','Prefiero no decirlo') NOT NULL DEFAULT 'Prefiero no decirlo'` | Atributo de negocio gender de tb_people. |
| `country_code` | `char(2)` | NULL | `NULL` | `char(2) DEFAULT NULL` | Nombre o código usado para identificar el registro. |
| `phone` | `varchar(25)` | NULL | `NULL` | `varchar(25) DEFAULT NULL` | Atributo de negocio phone de tb_people. |
| `status` | `bit(1)` | NULL | `b'1'` | `bit(1) DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NULL | `CURRENT_TIMESTAMP` | `datetime DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `CURRENT_TIMESTAMP` | `datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`person_ID`)`; `UNIQUE KEY `user_ID` (`user_ID`)`.

## `tb_products`

- Filas INSERT del respaldo y semillas de correcciones: **7,008**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `SKU` | `varchar(50)` | UK, NOT NULL | — | `varchar(50) NOT NULL` | Nombre o código usado para identificar el registro. |
| `name` | `varchar(250)` | NOT NULL | — | `varchar(250) NOT NULL` | Nombre o código usado para identificar el registro. |
| `description` | `text` | NULL | — | `text` | Información descriptiva o de localización. |
| `current_price` | `decimal(10,2)` | NOT NULL | `'0.00'` | `decimal(10,2) NOT NULL DEFAULT '0.00'` | Importe monetario asociado a la operación. |
| `current_stock` | `int unsigned` | NOT NULL | `'0'` | `int unsigned NOT NULL DEFAULT '0'` | Cantidad o unidades asociadas al registro. |
| `status` | `bit(1)` | NULL | `b'1'` | `bit(1) DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `SKU` (`SKU`)`.

## `tb_refunds`

- Filas INSERT del respaldo y semillas de correcciones: **1**.
- FK salientes: `payment_ID` → `tb_payments` (`ID`); `return_ID` → `tb_returns` (`ID`); `cancellation_ID` → `tb_order_cancellations` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `payment_ID` | `bigint unsigned` | FK, NOT NULL | — | `bigint unsigned NOT NULL` | Referencia a tb_payments.ID. |
| `return_ID` | `bigint unsigned` | FK, NULL | `NULL` | `bigint unsigned DEFAULT NULL` | Referencia a tb_returns.ID. |
| `amount` | `decimal(12,2)` | NOT NULL | — | `decimal(12,2) NOT NULL` | Importe monetario asociado a la operación. |
| `refund_status` | `enum('Pending','Processing','Succeeded','Failed')` | NOT NULL | `'Pending'` | `enum('Pending','Processing','Succeeded','Failed') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `reason` | `varchar(500)` | NULL | `NULL` | `varchar(500) DEFAULT NULL` | Atributo de negocio reason de tb_refunds. |
| `refunded_at` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Atributo de negocio refunded_at de tb_refunds. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `cancellation_ID` | `BIGINT UNSIGNED` | FK, NULL | `NULL` | `BIGINT UNSIGNED DEFAULT NULL` | Referencia a tb_order_cancellations.ID. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_refunds_payment` (`payment_ID`)`; `KEY `idx_refunds_return` (`return_ID`)`; `KEY `idx_refunds_status` (`refund_status`)`; `CONSTRAINT `chk_refunds_amount` CHECK ((`amount` > 0))`.

## `tb_returns`

- Filas INSERT del respaldo y semillas de correcciones: **1**.
- FK salientes: `order_ID` → `tb_orders` (`ID`); `requested_by` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `order_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tb_orders.ID. |
| `requested_by` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `return_status` | `enum('Requested','Approved','Rejected','InTransit','Received','Completed')` | NOT NULL | `'Requested'` | `enum('Requested','Approved','Rejected','InTransit','Received','Completed') NOT NULL DEFAULT 'Requested'` | Estado o indicador operativo del registro. |
| `reason` | `varchar(500)` | NOT NULL | — | `varchar(500) NOT NULL` | Atributo de negocio reason de tb_returns. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_returns_order` (`order_ID`)`; `KEY `idx_returns_user` (`requested_by`)`; `KEY `idx_returns_status` (`return_status`)`.

## `tb_shipments`

- Filas INSERT del respaldo y semillas de correcciones: **5**.
- FK salientes: `order_ID` → `tb_orders` (`ID`); `pickup_point_ID` → `tbc_pickup_points` (`ID`); `replacement_for_return_ID` → `tb_returns` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `order_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tb_orders.ID. |
| `carrier` | `varchar(100)` | NULL | `NULL` | `varchar(100) DEFAULT NULL` | Atributo de negocio carrier de tb_shipments. |
| `tracking_number` | `varchar(150)` | UK, NULL | `NULL` | `varchar(150) DEFAULT NULL` | Atributo de negocio tracking_number de tb_shipments. |
| `shipment_status` | `enum('Pending','Ready','InTransit','Delivered','Lost','Returned')` | NOT NULL | `'Pending'` | `enum('Pending','Ready','InTransit','Delivered','Lost','Returned') NOT NULL DEFAULT 'Pending'` | Estado o indicador operativo del registro. |
| `shipped_at` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Atributo de negocio shipped_at de tb_shipments. |
| `delivered_at` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Atributo de negocio delivered_at de tb_shipments. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `pickup_point_ID` | `BIGINT UNSIGNED` | FK, NULL | `NULL` | `BIGINT UNSIGNED DEFAULT NULL` | Referencia a tbc_pickup_points.ID. |
| `replacement_for_return_ID` | `BIGINT UNSIGNED` | FK, NULL | `NULL` | `BIGINT UNSIGNED DEFAULT NULL` | Referencia a tb_returns.ID. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_shipments_tracking` (`tracking_number`)`; `KEY `idx_shipments_order` (`order_ID`)`; `KEY `idx_shipments_status` (`shipment_status`)`.

## `tb_user_addresses`

- Filas INSERT del respaldo y semillas de correcciones: **5**.
- FK salientes: `user_ID` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `user_ID` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `address_label` | `varchar(100)` | NOT NULL | — | `varchar(100) NOT NULL` | Información descriptiva o de localización. |
| `recipient_name` | `varchar(150)` | NULL | `NULL` | `varchar(150) DEFAULT NULL` | Nombre o código usado para identificar el registro. |
| `recipient_phone` | `varchar(25)` | NULL | `NULL` | `varchar(25) DEFAULT NULL` | Atributo de negocio recipient_phone de tb_user_addresses. |
| `delivery_instructions` | `varchar(500)` | NULL | `NULL` | `varchar(500) DEFAULT NULL` | Atributo de negocio delivery_instructions de tb_user_addresses. |
| `latitude` | `decimal(10,7)` | NULL | `NULL` | `decimal(10,7) DEFAULT NULL` | Atributo de negocio latitude de tb_user_addresses. |
| `longitude` | `decimal(10,7)` | NULL | `NULL` | `decimal(10,7) DEFAULT NULL` | Atributo de negocio longitude de tb_user_addresses. |
| `is_default` | `tinyint(1)` | NOT NULL | `'0'` | `tinyint(1) NOT NULL DEFAULT '0'` | Atributo de negocio is_default de tb_user_addresses. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `idx_user_addresses` (`user_ID`)`; `CONSTRAINT `chk_coordinates` CHECK ((((`latitude` is null) and (`longitude` is null)) or ((`latitude` is not null) and (`longitude` is not null))))`; `CONSTRAINT `chk_latitude` CHECK ((`latitude` between -(90) and 90))`; `CONSTRAINT `chk_longitude` CHECK ((`longitude` between -(180) and 180))`.

## `tb_users`

- Filas INSERT del respaldo y semillas de correcciones: **7,515**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int` | PK, NOT NULL, AUTO_INCREMENT | — | `int NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `email` | `varchar(100)` | UK, NOT NULL | — | `varchar(100) NOT NULL` | Correo de contacto o identificación. |
| `nick` | `varchar(50)` | UK, NOT NULL | — | `varchar(50) NOT NULL` | Atributo de negocio nick de tb_users. |
| `password` | `varchar(255)` | NOT NULL | — | `varchar(255) NOT NULL` | Dato de autenticación de la cuenta. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Fecha u hora de creación, actualización o evento. |
| `last_login` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL` | Atributo de negocio last_login de tb_users. |
| `status` | `bit(1)` | NULL | `b'1'` | `bit(1) DEFAULT b'1'` | Estado o indicador operativo del registro. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `email` (`email`)`; `UNIQUE KEY `nick` (`nick`)`.

## `tbc_categories`

- Filas INSERT del respaldo y semillas de correcciones: **100**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `name` | `varchar(120)` | UK, NOT NULL | — | `varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL` | Nombre o código usado para identificar el registro. |
| `description` | `text` | NULL | — | `text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci` | Información descriptiva o de localización. |
| `sup_id_category` | `int unsigned` | NULL | `NULL` | `int unsigned DEFAULT NULL` | Atributo de negocio sup_id_category de tbc_categories. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `name_UNIQUE` (`name`)`.

## `tbc_payment_methods_types`

- Filas INSERT del respaldo y semillas de correcciones: **12**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int` | PK, NOT NULL, AUTO_INCREMENT | — | `int NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `code` | `varchar(30)` | UK, NOT NULL | — | `varchar(30) NOT NULL` | Nombre o código usado para identificar el registro. |
| `description` | `text` | NOT NULL | — | `text NOT NULL` | Información descriptiva o de localización. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `code` (`code`)`.

## `tbd_address_components`

- Filas INSERT del respaldo y semillas de correcciones: **0**.
- FK salientes: `address_ID` → `tb_user_addresses` (`ID`); `address_ID, address_sup_ID` → `tbd_address_components` (`address_ID, ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, UK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `address_ID` | `bigint unsigned` | UK, FK, NOT NULL | — | `bigint unsigned NOT NULL` | Referencia a tb_user_addresses.ID. |
| `value` | `varchar(255)` | NOT NULL | — | `varchar(255) NOT NULL` | Atributo de negocio value de tbd_address_components. |
| `component_type` | `varchar(50)` | NOT NULL | — | `varchar(50) NOT NULL` | Atributo de negocio component_type de tbd_address_components. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `address_sup_ID` | `bigint unsigned` | FK, NULL | `NULL` | `bigint unsigned DEFAULT NULL` | Referencia a tbd_address_components.ID. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_address_component` (`address_ID`,`ID`)`; `KEY `idx_address_parent` (`address_ID`,`address_sup_ID`)`.

## `tbd_cancellation_items`

- Filas INSERT del respaldo y semillas de correcciones: **2**.
- FK salientes: `cancellation_ID` → `tb_order_cancellations` (`ID`); `order_item_ID` → `tbd_order_items` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `cancellation_ID` | `bigint unsigned` | PK, FK, NOT NULL | — | `bigint unsigned NOT NULL` | Identificador principal del registro. |
| `order_item_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `quantity` | `int unsigned` | NOT NULL | — | `int unsigned NOT NULL` | Cantidad o unidades asociadas al registro. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`cancellation_ID`,`order_item_ID`)`; `KEY `idx_cancellation_items_order_item` (`order_item_ID`)`; `CONSTRAINT `chk_cancellation_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_cart_items`

- Filas INSERT del respaldo y semillas de correcciones: **22**.
- FK salientes: `cart_ID` → `tb_carts` (`ID`); `provider_ID, product_ID` → `tbd_products_users_providers` (`user_ID, product_ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `cart_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `provider_ID` | `int` | PK, FK, NOT NULL | — | `int NOT NULL` | Identificador principal del registro. |
| `product_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `quantity` | `int unsigned` | NOT NULL | `'1'` | `int unsigned NOT NULL DEFAULT '1'` | Cantidad o unidades asociadas al registro. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`cart_ID`,`provider_ID`,`product_ID`)`; `KEY `idx_cart_items_provider_product` (`provider_ID`,`product_ID`)`; `CONSTRAINT `chk_cart_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_order_items`

- Filas INSERT del respaldo y semillas de correcciones: **23**.
- FK salientes: `seller_order_ID` → `tb_buyer_orders` (`ID`); `provider_ID, product_ID` → `tbd_products_users_providers` (`user_ID, product_ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `int unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `int unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `seller_order_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tb_buyer_orders.ID. |
| `product_ID` | `int unsigned` | FK, NOT NULL | — | `int unsigned NOT NULL` | Referencia a tbd_products_users_providers.product_ID. |
| `provider_ID` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tbd_products_users_providers.user_ID. |
| `product_name` | `varchar(255)` | NOT NULL | — | `varchar(255) NOT NULL` | Nombre o código usado para identificar el registro. |
| `quantity` | `int unsigned` | NOT NULL | — | `int unsigned NOT NULL` | Cantidad o unidades asociadas al registro. |
| `unit_price` | `decimal(12,2)` | NOT NULL | — | `decimal(12,2) NOT NULL` | Importe monetario asociado a la operación. |
| `subtotal` | `decimal(12,2)` | NULL | — | `decimal(12,2) GENERATED ALWAYS AS ((`quantity` * `unit_price`)) STORED` | Importe monetario asociado a la operación. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `KEY `seller_order_ID` (`seller_order_ID`)`; `KEY `idx_order_item_provider_product` (`provider_ID`,`product_ID`)`; `CONSTRAINT `tbd_order_items_chk_1` CHECK ((`quantity` > 0))`; `CONSTRAINT `tbd_order_items_chk_2` CHECK ((`unit_price` >= 0))`.

## `tbd_products_categories`

- Filas INSERT del respaldo y semillas de correcciones: **14,626**.
- FK salientes: `categories_ID` → `tbc_categories` (`ID`); `product_ID` → `tb_products` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `product_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `categories_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`product_ID`,`categories_ID`)`; `KEY `fk_tbd_pc_category` (`categories_ID`)`; `KEY `idx_pc_producto_categoria` (`product_ID`,`categories_ID`)`.

## `tbd_products_users_providers`

- Filas INSERT del respaldo y semillas de correcciones: **22**.
- FK salientes: `product_ID` → `tb_products` (`ID`); `user_ID` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `user_ID` | `int` | PK, FK, NOT NULL | — | `int NOT NULL` | Identificador principal del registro. |
| `product_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `type_ownership` | `enum('Owner','Reseller','Distributor')` | NULL | `NULL` | `enum('Owner','Reseller','Distributor') DEFAULT NULL` | Atributo de negocio type_ownership de tbd_products_users_providers. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `available_date` | `datetime` | NOT NULL | — | `datetime NOT NULL` | Fecha u hora de creación, actualización o evento. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products2` (`product_ID`)`.

## `tbd_return_items`

- Filas INSERT del respaldo y semillas de correcciones: **1**.
- FK salientes: `order_item_ID` → `tbd_order_items` (`ID`); `return_ID` → `tb_returns` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `return_ID` | `bigint unsigned` | PK, FK, NOT NULL | — | `bigint unsigned NOT NULL` | Identificador principal del registro. |
| `order_item_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `quantity` | `int unsigned` | NOT NULL | — | `int unsigned NOT NULL` | Cantidad o unidades asociadas al registro. |
| `condition_note` | `varchar(500)` | NULL | `NULL` | `varchar(500) DEFAULT NULL` | Atributo de negocio condition_note de tbd_return_items. |
| `created_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`return_ID`,`order_item_ID`)`; `KEY `idx_return_items_order_item` (`order_item_ID`)`; `CONSTRAINT `chk_return_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_user_payment_methods`

- Filas INSERT del respaldo y semillas de correcciones: **6**.
- FK salientes: `user_ID` → `tb_users` (`ID`); `payment_method_type_ID` → `tbc_payment_methods_types` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `bigint unsigned` | PK, NOT NULL, AUTO_INCREMENT | — | `bigint unsigned NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `user_ID` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tb_users.ID. |
| `payment_method_type_ID` | `int` | FK, NOT NULL | — | `int NOT NULL` | Referencia a tbc_payment_methods_types.ID. |
| `provider` | `varchar(60)` | UK, NOT NULL | — | `varchar(60) NOT NULL` | Atributo de negocio provider de tbd_user_payment_methods. |
| `provider_method_ref` | `varchar(255)` | UK, NOT NULL | — | `varchar(255) NOT NULL` | Atributo de negocio provider_method_ref de tbd_user_payment_methods. |
| `label` | `varchar(100)` | NULL | `NULL` | `varchar(100) DEFAULT NULL` | Atributo de negocio label de tbd_user_payment_methods. |
| `last_four` | `char(4)` | NULL | `NULL` | `char(4) DEFAULT NULL` | Atributo de negocio last_four de tbd_user_payment_methods. |
| `is_default` | `tinyint(1)` | NOT NULL | `'0'` | `tinyint(1) NOT NULL DEFAULT '0'` | Atributo de negocio is_default de tbd_user_payment_methods. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NULL | `NULL` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_provider_method` (`provider`,`provider_method_ref`)`; `KEY `user_ID` (`user_ID`)`; `KEY `payment_method_type_ID` (`payment_method_type_ID`)`.

## `tbd_users_wishlist_products`

- Filas INSERT del respaldo y semillas de correcciones: **0**.
- FK salientes: `product_ID` → `tb_products` (`ID`); `user_ID` → `tb_users` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `user_ID` | `int` | PK, FK, NOT NULL | — | `int NOT NULL` | Identificador principal del registro. |
| `product_ID` | `int unsigned` | PK, FK, NOT NULL | — | `int unsigned NOT NULL` | Identificador principal del registro. |
| `status` | `bit(1)` | NOT NULL | `b'1'` | `bit(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |
| `creation_date` | `datetime` | NOT NULL | `CURRENT_TIMESTAMP` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `last_update` | `datetime` | NOT NULL | — | `datetime NOT NULL ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products3` (`product_ID`)`.

## `tb_gift_coupons`

- Filas INSERT del respaldo y semillas de correcciones: **2**.
- FK salientes: `reserved_order_ID` → `tb_orders` (`ID`)

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `BIGINT UNSIGNED` | PK, NOT NULL, AUTO_INCREMENT | — | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `code` | `VARCHAR(80)` | UK, NOT NULL | — | `VARCHAR(80) NOT NULL` | Nombre o código usado para identificar el registro. |
| `amount` | `DECIMAL(12,2)` | NOT NULL | — | `DECIMAL(12,2) NOT NULL` | Importe monetario asociado a la operación. |
| `coupon_status` | `ENUM('Available','Reserved','Redeemed','Expired')` | NOT NULL | `'Available'` | `ENUM('Available','Reserved','Redeemed','Expired') NOT NULL DEFAULT 'Available'` | Estado o indicador operativo del registro. |
| `reserved_order_ID` | `INT UNSIGNED` | FK, NULL | `NULL` | `INT UNSIGNED DEFAULT NULL` | Referencia a tb_orders.ID. |
| `created_at` | `DATETIME` | NOT NULL | `CURRENT_TIMESTAMP` | `DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |
| `updated_at` | `DATETIME` | NOT NULL | `CURRENT_TIMESTAMP` | `DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Fecha u hora de creación, actualización o evento. |

Índices y reglas: `PRIMARY KEY (ID)`; `UNIQUE KEY uk_gift_coupon_code (code)`; `CONSTRAINT chk_gift_coupon_amount CHECK (amount > 0)`.

## `tbc_pickup_points`

- Filas INSERT del respaldo y semillas de correcciones: **1**.
- FK salientes: Ninguna.

| Campo | Tipo | Restricciones | Default | Definición SQL | Descripción |
|---|---|---|---|---|---|
| `ID` | `BIGINT UNSIGNED` | PK, NOT NULL, AUTO_INCREMENT | — | `BIGINT UNSIGNED NOT NULL AUTO_INCREMENT` | Identificador principal del registro. |
| `name` | `VARCHAR(120)` | NOT NULL | — | `VARCHAR(120) NOT NULL` | Nombre o código usado para identificar el registro. |
| `address_text` | `VARCHAR(500)` | NOT NULL | — | `VARCHAR(500) NOT NULL` | Información descriptiva o de localización. |
| `status` | `BIT(1)` | NOT NULL | `b'1'` | `BIT(1) NOT NULL DEFAULT b'1'` | Estado o indicador operativo del registro. |

Índices y reglas: `PRIMARY KEY (ID)`.
