/* CASO 4 - MISMO PROVEEDOR Y RECOLECCION
   Roles: APP_WEB/user_not_registered crea carrito, dirección y método SPEI;
   APP_WEB/buyer registra el pago; ADMIN/SISTEMA procesa la orden, inventario
   y entrega en el punto. Correcciones.sql va primero. Copiar IDs al cambiar
   de conexión.
*/
USE db_test_7b;

/* ======== E. CASO 4: MISMO PROVEEDOR Y PUNTO DE RECOLECCION ========== */
/* BLOQUE 1 - APP_WEB con rol user_not_registered. */
SET ROLE 'user_not_registered';
SET @uid=(SELECT u.ID FROM tb_users u LEFT JOIN tb_carts c ON c.user_ID=u.ID
          WHERE c.ID IS NULL ORDER BY RAND() LIMIT 1);
INSERT INTO tb_carts (user_ID) VALUES (@uid); SET @cart=LAST_INSERT_ID();
SET @provider=(SELECT pr.user_ID FROM tbd_products_users_providers pr
               JOIN tb_products p ON p.ID=pr.product_ID
               WHERE pr.status=b'1' AND pr.available_date<=NOW() AND p.status=b'1' AND p.current_stock>=3
               GROUP BY pr.user_ID HAVING COUNT(DISTINCT p.ID)>=3 ORDER BY RAND() LIMIT 1);
INSERT INTO tbd_cart_items (cart_ID,provider_ID,product_ID,quantity)
SELECT @cart,@provider,p.ID,1+FLOOR(RAND()*3)
FROM tb_products p JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID AND pr.user_ID=@provider
WHERE p.status=b'1' AND p.current_stock>=3 AND pr.status=b'1' AND pr.available_date<=NOW()
ORDER BY RAND() LIMIT 3;
INSERT INTO tb_user_addresses (user_ID,address_label,recipient_name,recipient_phone,delivery_instructions)
VALUES (@uid,'Casa','Usuario QA','5500000000','Domicilio habitual'); SET @addr=LAST_INSERT_ID();
SET @sub=(SELECT SUM(ci.quantity*p.current_price) FROM tbd_cart_items ci
          JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart);
INSERT INTO tb_orders (buyer_ID,shipping_address_ID,subtotal,shipping_cost,order_status)
VALUES (@uid,@addr,@sub,99,'Pending'); SET @order=LAST_INSERT_ID();
INSERT INTO tb_buyer_orders (order_ID,seller_ID,subtotal,shipping_cost)
SELECT @order,@provider,@sub,0;
INSERT INTO tbd_order_items (seller_order_ID,product_ID,provider_ID,product_name,quantity,unit_price)
SELECT (SELECT ID FROM tb_buyer_orders WHERE order_ID=@order),ci.product_ID,ci.provider_ID,p.name,ci.quantity,p.current_price
FROM tbd_cart_items ci JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart;
SET @type=(SELECT ID FROM tbc_payment_methods_types WHERE code='SPEI');
INSERT INTO tbd_user_payment_methods (user_ID,payment_method_type_ID,provider,provider_method_ref,label,last_four)
VALUES (@uid,@type,'SPEI-SIM',CONCAT('01234567',LPAD(@uid,8,'0')),'SPEI QA','2345');
/* Se interpreta "un solo pago en efectivo" como un único pago por el total;
   el método usado para liquidarlo es SPEI, como indica el caso. */
SET @method=(SELECT ID FROM tb_payment_methods WHERE code='SPEI');
/* BLOQUE 2 - APP_WEB activa buyer para registrar el pago único. */
SET ROLE 'buyer';
INSERT INTO tb_payments (order_ID,payment_method_ID,amount,currency,payment_status)
VALUES (@order,@method,@sub+99,'MXN','Paid'); SET @pay=LAST_INSERT_ID();
SELECT @uid AS user_ID,@order AS order_ID,@pay AS payment_ID;

/* BLOQUE 3 - reconectar como ADMIN/SISTEMA; reemplazar los 0 por IDs impresos. */
SET @uid=0;   /* user_ID */
SET @order=0; /* order_ID */
SET @pay=0;   /* payment_ID */
INSERT INTO tb_payment_transaction
 (payment_ID,transaction_ref,transaction_type,transaction_status,amount,gateway,response_code)
VALUES (@pay,CONCAT('QA4-PAY-',@pay),'Charge','Succeeded',@sub+99,'SPEI-SIM','00');
UPDATE tb_orders SET order_status='Processing' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Accepted' WHERE order_ID=@order;
UPDATE tb_products p JOIN
 (SELECT oi.product_ID,SUM(oi.quantity) qty FROM tbd_order_items oi
  JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID WHERE bo.order_ID=@order GROUP BY oi.product_ID) x
 ON x.product_ID=p.ID SET p.current_stock=p.current_stock-x.qty;
SET @point=(SELECT ID FROM tbc_pickup_points WHERE status=b'1' ORDER BY ID LIMIT 1);
INSERT INTO tb_shipments (order_ID,carrier,tracking_number,shipment_status,shipped_at,pickup_point_ID)
VALUES (@order,'Recolección',CONCAT('QA4-',@order),'Ready',NOW(),@point);
/* El cliente recoge: marcar entrega únicamente al confirmar la recolección. */
UPDATE tb_shipments SET shipment_status='Delivered',delivered_at=NOW() WHERE order_ID=@order;
UPDATE tb_orders SET order_status='Delivered' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Delivered' WHERE order_ID=@order;


