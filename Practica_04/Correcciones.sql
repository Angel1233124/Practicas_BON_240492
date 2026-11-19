/* CORRECCIONES GENERALES: ejecutar antes de cualquier caso.
   Este archivo incluye la preparación de cuentas/roles y la migración del esquema.
   Migración de esquema de una sola ejecución. Hacer respaldo antes.
*/
USE db_test_7b;

/* PASO 1: cuentas, roles y permisos. Este bloque recrea cuentas mediante DROP USER. */
USE db_test_7b;

DROP USER IF EXISTS 'marco.ramirez'@'%';
DROP USER IF EXISTS 'jessica.cruz'@'%';
DROP USER IF EXISTS 'luis.hernandez'@'%';
DROP USER IF EXISTS 'mayra.ceron'@'%';
DROP USER IF EXISTS 'dorian.barrios'@'%';

CREATE USER 'marco.ramirez'@'%' IDENTIFIED BY 'querty123';
CREATE USER 'luis.hernandez'@'%' IDENTIFIED BY '240492';
CREATE USER 'jessica.cruz'@'%' IDENTIFIED BY '240491';
CREATE USER 'mayra.ceron'@'%' IDENTIFIED BY '240001';
CREATE USER 'dorian.barrios'@'%' IDENTIFIED BY '240065';

CREATE USER IF NOT EXISTS 'app_web'@'%' IDENTIFIED BY 'web123';
CREATE USER IF NOT EXISTS 'app_mobile'@'%' IDENTIFIED BY 'mobile123';

GRANT ALL PRIVILEGES ON *.* TO 'luis.hernandez'@'%';
GRANT SELECT, UPDATE, INSERT, DELETE ON db_test_7b.* TO 'jessica.cruz'@'%';

CREATE ROLE IF NOT EXISTS 'superadmin';
CREATE ROLE IF NOT EXISTS 'admin';
CREATE ROLE IF NOT EXISTS 'seller';
CREATE ROLE IF NOT EXISTS 'buyer';
CREATE ROLE IF NOT EXISTS 'guest';
CREATE ROLE IF NOT EXISTS 'support';
CREATE ROLE IF NOT EXISTS 'common';
CREATE ROLE IF NOT EXISTS 'user_not_registered';

GRANT ALL PRIVILEGES ON *.* TO 'superadmin';

GRANT ALL PRIVILEGES ON db_test_7b.* TO 'admin';

GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_users TO 'support';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_products TO 'support';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_products TO 'seller';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test_7b.tbc_categories TO 'support';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test_7b.tbd_products_categories TO 'support';

GRANT INSERT ON db_test_7b.tb_users TO 'user_not_registered';
GRANT INSERT ON db_test_7b.tb_people TO 'user_not_registered';
GRANT SELECT ON db_test_7b.tb_users TO 'user_not_registered';
GRANT EXECUTE ON PROCEDURE db_test_7b.sp_register_new_user TO 'user_not_registered';
GRANT SELECT ON db_test_7b.tb_products TO 'user_not_registered';
GRANT SELECT ON db_test_7b.tbd_products_users_providers TO 'user_not_registered';
GRANT SELECT ON db_test_7b.tbc_payment_methods_types TO 'user_not_registered';
GRANT SELECT ON db_test_7b.tb_payment_methods TO 'user_not_registered';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_carts TO 'user_not_registered';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test_7b.tbd_cart_items TO 'user_not_registered';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_orders TO 'user_not_registered';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_buyer_orders TO 'user_not_registered';
GRANT SELECT, INSERT ON db_test_7b.tbd_order_items TO 'user_not_registered';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_user_addresses TO 'user_not_registered';
GRANT SELECT, INSERT ON db_test_7b.tbd_user_payment_methods TO 'user_not_registered';

GRANT SELECT ON db_test_7b.tb_products TO 'buyer';
GRANT SELECT ON db_test_7b.tb_people TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tb_payments TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tb_payment_transaction TO 'buyer';
GRANT SELECT ON db_test_7b.tb_shipments TO 'buyer';
GRANT SELECT ON db_test_7b.tb_orders TO 'buyer';
GRANT SELECT ON db_test_7b.tb_buyer_orders TO 'buyer';
GRANT SELECT ON db_test_7b.tbd_order_items TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tb_returns TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tbd_return_items TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tb_order_cancellations TO 'buyer';
GRANT SELECT, INSERT ON db_test_7b.tbd_cancellation_items TO 'buyer';

GRANT 'superadmin' TO 'luis.hernandez'@'%';
GRANT 'support' TO 'dorian.barrios'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
GRANT 'seller' TO 'jessica.cruz'@'%';
GRANT 'seller' TO 'mayra.ceron'@'%';
GRANT 'user_not_registered' TO 'app_web'@'%';
GRANT 'user_not_registered' TO 'app_mobile'@'%';

