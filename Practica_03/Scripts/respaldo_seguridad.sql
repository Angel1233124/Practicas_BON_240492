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

show procedure status where DB='db_test_7b'

/* Trazabilidad usuarios */
SELECT
    u.nick,
    u.email,
    b.db_user AS inserted_by,
    GROUP_CONCAT(
        DISTINCT re.FROM_USER
        ORDER BY re.FROM_USER
        SEPARATOR ', '
    ) AS roles,
    b.operation_description,
    b.operation_date
FROM tb_users u
JOIN tb_logs b
    ON b.operation_description LIKE CONCAT('%', u.nick, '%')
    AND b.operation_description LIKE CONCAT('%', u.email, '%')

LEFT JOIN mysql.role_edges re
    ON re.TO_USER = SUBSTRING_INDEX(b.db_user, '@', 1)

WHERE b.table_operation = 'Create'
    AND b.table_name = 'tb_users'

GROUP BY
    u.nick,
    u.email,
    b.db_user,
    b.operation_description,
    b.operation_date
    order by  b.operation_date asc;
     


/* Trazabilidad productos */
SELECT
    p.name,
    p.description,
    b.db_user AS inserted_by,
    GROUP_CONCAT(
        DISTINCT re.FROM_USER
        ORDER BY re.FROM_USER
        SEPARATOR ', '
    ) AS roles,
    b.operation_description,
    b.operation_date
FROM tb_products p
JOIN tb_logs b
    ON b.operation_description LIKE CONCAT('%', p.name, '%')
    AND b.operation_description LIKE CONCAT('%', p.description, '%')

LEFT JOIN mysql.role_edges re
    ON re.TO_USER = SUBSTRING_INDEX(b.db_user, '@', 1)

WHERE b.table_operation = 'Create'
    AND b.table_name = 'tb_products'

GROUP BY
    p.name,
    p.description,
    b.db_user,
    b.operation_description,
    b.operation_date
    order by  b.operation_date asc;
     

SELECT * FROM tb_products;

SELECT COUNT(*) FROM tb_products;

select * from vw_trazabilidad_productos order by operation_date desc limit 10;

select * from vw_trazabilidad_usuarios order by operation_date asc;

select count(*), vp.inserted_by from vw_trazabilidad_productos vp group by vp.inserted_by;


## Evidencia 1
SELECT * FROM vw_total_products_by_category ORDER BY category_id IS NULL, total_products DESC;

# Evidencia 2
SELECT * FROM vw_trazabilidad_categorias;

# Evidencia 3
SELECT * FROM vw_trazabilidad_categorizacion_productos LIMIT 100;