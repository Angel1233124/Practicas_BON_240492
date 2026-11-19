/* CASO 1 - COMPRA EXITOSA
   Ejecutar Correcciones.sql una vez antes de iniciar.
   Los pasos y responsables se detallan en comentarios de este archivo.
*/
USE db_test_7b;

/* ================== B. CASO 1: COMPRA EXITOSA ======================== */
/* BLOQUE 1 - APP_WEB con rol user_not_registered. Usar correo/nick nuevos. */
SET ROLE 'user_not_registered';
CALL sp_register_new_user(
  'carlos.mendoza.qa@example.com','carlosm_qa','ClaveQA12345',
  'Sr.','Carlos','Mendoza Ruiz','1999-03-14','Hombre','MX','5512345678'
);

SET @uid = (SELECT ID FROM tb_users WHERE email='carlos.mendoza.qa@example.com');
SELECT p.ID,p.name,p.current_price,p.current_stock,p.status,pr.user_ID AS provider_ID
FROM tb_products p
JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID AND pr.status=b'1'
WHERE p.status=b'1' AND p.current_stock>=15 AND pr.available_date<=NOW()
ORDER BY p.ID LIMIT 5;

INSERT INTO tb_carts (user_ID) VALUES (@uid);
SET @cart = LAST_INSERT_ID();

/* Elegir cinco productos distintos y un proveedor disponible por producto. */
INSERT INTO tbd_cart_items (cart_ID,provider_ID,product_ID,quantity)
SELECT @cart,pr.user_ID,p.ID,ROW_NUMBER() OVER (ORDER BY p.ID)
FROM tb_products p
JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID AND pr.status=b'1'
WHERE p.status=b'1' AND p.current_stock>=15 AND pr.available_date<=NOW()
  AND pr.user_ID=(SELECT MIN(pr2.user_ID) FROM tbd_products_users_providers pr2
                  WHERE pr2.product_ID=p.ID AND pr2.status=b'1' AND pr2.available_date<=NOW())
ORDER BY p.ID LIMIT 5;

INSERT INTO tb_user_addresses
 (user_ID,address_label,recipient_name,recipient_phone,delivery_instructions,is_default)
VALUES (@uid,'Casa','Carlos Mendoza Ruiz','5512345678','Tocar el timbre',1);
SET @addr=LAST_INSERT_ID();

SET @sub=(SELECT SUM(ci.quantity*p.current_price)
          FROM tbd_cart_items ci JOIN tb_products p ON p.ID=ci.product_ID
          WHERE ci.cart_ID=@cart);
INSERT INTO tb_orders (buyer_ID,shipping_address_ID,subtotal,shipping_cost,order_status)
VALUES (@uid,@addr,@sub,99.00,'Pending');
SET @order=LAST_INSERT_ID();

INSERT INTO tb_buyer_orders (order_ID,seller_ID,subtotal,shipping_cost)
SELECT @order,ci.provider_ID,SUM(ci.quantity*p.current_price),0
FROM tbd_cart_items ci JOIN tb_products p ON p.ID=ci.product_ID
WHERE ci.cart_ID=@cart GROUP BY ci.provider_ID;

INSERT INTO tbd_order_items
 (seller_order_ID,product_ID,provider_ID,product_name,quantity,unit_price)
SELECT bo.ID,ci.product_ID,ci.provider_ID,p.name,ci.quantity,p.current_price
FROM tbd_cart_items ci JOIN tb_products p ON p.ID=ci.product_ID
JOIN tb_buyer_orders bo ON bo.order_ID=@order AND bo.seller_ID=ci.provider_ID
WHERE ci.cart_ID=@cart;

SET @type=(SELECT ID FROM tbc_payment_methods_types WHERE code='DEBIT_CARD');
INSERT INTO tbd_user_payment_methods
 (user_ID,payment_method_type_ID,provider,provider_method_ref,label,last_four,is_default)
VALUES (@uid,@type,'BBVA',CONCAT('52041650',LPAD(@uid,8,'0')),'Débito BBVA','5678',1);

/* Tras terminar registro/domicilio como APP_WEB, reconectar como APP_WEB;
   Correcciones.sql ya otorgó buyer.
   Reconectar como app_web y rehacer variables de sesión para este bloque. */
SET @uid=(SELECT ID FROM tb_users WHERE email='carlos.mendoza.qa@example.com');
SET @method=(SELECT ID FROM tb_payment_methods WHERE code='DEBIT_CARD');
/* Correcciones.sql ya otorgó buyer a app_web. */
SET ROLE 'buyer';
SET @order=(SELECT ID FROM tb_orders WHERE buyer_ID=@uid ORDER BY ID DESC LIMIT 1);
SET @amount=(SELECT subtotal+shipping_cost FROM tb_orders WHERE ID=@order);
INSERT INTO tb_payments (order_ID,payment_method_ID,amount,currency,payment_status)
VALUES (@order,@method,@amount,'MXN','Pending');
SET @pay=LAST_INSERT_ID();

/* SISTEMA: reconectar como administrador; las variables @... son por sesión.
   Rehidratar los identificadores antes de ejecutar las siguientes sentencias. */
SET @uid=(SELECT ID FROM tb_users WHERE email='carlos.mendoza.qa@example.com');
SET @order=(SELECT ID FROM tb_orders WHERE buyer_ID=@uid ORDER BY ID DESC LIMIT 1);
SET @pay=(SELECT ID FROM tb_payments WHERE order_ID=@order ORDER BY ID DESC LIMIT 1);
SET @amount=(SELECT amount FROM tb_payments WHERE ID=@pay);
INSERT INTO tb_payment_transaction
 (payment_ID,transaction_ref,transaction_type,transaction_status,amount,gateway,response_code)
VALUES (@pay,CONCAT('QA1-TXN-',@pay),'Charge','Succeeded',@amount,'BBVA-SIM','00');
UPDATE tb_payments SET payment_status='Paid',paid_at=NOW() WHERE ID=@pay;
UPDATE tb_orders SET order_status='Processing' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Accepted' WHERE order_ID=@order;
UPDATE tb_products p JOIN
 (SELECT product_ID,SUM(quantity) qty FROM tbd_order_items oi
  JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID WHERE bo.order_ID=@order GROUP BY product_ID) x
 ON x.product_ID=p.ID SET p.current_stock=p.current_stock-x.qty;
INSERT INTO tb_shipments (order_ID,carrier,tracking_number,shipment_status,shipped_at)
VALUES (@order,'Estafeta',CONCAT('QA1-',@order),'InTransit',NOW());
SET @ship=LAST_INSERT_ID();
UPDATE tb_shipments SET shipment_status='Delivered',delivered_at=NOW() WHERE ID=@ship;
UPDATE tb_orders SET order_status='Delivered' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Delivered' WHERE order_ID=@order;