SET DEFAULT ROLE 'admin' TO 'marco.ramirez'@'%';
SET DEFAULT ROLE 'seller' TO 'mayra.ceron'@'%';
SET DEFAULT ROLE 'support' TO 'dorian.barrios'@'%';
SET DEFAULT ROLE 'seller' TO 'jessica.cruz'@'%';
SET DEFAULT ROLE 'user_not_registered' TO 'app_web'@'%';
SET DEFAULT ROLE 'user_not_registered' TO 'app_mobile'@'%';

FLUSH PRIVILEGES;
/* ====================== A. MIGRACION DEL ESQUEMA ====================== */

CREATE TABLE tb_gift_coupons (
  ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(80) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  coupon_status ENUM('Available','Reserved','Redeemed','Expired') NOT NULL DEFAULT 'Available',
  reserved_order_ID INT UNSIGNED DEFAULT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ID),
  UNIQUE KEY uk_gift_coupon_code (code),
  CONSTRAINT chk_gift_coupon_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE TABLE tbc_pickup_points (
  ID BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(120) NOT NULL,
  address_text VARCHAR(500) NOT NULL,
  status BIT(1) NOT NULL DEFAULT b'1',
  PRIMARY KEY (ID)
) ENGINE=InnoDB;

ALTER TABLE tb_orders
  ADD COLUMN coupon_ID BIGINT UNSIGNED DEFAULT NULL,
  ADD CONSTRAINT fk_orders_coupon FOREIGN KEY (coupon_ID) REFERENCES tb_gift_coupons (ID);

ALTER TABLE tb_gift_coupons
  ADD CONSTRAINT fk_coupon_reserved_order FOREIGN KEY (reserved_order_ID) REFERENCES tb_orders (ID);

ALTER TABLE tb_buyer_orders
  ADD COLUMN order_ID INT UNSIGNED DEFAULT NULL,
  ADD KEY idx_buyer_orders_order (order_ID),
  ADD UNIQUE KEY uk_buyer_order_seller (order_ID,seller_ID),
  ADD CONSTRAINT fk_buyer_orders_order FOREIGN KEY (order_ID) REFERENCES tb_orders (ID);

ALTER TABLE tb_shipments
  ADD COLUMN pickup_point_ID BIGINT UNSIGNED DEFAULT NULL,
  ADD COLUMN replacement_for_return_ID BIGINT UNSIGNED DEFAULT NULL,
  ADD CONSTRAINT fk_shipments_pickup_point FOREIGN KEY (pickup_point_ID) REFERENCES tbc_pickup_points (ID),
  ADD CONSTRAINT fk_shipments_replacement_return FOREIGN KEY (replacement_for_return_ID) REFERENCES tb_returns (ID);

ALTER TABLE tb_refunds
  ADD COLUMN cancellation_ID BIGINT UNSIGNED DEFAULT NULL,
  ADD CONSTRAINT fk_refunds_cancellation FOREIGN KEY (cancellation_ID) REFERENCES tb_order_cancellations (ID);

/* Datos de catálogo de prueba. Los números en los casos son sintéticos. */
INSERT INTO tbc_payment_methods_types (code, description)
VALUES ('DEBIT_CARD','Tarjeta de débito simulada'),
       ('CREDIT_CARD','Tarjeta de crédito simulada'),
       ('SPIN','Tarjeta digital Spin simulada'),
       ('CASH','Pago en efectivo simulado'),
       ('SPEI','Transferencia SPEI simulada'),
       ('GIFT_COUPON','Cupón de regalo')
ON DUPLICATE KEY UPDATE description=VALUES(description);

INSERT INTO tb_payment_methods (code, name, description)
VALUES ('DEBIT_CARD','Tarjeta de débito','Método simulado'),
       ('CREDIT_CARD','Tarjeta de crédito','Método simulado'),
       ('SPIN','Tarjeta digital Spin','Método simulado'),
       ('CASH','Efectivo','Método simulado'),
       ('SPEI','Transferencia SPEI','Método simulado'),
       ('GIFT_COUPON','Cupón de regalo','Método simulado')
ON DUPLICATE KEY UPDATE name=VALUES(name), description=VALUES(description);

INSERT INTO tbc_pickup_points (name, address_text)
VALUES ('Punto de recolección Centro','Av. Ejemplo 100, Centro');

INSERT INTO tb_gift_coupons (code, amount)
VALUES ('QA-CUPON-REGALO-001',500.00)
ON DUPLICATE KEY UPDATE code=VALUES(code);

/* Si los roles se preparan con remotes_users_privileges_creation.sql,
   conservar sus concesiones. El sistema ejecuta los cambios de inventario,
   devoluciones, cancelaciones, reembolsos y envíos. */



/* Allow buyer role on both application connections. */
GRANT 'buyer' TO 'app_web'@'%';
GRANT 'buyer' TO 'app_mobile'@'%';
