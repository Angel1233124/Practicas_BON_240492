USE db_test_7b;

/* Tipos de método de pago para los 5 casos */
INSERT INTO tbc_payment_methods_types (code, description) VALUES
('DEBIT_CARD',  'Tarjeta de débito'),
('CREDIT_CARD', 'Tarjeta de crédito'),
('SPIN',        'Tarjeta digital Spin'),
('SPEI',        'Transferencia SPEI'),
('GIFT_COUPON', 'Cupón de regalo');

/* Catálogo general de métodos de pago (lo usa tb_payments) */
INSERT INTO tb_payment_methods (code, name, description) VALUES
('DEBIT_CARD',  'Tarjeta de débito',  'Pago con tarjeta de débito'),
('CREDIT_CARD', 'Tarjeta de crédito', 'Pago con tarjeta de crédito'),
('SPIN',        'Spin',               'Tarjeta digital Spin'),
('SPEI',        'SPEI',               'Transferencia interbancaria'),
('GIFT_COUPON', 'Cupón de regalo',    'Cupón de regalo');

/* Proveedores: 5 usuarios existentes (ids 5 a 9) como dueños de productos.
   Cada producto activo se asigna a un proveedor según su id (5 grupos). */
INSERT INTO tbd_products_users_providers (user_ID, product_ID, type_ownership, available_date)
SELECT 5 + (p.ID MOD 5), p.ID, 'Owner', NOW()
FROM tb_products p
WHERE p.status = b'1';

/* Verificación */
SELECT COUNT(*) AS proveedores_asignados FROM tbd_products_users_providers;
SELECT * FROM tbc_payment_methods_types;