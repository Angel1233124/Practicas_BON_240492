# Informe técnico EER — Práctica 04

Fuente principal: `Respaldos/5casos_de_compra.sql` (30,528,277 bytes). El nombre solicitado `5casos_de_prueba.sql` no existe en el repositorio. Se incorporaron los DDL y las semillas de `Correcciones.sql`; no se ejecutaron scripts contra una base de datos.

## Resumen

- Tablas: 28; columnas: 218; FK: 40; vistas: 25; triggers: 75.
- Relaciones del diagrama: restricciones FK declaradas; sin inferencias.
- Conteos de filas: tuplas literales INSERT del respaldo más las semillas identificables en Correcciones.sql.

## Tablas

| Tabla | Columnas | PK | FK salientes | Filas INSERT |
|---|---:|---:|---:|---:|
| `tb_buyer_orders` | 9 | 1 | 2 | 5 |
| `tb_carts` | 5 | 1 | 1 | 5 |
| `tb_logs` | 7 | 1 | 0 | 132,891 |
| `tb_order_cancellations` | 7 | 1 | 2 | 2 |
| `tb_orders` | 9 | 1 | 3 | 5 |
| `tb_payment_methods` | 7 | 1 | 0 | 13 |
| `tb_payment_transaction` | 10 | 1 | 1 | 10 |
| `tb_payments` | 9 | 1 | 2 | 10 |
| `tb_people` | 12 | 1 | 1 | 7,504 |
| `tb_products` | 9 | 1 | 0 | 7,008 |
| `tb_refunds` | 10 | 1 | 3 | 1 |
| `tb_returns` | 7 | 1 | 2 | 1 |
| `tb_shipments` | 11 | 1 | 3 | 5 |
| `tb_user_addresses` | 12 | 1 | 1 | 5 |
| `tb_users` | 8 | 1 | 0 | 7,515 |
| `tbc_categories` | 7 | 1 | 0 | 100 |
| `tbc_payment_methods_types` | 6 | 1 | 0 | 12 |
| `tbd_address_components` | 8 | 1 | 2 | 0 |
| `tbd_cancellation_items` | 5 | 2 | 2 | 2 |
| `tbd_cart_items` | 6 | 3 | 2 | 22 |
| `tbd_order_items` | 9 | 1 | 2 | 23 |
| `tbd_products_categories` | 5 | 2 | 2 | 14,626 |
| `tbd_products_users_providers` | 7 | 2 | 2 | 22 |
| `tbd_return_items` | 6 | 2 | 2 | 1 |
| `tbd_user_payment_methods` | 11 | 1 | 2 | 6 |
| `tbd_users_wishlist_products` | 5 | 2 | 2 | 0 |
| `tb_gift_coupons` | 7 | 1 | 1 | 2 |
| `tbc_pickup_points` | 4 | 1 | 0 | 1 |

## Cambios desde Correcciones.sql

- Tablas nuevas: `tb_gift_coupons`, `tbc_pickup_points`.
- Columnas nuevas: `tb_orders.coupon_ID`, `tb_buyer_orders.order_ID`, `tb_shipments.pickup_point_ID`, `tb_shipments.replacement_for_return_ID`, `tb_refunds.cancellation_ID`.
- Relaciones nuevas: FK de cupón reservado a pedido; pedido a cupón; buyer-order a pedido; shipment a punto de recolección y devolución; refund a cancelación.
- Índices: UNIQUE `uk_gift_coupon_code`; KEY `idx_buyer_orders_order`; UNIQUE compuesto `uk_buyer_order_seller`. CHECK: importe del cupón > 0.
- Semillas en tablas existentes: tipos/métodos de pago, un punto de recolección y un cupón.

## Validación

Catálogo, candidato y diccionario se generaron desde SQL mediante análisis sintáctico local. Los archivos SQL fuente no se escribieron. La página HTML es autónoma y no requiere red. Las cardinalidades se derivan de FK y PK; valores FK no se validaron en una instancia MySQL.
