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