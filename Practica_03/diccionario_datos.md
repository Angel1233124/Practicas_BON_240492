# Diccionario de datos — `db_test_7b`

## Alcance y procedencia

Esquema derivado del catálogo Archify generado desde `Respaldos/respaldo 22-10.sql` (MySQL 8.0.36). Los conteos representan las tuplas INSERT del respaldo, no una consulta en vivo. Tipos, longitudes, nulabilidad, defaults y claves provienen del DDL; las descripciones de negocio se infieren de nombres y relaciones cuando no hay comentarios SQL.

## Resumen

- Tablas: 15; columnas: 112; claves foráneas: 19.

## `tb_buyer_orders`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **0** (tuplas INSERT).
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

- Registros en el respaldo: **0** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_carts_items` (cart_ID)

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

- Registros en el respaldo: **9,643** (tuplas INSERT).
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

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `idx_logs_tabla_operacion` (`table_name`,`table_operation`)`.

## `tb_products`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **5,008** (tuplas INSERT).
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

## `tb_user_addresses`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **0** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_address_components` (address_ID)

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

- Registros en el respaldo: **11** (tuplas INSERT).
- Frecuencia estimada: Lectura alta; escrituras ocasionales de administración/catálogo.
- Relaciones explícitas (FK salientes): Ninguna.
- Linaje entrante: `tb_buyer_orders` (seller_ID); `tb_carts` (user_ID); `tb_user_addresses` (user_ID); `tbd_products_users_providers` (user_ID); `tbd_user_payment_methods` (user_ID); `tbd_users_wishlist_products` (user_ID)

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

- Registros en el respaldo: **0** (tuplas INSERT).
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

- Registros en el respaldo: **0** (tuplas INSERT).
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

## `tbd_carts_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **0** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `cart_ID` → `tb_carts` (`ID`); `provider_ID` → `tbd_products_users_providers` (`user_ID`); `product_ID` → `tbd_products_users_providers` (`product_ID`)
- Linaje entrante: Ninguna FK declarada.

| Tabla | Nombre del Campo | Tipo de Dato exacto | Longitud / Precisión | Restricciones | Descripción detallada y funcional | Valores permitidos o Enumerados |
|---|---|---|---|---|---|---|
| `tbd_carts_items` | `cart_ID` | `INT UNSIGNED` | — | PK; FK; NOT NULL | Referencia al registro relacionado (cart). | — |
| `tbd_carts_items` | `provider_ID` | `INT` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (provider). | — |
| `tbd_carts_items` | `product_ID` | `INT UNSIGNED` | — | PK; FK; UNIQUE; NOT NULL | Referencia al registro relacionado (product). | — |
| `tbd_carts_items` | `quantity` | `INT UNSIGNED` | — | NOT NULL; DEFAULT '1' | Cantidad disponible o unidades asociadas a la operación. | — |
| `tbd_carts_items` | `creation_date` | `DATETIME` | — | NOT NULL; DEFAULT CURRENT_TIMESTAMP | Marca temporal para ordenar, auditar o controlar el ciclo de vida del registro. | — |

**Índices y reglas adicionales:** `PRIMARY KEY (`cart_ID`,`provider_ID`,`product_ID`)`; `KEY `provider_ID` (`provider_ID`)`; `KEY `product_ID` (`product_ID`)`; `CONSTRAINT `chk_cart_quantity` CHECK ((`quantity` > 0))`.

## `tbd_order_items`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **0** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `seller_order_ID` → `tb_buyer_orders` (`ID`); `product_ID` → `tbd_products_users_providers` (`product_ID`); `provider_ID` → `tbd_products_users_providers` (`user_ID`)
- Linaje entrante: Ninguna FK declarada.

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

**Índices y reglas adicionales:** `PRIMARY KEY (`ID`)`; `KEY `seller_order_ID` (`seller_order_ID`)`; `KEY `product_ID` (`product_ID`)`; `KEY `provider_ID` (`provider_ID`)`; `CONSTRAINT `tbd_order_items_chk_1` CHECK ((`quantity` > 0))`; `CONSTRAINT `tbd_order_items_chk_2` CHECK ((`unit_price` >= 0))`.

## `tbd_products_categories`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **4,494** (tuplas INSERT).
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

- Registros en el respaldo: **0** (tuplas INSERT).
- Frecuencia estimada: Escritura operativa con lecturas de seguimiento.
- Relaciones explícitas (FK salientes): `product_ID` → `tb_products` (`ID`); `user_ID` → `tb_users` (`ID`)
- Linaje entrante: `tbd_carts_items` (provider_ID); `tbd_carts_items` (product_ID); `tbd_order_items` (product_ID); `tbd_order_items` (provider_ID)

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

## `tbd_user_payment_methods`

### Metadatos de Rendimiento y Volumen

- Registros en el respaldo: **0** (tuplas INSERT).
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

- Registros en el respaldo: **0** (tuplas INSERT).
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
