# Diccionario de datos — `db_test_7b`

## Alcance y procedencia

Esquema derivado del catálogo Archify generado desde `Respaldos/5casos_de_compra.sql` (MySQL 8.0.46). Los conteos representan las tuplas INSERT del respaldo, no una consulta en vivo. Tipos, longitudes, nulabilidad, defaults y claves provienen del DDL; las descripciones de negocio se infieren de nombres y relaciones cuando no hay comentarios SQL.

## Resumen

- Tablas: 26; columnas: 202; claves foráneas: 34.

## `tb_buyer_orders`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `seller_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_order_items` (seller_order_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_buyer_orders` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_buyer_orders` | `seller_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (seller). | — |
| `tb_buyer_orders` | `subtotal` | `DECIMAL(12,2)` | `12,2` | NOT NULL; DEFAULT '0.00' | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_buyer_orders` | `shipping_cost` | `DECIMAL(12,2)` | `12,2` | NOT NULL; DEFAULT '0.00' | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_buyer_orders` | `fulfillment_status` | `ENUM('PENDING','ACCEPTED','PREPARING','SENT','DELIVERED','CANCELED','RETURNED')` | `'PENDING','ACCEPTED','PREPARING','SENT','DELIVERED','CANCELED','RETURNED'` | NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, ACCEPTED, PREPARING, SENT, DELIVERED, CANCELED, RETURNED |
| `tb_buyer_orders` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tb_buyer_orders` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_buyer_orders` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `seller_ID` (`seller_ID`)`; `CONSTRAINT `tb_buyer_orders_chk_1` CHECK ((`subtotal` >= 0))`; `CONSTRAINT `tb_buyer_orders_chk_2` CHECK ((`shipping_cost` >= 0))`.

## `tb_carts`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_cart_items` (cart_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_carts` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_carts` | `user_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (user). | — |
| `tb_carts` | `status` | `BIT(1)` | `1` | NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tb_carts` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_carts` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_cart_user` (`user_ID`)`.

## `tb_logs`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **132,816** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_logs` | `ID` | `INT` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_logs` | `table_name` | `VARCHAR(80)` | `80` | UNIQUE; NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_logs` | `table_operation` | `ENUM('CREATE','READ','UPDATE','DELETE')` | `'CREATE','READ','UPDATE','DELETE'` | UNIQUE; NULL; DEFAULT NULL | Dato de auditoría que documenta la acción realizada y su resultado. | ENUM: CREATE, READ, UPDATE, DELETE |
| `tb_logs` | `db_user` | `VARCHAR(80)` | `80` | NOT NULL | Dato de auditoría que documenta la acción realizada y su resultado. | — |
| `tb_logs` | `operation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_logs` | `operation_description` | `TEXT` | — | NOT NULL | Texto descriptivo asociado al registro. | — |
| `tb_logs` | `operation_status` | `BIT(1)` | `1` | NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_logs_tabla_operacion` (`table_name`,`table_operation`)`; `KEY `idx_logs_table_op` (`table_name`,`table_operation`)`.

## `tb_order_cancellations`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **2** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `order_ID` → `tb_orders` (`ID`); `requested_by` → `tb_users` (`ID`)
- Linaje entrante: `tbd_cancellation_items` (cancellation_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_order_cancellations` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_order_cancellations` | `order_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order). | — |
| `tb_order_cancellations` | `requested_by` | `INT` | — | FK; UNIQUE; NOT NULL | Atributo de negocio `requested_by` de `tb_order_cancellations`, usado para describir o gestionar el registro. | — |
| `tb_order_cancellations` | `reason` | `VARCHAR(500)` | `500` | NOT NULL | Atributo de negocio `reason` de `tb_order_cancellations`, usado para describir o gestionar el registro. | — |
| `tb_order_cancellations` | `cancellation_status` | `ENUM('REQUESTED','APPROVED','REJECTED','COMPLETED')` | `'REQUESTED','APPROVED','REJECTED','COMPLETED'` | NOT NULL; DEFAULT 'Requested' | Estado operativo o indicador de vigencia del registro. | ENUM: REQUESTED, APPROVED, REJECTED, COMPLETED |
| `tb_order_cancellations` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_order_cancellations`, usado para describir o gestionar el registro. | — |
| `tb_order_cancellations` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_cancellations_order` (`order_ID`)`; `KEY `idx_cancellations_user` (`requested_by`)`.

## `tb_orders`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `shipping_address_ID` → `tb_user_addresses` (`ID`); `buyer_ID` → `tb_users` (`ID`)
- Linaje entrante: `tb_order_cancellations` (order_ID); `tb_payments` (order_ID); `tb_returns` (order_ID); `tb_shipments` (order_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_orders` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_orders` | `buyer_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (buyer). | — |
| `tb_orders` | `shipping_address_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NULL; DEFAULT NULL | Referencia al registro relacionado (shipping_address). | — |
| `tb_orders` | `subtotal` | `DECIMAL(12,2)` | `12,2` | NOT NULL; DEFAULT '0.00' | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_orders` | `shipping_cost` | `DECIMAL(12,2)` | `12,2` | NOT NULL; DEFAULT '0.00' | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_orders` | `order_status` | `ENUM('PENDING','PAID','PROCESSING','SHIPPED','DELIVERED','CANCELED','RETURNED')` | `'PENDING','PAID','PROCESSING','SHIPPED','DELIVERED','CANCELED','RETURNED'` | NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, PAID, PROCESSING, SHIPPED, DELIVERED, CANCELED, RETURNED |
| `tb_orders` | `created_at` | `DATETIME` | — | UNIQUE; NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_orders`, usado para describir o gestionar el registro. | — |
| `tb_orders` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_orders_buyer_created` (`buyer_ID`,`created_at`)`; `KEY `idx_orders_address` (`shipping_address_ID`)`; `CONSTRAINT `chk_orders_amounts` CHECK (((`subtotal` >= 0) and (`shipping_cost` >= 0)))`.

## `tb_payment_methods`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tb_payments` (payment_method_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_payment_methods` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_payment_methods` | `code` | `VARCHAR(40)` | `40` | UNIQUE; NOT NULL | Atributo de negocio `code` de `tb_payment_methods`, usado para describir o gestionar el registro. | — |
| `tb_payment_methods` | `name` | `VARCHAR(100)` | `100` | NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_payment_methods` | `description` | `VARCHAR(500)` | `500` | NULL; DEFAULT NULL | Texto descriptivo asociado al registro. | — |
| `tb_payment_methods` | `is_active` | `TINYINT(1)` | `1` | UNIQUE; NOT NULL; DEFAULT '1' | Atributo de negocio `is_active` de `tb_payment_methods`, usado para describir o gestionar el registro. | — |
| `tb_payment_methods` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_payment_methods`, usado para describir o gestionar el registro. | — |
| `tb_payment_methods` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_methods_code` (`code`)`; `KEY `idx_payment_methods_active` (`is_active`)`.

## `tb_payment_transaction`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **10** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `payment_ID` → `tb_payments` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_payment_transaction` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_payment_transaction` | `payment_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (payment). | — |
| `tb_payment_transaction` | `transaction_ref` | `VARCHAR(150)` | `150` | UNIQUE; NOT NULL | Atributo de negocio `transaction_ref` de `tb_payment_transaction`, usado para describir o gestionar el registro. | — |
| `tb_payment_transaction` | `transaction_type` | `ENUM('AUTHORIZE','CAPTURE','VOID','CHARGE','REFUND')` | `'AUTHORIZE','CAPTURE','VOID','CHARGE','REFUND'` | NOT NULL | Atributo de negocio `transaction_type` de `tb_payment_transaction`, usado para describir o gestionar el registro. | ENUM: AUTHORIZE, CAPTURE, VOID, CHARGE, REFUND |
| `tb_payment_transaction` | `transaction_status` | `ENUM('PENDING','SUCCEEDED','FAILED')` | `'PENDING','SUCCEEDED','FAILED'` | NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, SUCCEEDED, FAILED |
| `tb_payment_transaction` | `amount` | `DECIMAL(12,2)` | `12,2` | NOT NULL | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_payment_transaction` | `gateway` | `VARCHAR(80)` | `80` | NULL; DEFAULT NULL | Atributo de negocio `gateway` de `tb_payment_transaction`, usado para describir o gestionar el registro. | — |
| `tb_payment_transaction` | `response_code` | `VARCHAR(80)` | `80` | NULL; DEFAULT NULL | Atributo de negocio `response_code` de `tb_payment_transaction`, usado para describir o gestionar el registro. | — |
| `tb_payment_transaction` | `created_at` | `DATETIME` | — | UNIQUE; NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_payment_transaction`, usado para describir o gestionar el registro. | — |
| `tb_payment_transaction` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_payment_transaction_ref` (`transaction_ref`)`; `KEY `idx_payment_transaction_payment_date` (`payment_ID`,`created_at`)`; `CONSTRAINT `chk_payment_transaction_amount` CHECK ((`amount` >= 0))`.

## `tb_payments`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **10** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `payment_method_ID` → `tb_payment_methods` (`ID`); `order_ID` → `tb_orders` (`ID`)
- Linaje entrante: `tb_payment_transaction` (payment_ID); `tb_refunds` (payment_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_payments` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_payments` | `order_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order). | — |
| `tb_payments` | `payment_method_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NULL; DEFAULT NULL | Referencia al registro relacionado (payment_method). | — |
| `tb_payments` | `amount` | `DECIMAL(12,2)` | `12,2` | NOT NULL | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_payments` | `currency` | `CHAR(3)` | `3` | NOT NULL; DEFAULT 'MXN' | Atributo de negocio `currency` de `tb_payments`, usado para describir o gestionar el registro. | — |
| `tb_payments` | `payment_status` | `ENUM('PENDING','AUTHORIZED','PAID','FAILED','PARTIALLYREFUNDED','REFUNDED')` | `'PENDING','AUTHORIZED','PAID','FAILED','PARTIALLYREFUNDED','REFUNDED'` | UNIQUE; NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, AUTHORIZED, PAID, FAILED, PARTIALLYREFUNDED, REFUNDED |
| `tb_payments` | `paid_at` | `DATETIME` | — | NULL; DEFAULT NULL | Atributo de negocio `paid_at` de `tb_payments`, usado para describir o gestionar el registro. | — |
| `tb_payments` | `created_at` | `DATETIME` | — | UNIQUE; NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_payments`, usado para describir o gestionar el registro. | — |
| `tb_payments` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_payments_order` (`order_ID`)`; `KEY `idx_payments_method` (`payment_method_ID`)`; `KEY `idx_payments_status_created` (`payment_status`,`created_at`)`; `CONSTRAINT `chk_payments_amount` CHECK ((`amount` >= 0))`.

## `tb_people`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **7,503** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_people` | `person_ID` | `BIGINT` | — | PK; NOT NULL; AUTO_INCREMENT | Referencia al registro relacionado (person). | — |
| `tb_people` | `user_ID` | `INT` | — | FK; UNIQUE; NULL; DEFAULT NULL | Referencia al registro relacionado (user). | — |
| `tb_people` | `courtesy_title` | `VARCHAR(20)` | `20` | NULL; DEFAULT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_people` | `given_names` | `VARCHAR(150)` | `150` | NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_people` | `family_names` | `VARCHAR(150)` | `150` | NULL; DEFAULT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_people` | `birth_date` | `DATE` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_people` | `gender` | `ENUM('HOMBRE','MUJER','PREFIERO NO DECIRLO')` | `'HOMBRE','MUJER','PREFIERO NO DECIRLO'` | NOT NULL; DEFAULT 'Prefiero no decirlo' | Atributo de negocio `gender` de `tb_people`, usado para describir o gestionar el registro. | ENUM: HOMBRE, MUJER, PREFIERO NO DECIRLO |
| `tb_people` | `country_code` | `CHAR(2)` | `2` | NULL; DEFAULT NULL | Atributo de negocio `country_code` de `tb_people`, usado para describir o gestionar el registro. | — |
| `tb_people` | `phone` | `VARCHAR(25)` | `25` | NULL; DEFAULT NULL | Atributo de negocio `phone` de `tb_people`, usado para describir o gestionar el registro. | — |
| `tb_people` | `status` | `BIT(1)` | `1` | NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tb_people` | `creation_date` | `DATETIME` | — | NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_people` | `last_update` | `DATETIME` | — | NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`person_ID`)`; `UNIQUE KEY `user_ID` (`user_ID`)`.

## `tb_products`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **7,008** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tbd_products_categories` (product_ID); `tbd_products_users_providers` (product_ID); `tbd_users_wishlist_products` (product_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_products` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_products` | `SKU` | `VARCHAR(50)` | `50` | UNIQUE; NOT NULL | Atributo de negocio `SKU` de `tb_products`, usado para describir o gestionar el registro. | — |
| `tb_products` | `name` | `VARCHAR(250)` | `250` | NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_products` | `description` | `TEXT` | — | NULL | Texto descriptivo asociado al registro. | — |
| `tb_products` | `current_price` | `DECIMAL(10,2)` | `10,2` | NOT NULL; DEFAULT '0.00' | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_products` | `current_stock` | `INT UNSIGNED` | — | NOT NULL; DEFAULT '0' | Cantidad disponible o unidades asociadas a la operación. | — |
| `tb_products` | `status` | `BIT(1)` | `1` | NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tb_products` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_products` | `last_update` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `SKU` (`SKU`)`.

## `tb_refunds`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **1** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `payment_ID` → `tb_payments` (`ID`); `return_ID` → `tb_returns` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_refunds` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_refunds` | `payment_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (payment). | — |
| `tb_refunds` | `return_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NULL; DEFAULT NULL | Referencia al registro relacionado (return). | — |
| `tb_refunds` | `amount` | `DECIMAL(12,2)` | `12,2` | NOT NULL | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tb_refunds` | `refund_status` | `ENUM('PENDING','PROCESSING','SUCCEEDED','FAILED')` | `'PENDING','PROCESSING','SUCCEEDED','FAILED'` | UNIQUE; NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, PROCESSING, SUCCEEDED, FAILED |
| `tb_refunds` | `reason` | `VARCHAR(500)` | `500` | NULL; DEFAULT NULL | Atributo de negocio `reason` de `tb_refunds`, usado para describir o gestionar el registro. | — |
| `tb_refunds` | `refunded_at` | `DATETIME` | — | NULL; DEFAULT NULL | Atributo de negocio `refunded_at` de `tb_refunds`, usado para describir o gestionar el registro. | — |
| `tb_refunds` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_refunds`, usado para describir o gestionar el registro. | — |
| `tb_refunds` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_refunds_payment` (`payment_ID`)`; `KEY `idx_refunds_return` (`return_ID`)`; `KEY `idx_refunds_status` (`refund_status`)`; `CONSTRAINT `chk_refunds_amount` CHECK ((`amount` > 0))`.

## `tb_returns`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **1** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `order_ID` → `tb_orders` (`ID`); `requested_by` → `tb_users` (`ID`)
- Linaje entrante: `tb_refunds` (return_ID); `tbd_return_items` (return_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_returns` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_returns` | `order_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order). | — |
| `tb_returns` | `requested_by` | `INT` | — | FK; UNIQUE; NOT NULL | Atributo de negocio `requested_by` de `tb_returns`, usado para describir o gestionar el registro. | — |
| `tb_returns` | `return_status` | `ENUM('REQUESTED','APPROVED','REJECTED','INTRANSIT','RECEIVED','COMPLETED')` | `'REQUESTED','APPROVED','REJECTED','INTRANSIT','RECEIVED','COMPLETED'` | UNIQUE; NOT NULL; DEFAULT 'Requested' | Estado operativo o indicador de vigencia del registro. | ENUM: REQUESTED, APPROVED, REJECTED, INTRANSIT, RECEIVED, COMPLETED |
| `tb_returns` | `reason` | `VARCHAR(500)` | `500` | NOT NULL | Atributo de negocio `reason` de `tb_returns`, usado para describir o gestionar el registro. | — |
| `tb_returns` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_returns`, usado para describir o gestionar el registro. | — |
| `tb_returns` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_returns_order` (`order_ID`)`; `KEY `idx_returns_user` (`requested_by`)`; `KEY `idx_returns_status` (`return_status`)`.

## `tb_shipments`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `order_ID` → `tb_orders` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_shipments` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_shipments` | `order_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order). | — |
| `tb_shipments` | `carrier` | `VARCHAR(100)` | `100` | NULL; DEFAULT NULL | Atributo de negocio `carrier` de `tb_shipments`, usado para describir o gestionar el registro. | — |
| `tb_shipments` | `tracking_number` | `VARCHAR(150)` | `150` | UNIQUE; NULL; DEFAULT NULL | Atributo de negocio `tracking_number` de `tb_shipments`, usado para describir o gestionar el registro. | — |
| `tb_shipments` | `shipment_status` | `ENUM('PENDING','READY','INTRANSIT','DELIVERED','LOST','RETURNED')` | `'PENDING','READY','INTRANSIT','DELIVERED','LOST','RETURNED'` | UNIQUE; NOT NULL; DEFAULT 'Pending' | Estado operativo o indicador de vigencia del registro. | ENUM: PENDING, READY, INTRANSIT, DELIVERED, LOST, RETURNED |
| `tb_shipments` | `shipped_at` | `DATETIME` | — | NULL; DEFAULT NULL | Atributo de negocio `shipped_at` de `tb_shipments`, usado para describir o gestionar el registro. | — |
| `tb_shipments` | `delivered_at` | `DATETIME` | — | NULL; DEFAULT NULL | Atributo de negocio `delivered_at` de `tb_shipments`, usado para describir o gestionar el registro. | — |
| `tb_shipments` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tb_shipments`, usado para describir o gestionar el registro. | — |
| `tb_shipments` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_shipments_tracking` (`tracking_number`)`; `KEY `idx_shipments_order` (`order_ID`)`; `KEY `idx_shipments_status` (`shipment_status`)`.

## `tb_user_addresses`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tb_orders` (shipping_address_ID); `tbd_address_components` (address_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_user_addresses` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_user_addresses` | `user_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (user). | — |
| `tb_user_addresses` | `address_label` | `VARCHAR(100)` | `100` | NOT NULL | Dato de localización usado para entrega y gestión de direcciones. | — |
| `tb_user_addresses` | `recipient_name` | `VARCHAR(150)` | `150` | NULL; DEFAULT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tb_user_addresses` | `recipient_phone` | `VARCHAR(25)` | `25` | NULL; DEFAULT NULL | Atributo de negocio `recipient_phone` de `tb_user_addresses`, usado para describir o gestionar el registro. | — |
| `tb_user_addresses` | `delivery_instructions` | `VARCHAR(500)` | `500` | NULL; DEFAULT NULL | Atributo de negocio `delivery_instructions` de `tb_user_addresses`, usado para describir o gestionar el registro. | — |
| `tb_user_addresses` | `latitude` | `DECIMAL(10,7)` | `10,7` | NULL; DEFAULT NULL | Atributo de negocio `latitude` de `tb_user_addresses`, usado para describir o gestionar el registro. | — |
| `tb_user_addresses` | `longitude` | `DECIMAL(10,7)` | `10,7` | NULL; DEFAULT NULL | Atributo de negocio `longitude` de `tb_user_addresses`, usado para describir o gestionar el registro. | — |
| `tb_user_addresses` | `is_default` | `TINYINT(1)` | `1` | NOT NULL; DEFAULT '0' | Atributo de negocio `is_default` de `tb_user_addresses`, usado para describir o gestionar el registro. | — |
| `tb_user_addresses` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tb_user_addresses` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_user_addresses` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_user_addresses` (`user_ID`)`; `CONSTRAINT `chk_coordinates` CHECK ((((`latitude` is null) and (`longitude` is null)) or ((`latitude` is not null) and (`longitude` is not null))))`; `CONSTRAINT `chk_latitude` CHECK ((`latitude` between -(90) and 90))`; `CONSTRAINT `chk_longitude` CHECK ((`longitude` between -(180) and 180))`.

## `tb_users`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **7,514** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tb_buyer_orders` (seller_ID); `tb_carts` (user_ID); `tb_order_cancellations` (requested_by); `tb_orders` (buyer_ID); `tb_people` (user_ID); `tb_returns` (requested_by); `tb_user_addresses` (user_ID); `tbd_products_users_providers` (user_ID); `tbd_user_payment_methods` (user_ID); `tbd_users_wishlist_products` (user_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tb_users` | `ID` | `INT` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tb_users` | `email` | `VARCHAR(100)` | `100` | UNIQUE; NOT NULL | Correo de contacto e identificación de la cuenta. | — |
| `tb_users` | `nick` | `VARCHAR(50)` | `50` | UNIQUE; NOT NULL | Atributo de negocio `nick` de `tb_users`, usado para describir o gestionar el registro. | — |
| `tb_users` | `password` | `VARCHAR(255)` | `255` | NOT NULL | Credencial o material derivado para autenticar la cuenta. | — |
| `tb_users` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_users` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tb_users` | `last_login` | `DATETIME` | — | NULL; DEFAULT NULL | Atributo de negocio `last_login` de `tb_users`, usado para describir o gestionar el registro. | — |
| `tb_users` | `status` | `BIT(1)` | `1` | NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `email` (`email`)`; `UNIQUE KEY `nick` (`nick`)`.

## `tbc_categories`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **100** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tbd_products_categories` (categories_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbc_categories` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tbc_categories` | `name` | `VARCHAR(120)` | `120` | UNIQUE; NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tbc_categories` | `description` | `TEXT` | — | NULL | Texto descriptivo asociado al registro. | — |
| `tbc_categories` | `sup_id_category` | `INT UNSIGNED` | — | NULL; DEFAULT NULL | Atributo de negocio `sup_id_category` de `tbc_categories`, usado para describir o gestionar el registro. | — |
| `tbc_categories` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbc_categories` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbc_categories` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `name_UNIQUE` (`name`)`.

## `tbc_payment_methods_types`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tbd_user_payment_methods` (payment_method_type_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbc_payment_methods_types` | `ID` | `INT` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tbc_payment_methods_types` | `code` | `VARCHAR(30)` | `30` | UNIQUE; NOT NULL | Atributo de negocio `code` de `tbc_payment_methods_types`, usado para describir o gestionar el registro. | — |
| `tbc_payment_methods_types` | `description` | `TEXT` | — | NOT NULL | Texto descriptivo asociado al registro. | — |
| `tbc_payment_methods_types` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbc_payment_methods_types` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbc_payment_methods_types` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `code` (`code`)`.

## `tbd_address_components`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **34** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `address_ID` → `tb_user_addresses` (`ID`); `address_ID, address_sup_ID` → `tbd_address_components` (`address_ID, ID`)
- Linaje entrante: `tbd_address_components` (address_ID, address_sup_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_address_components` | `ID` | `BIGINT UNSIGNED` | — | PK; UNIQUE; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tbd_address_components` | `address_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (address). | — |
| `tbd_address_components` | `value` | `VARCHAR(255)` | `255` | NOT NULL | Atributo de negocio `value` de `tbd_address_components`, usado para describir o gestionar el registro. | — |
| `tbd_address_components` | `component_type` | `VARCHAR(50)` | `50` | NOT NULL | Atributo de negocio `component_type` de `tbd_address_components`, usado para describir o gestionar el registro. | — |
| `tbd_address_components` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbd_address_components` | `address_sup_ID` | `BIGINT UNSIGNED` | — | FK; UNIQUE; NULL; DEFAULT NULL | Referencia al registro relacionado (address_sup). | — |
| `tbd_address_components` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_address_components` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_address_component` (`address_ID`,`ID`)`; `KEY `idx_address_parent` (`address_ID`,`address_sup_ID`)`.

## `tbd_cancellation_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **2** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `cancellation_ID` → `tb_order_cancellations` (`ID`); `order_item_ID` → `tbd_order_items` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_cancellation_items` | `cancellation_ID` | `BIGINT UNSIGNED` | — | PK; FK; NOT NULL | Referencia al registro relacionado (cancellation). | — |
| `tbd_cancellation_items` | `order_item_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order_item). | — |
| `tbd_cancellation_items` | `quantity` | `INT UNSIGNED` | — | NOT NULL | Cantidad disponible o unidades asociadas a la operación. | — |
| `tbd_cancellation_items` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tbd_cancellation_items`, usado para describir o gestionar el registro. | — |
| `tbd_cancellation_items` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`cancellation_ID`,`order_item_ID`)`; `KEY `idx_cancellation_items_order_item` (`order_item_ID`)`; `CONSTRAINT `chk_cancellation_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_cart_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **22** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `cart_ID` → `tb_carts` (`ID`); `provider_ID, product_ID` → `tbd_products_users_providers` (`user_ID, product_ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_cart_items` | `cart_ID` | `INT UNSIGNED` | — | PK; FK; NOT NULL | Referencia al registro relacionado (cart). | — |
| `tbd_cart_items` | `provider_ID` | `INT` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (provider). | — |
| `tbd_cart_items` | `product_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_cart_items` | `quantity` | `INT UNSIGNED` | — | NOT NULL; DEFAULT '1' | Cantidad disponible o unidades asociadas a la operación. | — |
| `tbd_cart_items` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tbd_cart_items`, usado para describir o gestionar el registro. | — |
| `tbd_cart_items` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`cart_ID`,`provider_ID`,`product_ID`)`; `KEY `idx_cart_items_provider_product` (`provider_ID`,`product_ID`)`; `CONSTRAINT `chk_cart_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_order_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **22** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `seller_order_ID` → `tb_buyer_orders` (`ID`); `provider_ID, product_ID` → `tbd_products_users_providers` (`user_ID, product_ID`)
- Linaje entrante: `tbd_cancellation_items` (order_item_ID); `tbd_return_items` (order_item_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_order_items` | `ID` | `INT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tbd_order_items` | `seller_order_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (seller_order). | — |
| `tbd_order_items` | `product_ID` | `INT UNSIGNED` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_order_items` | `provider_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (provider). | — |
| `tbd_order_items` | `product_name` | `VARCHAR(255)` | `255` | NOT NULL | Nombre legible usado para identificar el registro en la aplicación. | — |
| `tbd_order_items` | `quantity` | `INT UNSIGNED` | — | NOT NULL | Cantidad disponible o unidades asociadas a la operación. | — |
| `tbd_order_items` | `unit_price` | `DECIMAL(12,2)` | `12,2` | NOT NULL | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tbd_order_items` | `subtotal` | `DECIMAL(12,2)` | `12,2` | NULL | Importe monetario usado para calcular el precio, costo o total de la operación. | — |
| `tbd_order_items` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `seller_order_ID` (`seller_order_ID`)`; `KEY `idx_order_item_provider_product` (`provider_ID`,`product_ID`)`; `CONSTRAINT `tbd_order_items_chk_1` CHECK ((`quantity` > 0))`; `CONSTRAINT `tbd_order_items_chk_2` CHECK ((`unit_price` >= 0))`.

## `tbd_products_categories`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **14,626** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `categories_ID` → `tbc_categories` (`ID`); `product_ID` → `tb_products` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_products_categories` | `product_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_products_categories` | `categories_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (categories). | — |
| `tbd_products_categories` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbd_products_categories` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_products_categories` | `last_update` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`product_ID`,`categories_ID`)`; `KEY `fk_tbd_pc_category` (`categories_ID`)`; `KEY `idx_pc_producto_categoria` (`product_ID`,`categories_ID`)`.

## `tbd_products_users_providers`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **22** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `product_ID` → `tb_products` (`ID`); `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_cart_items` (provider_ID, product_ID); `tbd_order_items` (provider_ID, product_ID)

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_products_users_providers` | `user_ID` | `INT` | — | PK; FK; NOT NULL | Referencia al registro relacionado (user). | — |
| `tbd_products_users_providers` | `product_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_products_users_providers` | `type_ownership` | `ENUM('OWNER','RESELLER','DISTRIBUTOR')` | `'OWNER','RESELLER','DISTRIBUTOR'` | NULL; DEFAULT NULL | Atributo de negocio `type_ownership` de `tbd_products_users_providers`, usado para describir o gestionar el registro. | ENUM: OWNER, RESELLER, DISTRIBUTOR |
| `tbd_products_users_providers` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbd_products_users_providers` | `available_date` | `DATETIME` | — | NOT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_products_users_providers` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_products_users_providers` | `last_update` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products2` (`product_ID`)`.

## `tbd_return_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **1** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): `order_item_ID` → `tbd_order_items` (`ID`); `return_ID` → `tb_returns` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_return_items` | `return_ID` | `BIGINT UNSIGNED` | — | PK; FK; NOT NULL | Referencia al registro relacionado (return). | — |
| `tbd_return_items` | `order_item_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (order_item). | — |
| `tbd_return_items` | `quantity` | `INT UNSIGNED` | — | NOT NULL | Cantidad disponible o unidades asociadas a la operación. | — |
| `tbd_return_items` | `condition_note` | `VARCHAR(500)` | `500` | NULL; DEFAULT NULL | Atributo de negocio `condition_note` de `tbd_return_items`, usado para describir o gestionar el registro. | — |
| `tbd_return_items` | `created_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Atributo de negocio `created_at` de `tbd_return_items`, usado para describir o gestionar el registro. | — |
| `tbd_return_items` | `updated_at` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`return_ID`,`order_item_ID`)`; `KEY `idx_return_items_order_item` (`order_item_ID`)`; `CONSTRAINT `chk_return_items_quantity` CHECK ((`quantity` > 0))`.

## `tbd_user_payment_methods`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **6** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`); `payment_method_type_ID` → `tbc_payment_methods_types` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_user_payment_methods` | `ID` | `BIGINT UNSIGNED` | — | PK; NOT NULL; AUTO_INCREMENT | Identificador único del registro. | — |
| `tbd_user_payment_methods` | `user_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (user). | — |
| `tbd_user_payment_methods` | `payment_method_type_ID` | `INT` | — | FK; UNIQUE; NOT NULL | Referencia al registro relacionado (payment_method_type). | — |
| `tbd_user_payment_methods` | `provider` | `VARCHAR(60)` | `60` | UNIQUE; NOT NULL | Atributo de negocio `provider` de `tbd_user_payment_methods`, usado para describir o gestionar el registro. | — |
| `tbd_user_payment_methods` | `provider_method_ref` | `VARCHAR(255)` | `255` | UNIQUE; NOT NULL | Atributo de negocio `provider_method_ref` de `tbd_user_payment_methods`, usado para describir o gestionar el registro. | — |
| `tbd_user_payment_methods` | `label` | `VARCHAR(100)` | `100` | NULL; DEFAULT NULL | Atributo de negocio `label` de `tbd_user_payment_methods`, usado para describir o gestionar el registro. | — |
| `tbd_user_payment_methods` | `last_four` | `CHAR(4)` | `4` | NULL; DEFAULT NULL | Atributo de negocio `last_four` de `tbd_user_payment_methods`, usado para describir o gestionar el registro. | — |
| `tbd_user_payment_methods` | `is_default` | `TINYINT(1)` | `1` | NOT NULL; DEFAULT '0' | Atributo de negocio `is_default` de `tbd_user_payment_methods`, usado para describir o gestionar el registro. | — |
| `tbd_user_payment_methods` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbd_user_payment_methods` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_user_payment_methods` | `last_update` | `DATETIME` | — | NULL; DEFAULT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `UNIQUE KEY `uk_provider_method` (`provider`,`provider_method_ref`)`; `KEY `user_ID` (`user_ID`)`; `KEY `payment_method_type_ID` (`payment_method_type_ID`)`.

## `tbd_users_wishlist_products`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `product_ID` → `tb_products` (`ID`); `user_ID` → `tb_users` (`ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_users_wishlist_products` | `user_ID` | `INT` | — | PK; FK; NOT NULL | Referencia al registro relacionado (user). | — |
| `tbd_users_wishlist_products` | `product_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_users_wishlist_products` | `status` | `BIT(1)` | `1` | NOT NULL; DEFAULT b'1' | Estado operativo o indicador de vigencia del registro. | b'0'=Inactivo; b'1'=Activo (convención inferida) |
| `tbd_users_wishlist_products` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |
| `tbd_users_wishlist_products` | `last_update` | `DATETIME` | — | NOT NULL | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`user_ID`,`product_ID`)`; `KEY `fk_products3` (`product_ID`)`.

## Notas de interpretación

- Los ENUM enumeran exactamente las etiquetas textuales aceptadas por MySQL; no se inventan códigos numéricos.
- Las frecuencias son estimaciones cualitativas por función de tabla. Los conteos describen el respaldo y pueden diferir del estado actual de una instancia.
- Las claves e índices compuestos se conservan en las reglas adicionales; el linaje FK compuesto se lista como una relación por columna(s).
