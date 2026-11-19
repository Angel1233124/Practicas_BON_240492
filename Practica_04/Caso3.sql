/* CASO 3 - CANCELACION PARCIAL Y REEMBOLSO
   Roles: APP_WEB/user_not_registered arma el pedido; APP_WEB/buyer registra
   el pago; ADMIN/SISTEMA autoriza, cancela una unidad, ajusta saldos e
   inventario y procesa el reembolso/envío. Correcciones.sql va primero.
   Copiar los IDs que imprime APP_WEB al reconectar como ADMIN.
*/
USE db_test_7b;

/* ======== D. CASO 3: CANCELACION PARCIAL Y REEMBOLSO PARCIAL ========== */
/* BLOQUE 1 - APP_WEB; rol user_not_registered. */
SET ROLE 'user_not_registered';
SET @uid=(SELECT u.ID FROM tb_users u LEFT JOIN tb_carts c ON c.user_ID=u.ID
          WHERE c.ID IS NULL ORDER BY RAND() LIMIT 1);
INSERT INTO tb_carts (user_ID) VALUES (@uid); SET @cart=LAST_INSERT_ID();
/* Tres productos activos de una misma categoría, stock suficiente. */
SET @cat=(SELECT pc.categories_ID FROM tbd_products_categories pc
          JOIN tb_products p ON p.ID=pc.product_ID
          WHERE pc.status=b'1' AND p.status=b'1' AND p.current_stock>=10
          GROUP BY pc.categories_ID HAVING COUNT(DISTINCT p.ID)>=3 ORDER BY RAND() LIMIT 1);
INSERT INTO tbd_cart_items (cart_ID,provider_ID,product_ID,quantity)
SELECT @cart,pr.user_ID,p.ID,1+FLOOR(RAND()*10)
FROM tb_products p JOIN tbd_products_categories pc ON pc.product_ID=p.ID AND pc.categories_ID=@cat
JOIN tbd_products_users_providers pr ON pr.product_ID=p.ID AND pr.status=b'1' AND pr.available_date<=NOW()
 AND pr.user_ID=(SELECT MIN(pr2.user_ID) FROM tbd_products_users_providers pr2
                 WHERE pr2.product_ID=p.ID AND pr2.status=b'1')
WHERE p.status=b'1' AND p.current_stock>=10 ORDER BY RAND() LIMIT 3;
INSERT INTO tb_user_addresses (user_ID,address_label,recipient_name,recipient_phone,delivery_instructions)
VALUES (@uid,'Casa Papás','Usuario QA','5500000000','Entregar en domicilio familiar');
SET @addr=LAST_INSERT_ID();
SET @sub=(SELECT SUM(ci.quantity*p.current_price) FROM tbd_cart_items ci
          JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart);
INSERT INTO tb_orders (buyer_ID,shipping_address_ID,subtotal,shipping_cost,order_status)
VALUES (@uid,@addr,@sub,99,'Pending'); SET @order=LAST_INSERT_ID();
INSERT INTO tb_buyer_orders (order_ID,seller_ID,subtotal,shipping_cost)
SELECT @order,ci.provider_ID,SUM(ci.quantity*p.current_price),0 FROM tbd_cart_items ci
JOIN tb_products p ON p.ID=ci.product_ID WHERE ci.cart_ID=@cart GROUP BY ci.provider_ID;
INSERT INTO tbd_order_items (seller_order_ID,product_ID,provider_ID,product_name,quantity,unit_price)
SELECT bo.ID,ci.product_ID,ci.provider_ID,p.name,ci.quantity,p.current_price FROM tbd_cart_items ci
JOIN tb_products p ON p.ID=ci.product_ID JOIN tb_buyer_orders bo
ON bo.order_ID=@order AND bo.seller_ID=ci.provider_ID WHERE ci.cart_ID=@cart;
SET @type=(SELECT ID FROM tbc_payment_methods_types WHERE code='SPIN');
INSERT INTO tbd_user_payment_methods (user_ID,payment_method_type_ID,provider,provider_method_ref,label,last_four)
VALUES (@uid,@type,'SPIN-SIM',CONCAT('55554444',LPAD(@uid,8,'0')),'Spin QA','2222');
/* El método Spin queda registrado; el caso pide liquidar en efectivo en un pago. */
SET @method=(SELECT ID FROM tb_payment_methods WHERE code='CASH');
/* BLOQUE 2 - APP_WEB cambia al rol buyer para insertar el pago único. */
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
VALUES (@pay,CONCAT('QA3-PAY-',@pay),'Charge','Succeeded',@sub+99,'CASH-SIM','00');
UPDATE tb_orders SET order_status='Processing' WHERE ID=@order;
UPDATE tb_buyer_orders SET fulfillment_status='Accepted' WHERE order_ID=@order;
/* Cancelar una unidad del primer producto; registrar quién y qué línea. */
INSERT INTO tb_order_cancellations (order_ID,requested_by,reason,cancellation_status)
VALUES (@order,@uid,'Cancelación parcial solicitada por el cliente','Approved');
SET @cancel=LAST_INSERT_ID();
INSERT INTO tbd_cancellation_items (cancellation_ID,order_item_ID,quantity)
SELECT @cancel,ID,1 FROM tbd_order_items oi JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID
WHERE bo.order_ID=@order ORDER BY oi.ID LIMIT 1;
SET @cancel_item=(SELECT order_item_ID FROM tbd_cancellation_items WHERE cancellation_ID=@cancel);
SET @refund_amount=(SELECT unit_price FROM tbd_order_items WHERE ID=@cancel_item);
SET @seller_order=(SELECT seller_order_ID FROM tbd_order_items WHERE ID=@cancel_item);
UPDATE tb_orders SET subtotal=GREATEST(0,subtotal-@refund_amount) WHERE ID=@order;
UPDATE tb_buyer_orders SET subtotal=GREATEST(0,subtotal-@refund_amount) WHERE ID=@seller_order;
/* Descontar solo las unidades que siguen en el pedido tras la cancelación. */
UPDATE tb_products p JOIN
 (SELECT oi.product_ID,SUM(oi.quantity-IF(ca.ID IS NULL,0,ci.quantity)) qty
  FROM tbd_order_items oi JOIN tb_buyer_orders bo ON bo.ID=oi.seller_order_ID
  LEFT JOIN tbd_cancellation_items ci ON ci.order_item_ID=oi.ID
  LEFT JOIN tb_order_cancellations ca ON ca.ID=ci.cancellation_ID AND ca.order_ID=@order
  WHERE bo.order_ID=@order GROUP BY oi.product_ID) x
 ON x.product_ID=p.ID SET p.current_stock=p.current_stock-x.qty;
INSERT INTO tb_refunds (payment_ID,cancellation_ID,amount,refund_status,reason,refunded_at)
VALUES (@pay,@cancel,@refund_amount,'Succeeded','Reembolso por cancelación parcial',NOW());
UPDATE tb_order_cancellations SET cancellation_status='Completed' WHERE ID=@cancel;
INSERT INTO tb_shipments (order_ID,carrier,tracking_number,shipment_status,shipped_at)
VALUES (@order,'Estafeta',CONCAT('QA3-',@order),'Delivered',NOW());
UPDATE tb_buyer_orders SET fulfillment_status='Delivered' WHERE order_ID=@order;
UPDATE tb_orders SET order_status='Delivered' WHERE ID=@order;


