/* CASO 5 - FALTA DE INVENTARIO Y CUPON
   Roles: APP_WEB/user_not_registered arma el carrito y registra el cupón;
   ADMIN/SISTEMA detecta el faltante, cancela la orden y libera el cupón.
   Correcciones.sql va primero. Copiar el user_ID impreso para la conexión admin.
*/
USE db_test_7b;

/* ============ F. CASO 5: FALTA DE INVENTARIO Y CUPON ================== */
/* BLOQUE 1 - APP_WEB con rol user_not_registered. */
SET ROLE 'user_not_registered';
SET @uid=(SELECT u.ID FROM tb_users u LEFT JOIN tb_carts c ON c.user_ID=u.ID
          WHERE c.ID IS NULL ORDER BY RAND() LIMIT 1);
INSERT INTO tb_user_addresses (user_ID,address_label,recipient_name,recipient_phone)
VALUES (@uid,'Casa QA','Usuario QA','5500000000');
SET @type=(SELECT ID FROM tbc_payment_methods_types WHERE code='GIFT_COUPON');
INSERT INTO tbd_user_payment_methods
 (user_ID,payment_method_type_ID,provider,provider_method_ref,label,last_four)
VALUES (@uid,@type,'QA-COUPON',CONCAT('QA-CUPON-',@uid),'Cupón de regalo QA',NULL);
SET @product=(SELECT ID FROM tb_products WHERE status=b'1' AND current_stock BETWEEN 0 AND 4
              ORDER BY RAND() LIMIT 1);
SET @qty=(SELECT LEAST(5,current_stock+1) FROM tb_products WHERE ID=@product);
/* Producto seleccionado necesita una unidad más que el stock: el checkout debe fallar. */
INSERT INTO tb_carts (user_ID) VALUES (@uid); SET @cart=LAST_INSERT_ID();
INSERT INTO tbd_cart_items (cart_ID,provider_ID,product_ID,quantity)
SELECT @cart,pr.user_ID,p.ID,@qty FROM tb_products p
JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID AND pr.status=b'1'
WHERE p.ID=@product ORDER BY pr.user_ID LIMIT 1;
SET @addr=(SELECT ID FROM tb_user_addresses WHERE user_ID=@uid ORDER BY ID LIMIT 1);
SELECT @uid AS user_ID;

/* BLOQUE 2 - reconectar como ADMIN/SISTEMA y copiar el user_ID anterior. */
SET @uid=0; /* user_ID */
SET @cart=(SELECT ID FROM tb_carts WHERE user_ID=@uid ORDER BY ID DESC LIMIT 1);
SET @product=(SELECT product_ID FROM tbd_cart_items WHERE cart_ID=@cart LIMIT 1);
SET @qty=(SELECT quantity FROM tbd_cart_items WHERE cart_ID=@cart AND product_ID=@product LIMIT 1);
SET @addr=(SELECT ID FROM tb_user_addresses WHERE user_ID=@uid ORDER BY ID DESC LIMIT 1);
SET @sub=(SELECT SUM(ci.quantity*p.current_price) FROM tbd_cart_items ci
          JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart);
SET @coupon=(SELECT ID FROM tb_gift_coupons WHERE code='QA-CUPON-REGALO-001'
             AND coupon_status='Available' LIMIT 1);
/* Reserva primero el cupón y crea la orden pendiente con la relación al cupón. */
UPDATE tb_gift_coupons SET coupon_status='Reserved' WHERE ID=@coupon AND coupon_status='Available';
INSERT INTO tb_orders (buyer_ID,shipping_address_ID,subtotal,shipping_cost,order_status,coupon_ID)
VALUES (@uid,@addr,@sub,0,'Pending',@coupon); SET @order=LAST_INSERT_ID();
UPDATE tb_gift_coupons SET reserved_order_ID=@order WHERE ID=@coupon;
INSERT INTO tb_order_cancellations (order_ID,requested_by,reason,cancellation_status)
VALUES (@order,@uid,'Cancelación automática: inventario insuficiente','Completed');
/* No buyer_order, order_item, pago ni salida de inventario: checkout se rechaza. */
UPDATE tb_orders SET order_status='Canceled' WHERE ID=@order;
UPDATE tb_gift_coupons SET coupon_status='Available',reserved_order_ID=NULL
WHERE ID=@coupon AND reserved_order_ID=@order;


