use db_test_7b;
/*1. Cuantas tablas existen en la base de datos db_test_7b?*/
SHOW TABLES;
/*2. Cuantos triggers existen en la base de datos db_test_7b?*/
SHOW TRIGGERS FROM db_test_7b;

/* 3.-Cuantos registros existen en la tabla users*/
SELECT COUNT(*) AS total_registros FROM tb_users;

/*Cuantos registros existen en la tabla nitacora*/
SELECT COUNT(*) AS total_registros FROM tb_logs;

/*Consulta todas las operaciones realizadas en la base d edatois*/
Select * from tb_logs;

/*Verificar que ñps isiarops rempotos hayan sido creados*/
select user, host from mysql.user where host ='%' and account_locked ='N';

/*Verifcar que los roles fueron creados*/
select user, host from mysql.user where host='%' and account_locked = 'Y';

/*verificar que usuarios tienen que roles*/
select TO_USER as usuario, TO_HOST AS host, FROM_USER AS rol, FROM_HOST as rol_host 
from mysql.role_edges order by TO_USER, FROM_USER;