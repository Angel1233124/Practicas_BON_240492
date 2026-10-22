/* Creacion de usuarios restantes */
Use db_test_7b;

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

/*Automatas*/
create user if not exists 'app_web' identified by 'web123'
create user if not exists 'app_mobile' identified by 'mobile123'


GRANT ALL PRIVILEGES ON *.* TO 'luis.hernandez'@'%';

/* Asignar privileios de seleccion, inspeccion, actualizacion y eliminacion al usuario de la izquierda*/

GRANT SELECT, UPDATE, INSERT, DELETE ON db_test_7b.* TO 'jessica.cruz'@'%';

/* Creacion de roles para el sistema*/
CREATE ROLE IF NOT EXISTS 'superadmin';
CREATE ROLE IF NOT EXISTS 'admin';
CREATE ROLE IF NOT EXISTS 'seller';
CREATE ROLE IF NOT EXISTS 'buyer';
CREATE ROLE IF NOT EXISTS 'guest';
CREATE ROLE IF NOT EXISTS 'support';
CREATE ROLE IF NOT EXISTS 'common';
CREATE ROLE IF NOT EXISTS 'user_not_registered';

/*Super admin */
GRANT ALL PRIVILEGES ON *.* TO 'superadmin';

/*Asignar privilegios a los roles creados*/
GRANT ALL PRIVILEGES ON db_test.* TO 'admin';

GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_users TO 'support';
GRANT SELECT, INSERT, UPDATE ON db_test_7b.tb_products TO 'support';
grant select,insert , update on db_test_7b.tb_products TO 'seller';
grant select,insert , update on db_test_7b.tb_carts TO 'buyer';
grant select on db_test_7b.tb_products TO 'buyer';

grant insert on db_test_7b.tb_users TO 'user_not_registered';
grant insert on db_test_7b.tb_people TO 'user_not_registered';
grant execute on procedure db_test_7b.sp_register_new_user TO 'user_not_registered';

GRANT SELECT, INSERT, UPDATE, DELETE ON db_test_7b.tbc_categories TO 'support';
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test_7b.tbd_products_categories TO 'support';


 
 /*asignar roles a los usuarios creados*/
Grant 'superadmin' to 'luis.hernandez'@'%';
grant 'support' to 'dorian.barrios'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
grant 'seller' to 'jessica.cruz'@'%';
grant 'seller' to 'mayra.ceron'@'%';
grant 'user_not_registered' to 'app_web'@'%';
grant 'user_not_registered' to 'app_mobile'@'%';


set default role 'admin' to 'marco.ramirez'@'%';
set default role 'seller' to 'mayra.ceron'@'%';
set default role 'support' to 'dorian.barrios'@'%';
set default role 'seller' to 'jessica.cruz'@'%';
set default role 'user_not_registered' to 'app_web'@'%';
set default role 'user_not_registered' to 'app_mobile'@'%';
