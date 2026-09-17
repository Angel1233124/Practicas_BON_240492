/* Creacion de usuarios restantes */

DROP USER IF EXISTS 'marco.ramirez'@'%';
DROP USER IF EXISTS 'jessica.cruz'@'%';
DROP USER IF EXISTS 'luis.hernandez'@'%';
DROP USER IF EXISTS 'victor.hernandez'@'%';

CREATE USER 'marco.ramirez'@'%' IDENTIFIED BY 'querty123';
CREATE USER 'luis.hernandez'@'%' IDENTIFIED BY '240492';
CREATE USER 'jessica.cruz'@'%' IDENTIFIED BY '240491';
CREATE USER 'victor.hernandez'@'%' IDENTIFIED BY '240852';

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


 
 /*asignar roles a los usuarios creados*/
Grant 'superadmin' to 'luis.hernandez'@'%';
GRANT 'admin' TO 'marco.ramirez'@'%';
grant 'support' TO 'jessica.cruz'@'%';
grant 'seller' to 'jessica.cruz'@'%';

show procedure status where DB='db_test_7b'