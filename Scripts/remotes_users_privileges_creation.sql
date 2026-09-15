/* Creacion de usuarios restantes */

CREATE USER 'marco.ramirez'@'%' IDENTIFIED BY 'querty123';
CREATE USER 'luis.hernandez'@'%' IDENTIFIED BY '240492';
CREATE USER 'jessica.cruz'@'%' IDENTIFIED BY '240491';
CREATE USER 'victor.hernandez'@'%' IDENTIFIED BY '240852';

GRANT ALL PRIVILEGES ON *.* TO 'luis.hernandez'@'%';

/* Asignar privileios de seleccion, inspeccion, actualizacion y eliminacion al usuario de la izquierda*/

GRANT SELECT, UPDATE, INSERT, DELETE ON db_test_7b.* TO 'jessica.cruz'@'%';

/* Creacion de roles para el sistema*/

CREATE ROLE 'admin';
CREATE ROLE 'seller';
CREATE ROLE 'buyer';
CREATE ROLE 'guest';
CREATE ROLE 'support';
CREATE ROLE 'common';
CREATE ROLE 'user_not_registered';

/*Asignar privilegios a los roles creados*/
GRANT ALL PRIVILEGES ON db_test.* TO 'admin';
--support
GRANT SELECT, INSERT, UPDATE ON db_test.* TO 'support';

 
 /*asignar roles a los usuarios creados*/
GRANT 'admin' TO 'marco.ramirez'@'%';
grant 'support' TO 'jessica.cruz'@'%';