-- Corrección de vistas posterior a script_actualizaciones_y_faltantes.sql.
-- Ejecutar en db_test_7b después de la importación anterior.
USE `db_test_7b`;
SELECT COUNT(*) FROM information_schema.triggers;

-- Vistas de trazabilidad: 25 para las 25 tablas del esquema objetivo.
-- Las cinco vistas que ya existen en el respaldo se conservan sin recrearlas:
-- vw_trazabilidad_categorias, vw_trazabilidad_categorizacion_productos,
-- vw_trazabilidad_people, vw_trazabilidad_productos y vw_trazabilidad_usuarios.
-- Limpia únicamente las vistas vw_ecom_* creadas por la versión anterior de este script.
DROP VIEW IF EXISTS `vw_ecom_users`;
DROP VIEW IF EXISTS `vw_ecom_people`;
DROP VIEW IF EXISTS `vw_ecom_products`;
DROP VIEW IF EXISTS `vw_ecom_categories`;
DROP VIEW IF EXISTS `vw_ecom_products_categories`;
DROP VIEW IF EXISTS `vw_ecom_carts`;
DROP VIEW IF EXISTS `vw_ecom_cart_items`;
DROP VIEW IF EXISTS `vw_ecom_legacy_cart_items`;
DROP VIEW IF EXISTS `vw_ecom_orders`;
DROP VIEW IF EXISTS `vw_ecom_legacy_seller_orders`;
DROP VIEW IF EXISTS `vw_ecom_order_items`;
DROP VIEW IF EXISTS `vw_ecom_payment_methods`;
DROP VIEW IF EXISTS `vw_ecom_payment_method_types`;
DROP VIEW IF EXISTS `vw_ecom_user_payment_methods`;
DROP VIEW IF EXISTS `vw_ecom_payments`;
DROP VIEW IF EXISTS `vw_ecom_payment_transactions`;
DROP VIEW IF EXISTS `vw_ecom_refunds`;
DROP VIEW IF EXISTS `vw_ecom_returns`;
DROP VIEW IF EXISTS `vw_ecom_return_items`;
DROP VIEW IF EXISTS `vw_ecom_cancellations`;
DROP VIEW IF EXISTS `vw_ecom_cancellation_items`;
DROP VIEW IF EXISTS `vw_ecom_shipments`;
DROP VIEW IF EXISTS `vw_ecom_addresses`;
DROP VIEW IF EXISTS `vw_ecom_address_components`;
DROP VIEW IF EXISTS `vw_ecom_product_providers`;

WHERE l.table_name='tb_payments';

CREATE VIEW `vw_trazabilidad_refunds` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tb_refunds';

CREATE VIEW `vw_trazabilidad_returns` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tb_returns';

CREATE VIEW `vw_trazabilidad_shipments` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tb_shipments';

CREATE VIEW `vw_trazabilidad_user_addresses` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tb_user_addresses';

CREATE VIEW `vw_trazabilidad_payment_methods_types` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbc_payment_methods_types';

CREATE VIEW `vw_trazabilidad_address_components` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_address_components';

CREATE VIEW `vw_trazabilidad_cancellation_items` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_cancellation_items';

CREATE VIEW `vw_trazabilidad_cart_items` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_cart_items';

CREATE VIEW `vw_trazabilidad_order_items` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_order_items';

CREATE VIEW `vw_trazabilidad_products_users_providers` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_products_users_providers';

CREATE VIEW `vw_trazabilidad_return_items` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_return_items';

CREATE VIEW `vw_trazabilidad_user_payment_methods` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_user_payment_methods';

CREATE VIEW `vw_trazabilidad_users_wishlist_products` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.old') END AS old_values,
       CASE WHEN JSON_VALID(l.operation_description) THEN JSON_EXTRACT(l.operation_description,'$.new') END AS new_values
FROM tb_logs l
WHERE l.table_name='tbd_users_wishlist_products';

CREATE VIEW `vw_trazabilidad_logs` AS
SELECT l.ID AS log_id,l.table_name,l.table_operation AS operation,l.db_user,
       SUBSTRING_INDEX(l.db_user,'@',1) AS username,l.operation_description,
       l.operation_date,l.operation_status
FROM tb_logs l;

