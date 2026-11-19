/* CASO 2 - RECLAMO Y REENVIO
   Roles: APP_WEB/user_not_registered crea la compra y domicilio; APP_WEB/buyer
   registra las seis cuotas; ADMIN/SISTEMA autoriza, descuenta inventario,
   envía y procesa la devolución y el reenvío.
   Ejecutar Correcciones.sql antes. Cambiar de conexión donde se indica y
   copiar los IDs que imprime el bloque de APP_WEB.
*/
USE db_test_7b;

/* ================== C. CASO 2: RECLAMO Y REENVIO ===================== */
/* BLOQUE 1 - APP_WEB con rol user_not_registered. */
SET ROLE 'user_not_registered';
/* Usuario registrado elegido al azar y sin carrito previo. */
SET @uid=(SELECT u.ID FROM tb_users u LEFT JOIN tb_carts c ON c.user_ID=u.ID
          WHERE c.ID IS NULL ORDER BY RAND() LIMIT 1);
INSERT INTO tb_carts (user_ID) VALUES (@uid); SET @cart=LAST_INSERT_ID();
INSERT INTO tbd_cart_items (cart_ID,provider_ID,product_ID,quantity)
SELECT @cart,pr.user_ID,p.ID,1+FLOOR(RAND()*5)
FROM tb_products p JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID
 AND pr.user_ID=(SELECT MIN(pr2.user_ID) FROM tbd_products_users_providers pr2
                 WHERE pr2.product_ID=p.ID AND pr2.status=b'1' AND pr2.available_date<=NOW())
WHERE p.status=b'1' AND p.current_stock>=5 AND pr.status=b'1' AND pr.available_date<=NOW()
ORDER BY RAND() LIMIT 10;
INSERT INTO tb_user_addresses (user_ID,address_label,recipient_name,recipient_phone,delivery_instructions)
VALUES (@uid,'Trabajo','Usuario QA','5500000000','Entregar en recepción');
SET @addr=LAST_INSERT_ID();
SET @sub=(SELECT SUM(ci.quantity*p.current_price) FROM tbd_cart_items ci
          JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart);
INSERT INTO tb_orders (buyer_ID,shipping_address_ID,subtotal,shipping_cost,order_status)
VALUES (@uid,@addr,@sub,99,'Pending'); SET @order=LAST_INSERT_ID();
INSERT INTO tb_buyer_orders (order_ID,seller_ID,subtotal,shipping_cost)
SELECT @order,ci.provider_ID,SUM(ci.quantity*p.current_price),0 FROM tbd_cart_items ci
JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart GROUP BY ci.provider_ID;
INSERT INTO tbd_order_items (seller_order_ID,product_ID,provider_ID,product_name,quantity,unit_price)
SELECT bo.ID,ci.product_ID,ci.provider_ID,p.name,ci.quantity,p.current_price
FROM tbd_cart_items ci JOIN tb_products p ON p.ID=ci.product_ID
JOIN tb_buyer_orders bo ON bo.order_ID=@order AND bo.seller_ID=ci.provider_ID WHERE ci.cart_ID=@cart;
SET @type=(SELECT ID FROM tbc_payment_methods_types WHERE code='CREDIT_CARD');
INSERT INTO tbd_user_payment_methods (user_ID,payment_method_type_ID,provider,provider_method_ref,label,last_four)
VALUES (@uid,@type,'VISA-SIM',CONCAT('41111111',LPAD(@uid,8,'0')),'Crédito QA','1111');
SET @method=(SELECT ID FROM tb_payment_methods WHERE code='CREDIT_CARD');
/* BLOQUE 2 - APP_WEB activa buyer para registrar los pagos. */
SET ROLE 'buyer';
/* Seis mensualidades: cinco autorizadas y la sexta rechazada por límite. */
INSERT INTO tb_payments (order_ID,payment_method_ID,amount,currency,payment_status)
SELECT @order,@method,
       IF(n<6,ROUND((@sub+99)/6,2),(@sub+99)-(ROUND((@sub+99)/6,2)*5)),
       'MXN',IF(n<6,'Authorized','Failed')
FROM (SELECT 1 n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6) installments;
SELECT @uid AS user_ID,@order AS order_ID;
/* BLOQUE 3 - reconectar como ADMIN/SISTEMA. Reemplazar 0 por los IDs impresos. */
SET @uid=0;   /* user_ID */
SET @order=0; /* order_ID */
INSERT INTO tb_payment_transaction
 (payment_ID,transaction_ref,transaction_type,transaction_status,amount,gateway,response_code)
SELECT ID,CONCAT('QA2-INST-',ID),'Authorize',IF(payment_status='Failed','Failed','Succeeded'),amount,
       'CREDIT-SIM',IF(payment_status='Failed','LIMIT_EXCEEDED','00')
FROM tb_payments WHERE order_ID=@order ORDER BY ID DESC LIMIT 6;
/* El escenario plantea entrega pese al último cobro rechazado: estado explícito de prueba. */
UPDATE tb_orders SET order_status='Processing' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Accepted' WHERE order_ID=@order;
UPDATE tb_products p JOIN
 (SELECT oi.product_ID,SUM(oi.quantity) qty FROM tbd_order_items oi
  JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID WHERE bo.order_ID=@order GROUP BY oi.product_ID) x
 ON x.product_ID=p.ID SET p.current_stock=p.current_stock-x.qty;
INSERT INTO tb_shipments (order_ID,carrier,tracking_number,shipment_status,shipped_at)
VALUES (@order,'Estafeta',CONCAT('QA2-',@order),'Delivered',NOW());
SET @ship=LAST_INSERT_ID();
/* El cliente reclama el primer artículo recibido como dañado; el sistema aprueba y reenvía. */
INSERT INTO tb_returns (order_ID,requested_by,return_status,reason)
VALUES (@order,@uid,'Approved','Producto dañado al recibirlo'); SET @return=LAST_INSERT_ID();
INSERT INTO tbd_return_items (return_ID,order_item_ID,quantity,condition_note)
SELECT @return,ID,1,'Dañado; solicitar reemplazo'
FROM tbd_order_items oi JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID
WHERE bo.order_ID=@order ORDER BY oi.ID LIMIT 1;
INSERT INTO tb_shipments (order_ID,carrier,tracking_number,shipment_status,shipped_at,replacement_for_return_ID)
VALUES (@order,'Estafeta',CONCAT('QA2-RE-',@order),'Delivered',NOW(),@return);
UPDATE tb_returns SET return_status='Completed' WHERE ID=@return;
UPDATE tb_buyer_orders SET fulfillment_status='Delivered' WHERE order_ID=@order;
UPDATE tb_orders SET order_status='Delivered' WHERE ID=@order;


