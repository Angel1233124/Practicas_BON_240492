-- ==========================================
-- ESTRUCTURA DE TABLAS (MySQL)
-- ==========================================

USE db_ecommerce;

-- Tabla de Usuarios
CREATE TABLE IF NOT EXISTS tb_users (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    nick VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_update DATETIME DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    last_login DATETIME DEFAULT NULL,
    status TINYINT(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de Productos
CREATE TABLE IF NOT EXISTS tb_products (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(250) NOT NULL,
    description TEXT,
    current_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    current_stock INT UNSIGNED NOT NULL DEFAULT 0,
    status TINYINT(1) DEFAULT 1,
    creation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_update DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Tabla de Logs (Optimizada con record_id)
CREATE TABLE IF NOT EXISTS tb_logs (
    ID INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(80) NOT NULL,
    table_operation ENUM('Create', 'Read', 'Update', 'Delete') NOT NULL,
    record_id INT NOT NULL,
    db_user VARCHAR(80) NOT NULL,
    operation_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operation_description TEXT NOT NULL,
    operation_status TINYINT(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Creación explícita del índice para las vistas
CREATE INDEX idx_logs_table_record ON tb_logs(table_name, record_id);


-- ==========================================
-- TRIGGERS PARA tb_users (MySQL)
-- ==========================================

DELIMITER //

-- 1. Trigger AFTER INSERT
DROP TRIGGER IF EXISTS trg_users_after_insert //
CREATE TRIGGER trg_users_after_insert
AFTER INSERT ON tb_users
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_users',
        'Create',
        NEW.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Usuario creado ID: ', NEW.ID, ', Email: ', NEW.email, ', Nick: ', NEW.nick),
        1
    );
END //

-- 2. Trigger AFTER UPDATE
DROP TRIGGER IF EXISTS trg_users_after_update //
CREATE TRIGGER trg_users_after_update
AFTER UPDATE ON tb_users
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_users',
        'Update',
        NEW.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Usuario actualizado ID: ', NEW.ID, ', Email anterior: ', OLD.email, ', Email nuevo: ', NEW.email),
        1
    );
END //

-- 3. Trigger AFTER DELETE
DROP TRIGGER IF EXISTS trg_users_after_delete //
CREATE TRIGGER trg_users_after_delete
AFTER DELETE ON tb_users
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_users',
        'Delete',
        OLD.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Usuario eliminado ID: ', OLD.ID, ', Email: ', OLD.email),
        1
    );
END //

DELIMITER ;


-- ==========================================
-- TRIGGERS PARA tb_products (MySQL)
-- ==========================================

DELIMITER //

-- 1. Trigger AFTER INSERT
DROP TRIGGER IF EXISTS trg_products_after_insert //
CREATE TRIGGER trg_products_after_insert
AFTER INSERT ON tb_products
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Create',
        NEW.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Producto creado ID: ', NEW.ID, ', SKU: ', NEW.SKU, ', Nombre: ', NEW.name, ', Precio: ', NEW.current_price),
        1
    );
END //

-- 2. Trigger AFTER UPDATE
DROP TRIGGER IF EXISTS trg_products_after_update //
CREATE TRIGGER trg_products_after_update
AFTER UPDATE ON tb_products
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Update',
        NEW.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Producto actualizado ID: ', NEW.ID, ', SKU: ', NEW.SKU, ', Precio anterior: ', OLD.current_price, ', Precio nuevo: ', NEW.current_price),
        1
    );
END //

-- 3. Trigger AFTER DELETE
DROP TRIGGER IF EXISTS trg_products_after_delete //
CREATE TRIGGER trg_products_after_delete
AFTER DELETE ON tb_products
FOR EACH ROW
BEGIN
    INSERT INTO tb_logs (
        table_name,
        table_operation,
        record_id,
        db_user,
        operation_date,
        operation_description,
        operation_status
    )
    VALUES (
        'tb_products',
        'Delete',
        OLD.ID,
        USER(),
        CURRENT_TIMESTAMP,
        CONCAT('Producto eliminado ID: ', OLD.ID, ', SKU: ', OLD.SKU, ', Nombre: ', OLD.name),
        1
    );
END //

DELIMITER ;


-- ==========================================
-- VISTA DE TRAZABILIDAD DE USUARIOS (MySQL)
-- ==========================================

CREATE OR REPLACE VIEW vw_trazabilidad_usuarios AS
SELECT 
    u.ID AS id,
    u.nick AS nick,
    u.email AS email,
    b.db_user AS inserted_by,
    b.operation_description AS operation_description,
    b.operation_date AS operation_date
FROM tb_users u
INNER JOIN tb_logs b 
    ON b.table_name = 'tb_users' 
   AND b.record_id = u.ID 
   AND b.table_operation = 'Create';


   -- ==========================================
-- VISTA DE TRAZABILIDAD DE PRODUCTOS (MySQL)
-- ==========================================

CREATE OR REPLACE VIEW vw_trazabilidad_productos AS
SELECT 
    p.ID AS id,
    p.SKU AS sku,
    p.name AS product_name,
    p.description AS description,
    p.current_price AS price,
    p.current_stock AS stock,
    b.db_user AS inserted_by,
    b.operation_description AS operation_description,
    b.operation_date AS operation_date
FROM tb_products p
INNER JOIN tb_logs b 
    ON b.table_name = 'tb_products' 
   AND b.record_id = p.ID 
   AND b.table_operation = 'Create';



-- ==========================================
-- ROLES Y PERMISOS DE E-COMMERCE (MySQL)
-- ==========================================

USE db_ecommerce;

-- 1. Eliminación y creación limpia de los 8 roles del sistema
DROP ROLE IF EXISTS 'superadmin', 'admin', 'seller', 'buyer', 'guest', 'support', 'common', 'user_not_registered';

CREATE ROLE IF NOT EXISTS 'superadmin', 'admin', 'seller', 'buyer', 'guest', 'support', 'common', 'user_not_registered';

-- 2. Asignación de privilegios a los roles
GRANT ALL PRIVILEGES ON *.* TO 'superadmin';
GRANT ALL PRIVILEGES ON db_ecommerce.* TO 'admin';

GRANT SELECT, INSERT, UPDATE ON db_ecommerce.tb_users TO 'support';
GRANT SELECT, INSERT, UPDATE ON db_ecommerce.tb_products TO 'support';

GRANT SELECT, INSERT, UPDATE ON db_ecommerce.tb_products TO 'seller';
GRANT SELECT ON db_ecommerce.tb_products TO 'buyer', 'guest', 'common';

FLUSH PRIVILEGES;



-- ==========================================
-- CREACIÓN DE USUARIOS (PLANTILLA PENDIENTE) Y ROLES (MySQL)
-- ==========================================

USE db_ecommerce;

-- 1. Limpieza preventiva de usuarios plantilla
DROP USER IF EXISTS 'usr_superadmin'@'%';
DROP USER IF EXISTS 'usr_admin'@'%';
DROP USER IF EXISTS 'usr_seller1'@'%';
DROP USER IF EXISTS 'usr_seller2'@'%';
DROP USER IF EXISTS 'usr_support'@'%';
DROP USER IF EXISTS 'usr_direct_perms'@'%';

-- 2. Creación de los 6 usuarios (Cambiar credenciales según tus necesidades)
CREATE USER 'usr_superadmin'@'%' IDENTIFIED BY 'Password123!';
CREATE USER 'usr_admin'@'%' IDENTIFIED BY 'Password123!';
CREATE USER 'usr_seller1'@'%' IDENTIFIED BY 'Password123!';
CREATE USER 'usr_seller2'@'%' IDENTIFIED BY 'Password123!';
CREATE USER 'usr_support'@'%' IDENTIFIED BY 'Password123!';
CREATE USER 'usr_direct_perms'@'%' IDENTIFIED BY 'Password123!'; -- Sin rol, solo permisos directos

-- 3. Asignación de permisos directos al usuario sin rol
GRANT SELECT, INSERT, UPDATE, DELETE ON db_ecommerce.* TO 'usr_direct_perms'@'%';

-- 4. Asignación de roles a las cuentas principales
GRANT 'superadmin' TO 'usr_superadmin'@'%';
GRANT 'admin' TO 'usr_admin'@'%';
GRANT 'seller' TO 'usr_seller1'@'%';
GRANT 'seller' TO 'usr_seller2'@'%';
GRANT 'support' TO 'usr_support'@'%';

-- 5. Activar roles por defecto para todos los usuarios con roles asignados
SET DEFAULT ROLE ALL TO 
    'usr_superadmin'@'%',
    'usr_admin'@'%',
    'usr_seller1'@'%',
    'usr_seller2'@'%',
    'usr_support'@'%';

FLUSH PRIVILEGES;



-- 1.1 Conectado como 'usr_superadmin' (Root): Insertar 3 usuarios
INSERT INTO tb_users (email, nick, password) VALUES
('root_usr1@example.com', 'root_usr1', 'Pass123!'),
('root_usr2@example.com', 'root_usr2', 'Pass123!'),
('root_usr3@example.com', 'root_usr3', 'Pass123!');

-- 1.2 Conectado como 'usr_direct_perms' (Sin Rol): Insertar 3 usuarios
INSERT INTO tb_users (email, nick, password) VALUES
('norole_usr1@example.com', 'norole_usr1', 'Pass123!'),
('norole_usr2@example.com', 'norole_usr2', 'Pass123!'),
('norole_usr3@example.com', 'norole_usr3', 'Pass123!');

-- 1.3 Conectado como 'usr_support' (Support): Insertar 3 usuarios
INSERT INTO tb_users (email, nick, password) VALUES
('supp_usr1@example.com', 'supp_usr1', 'Pass123!'),
('supp_usr2@example.com', 'supp_usr2', 'Pass123!'),
('supp_usr3@example.com', 'supp_usr3', 'Pass123!');


-- 2.1 Conectado como 'usr_superadmin' (Root): Editar 1 y Eliminar 1
UPDATE tb_users SET email = 'root_usr1_edited@example.com' WHERE nick = 'root_usr1';
DELETE FROM tb_users WHERE nick = 'root_usr2';

-- 2.2 Conectado como 'usr_direct_perms' (Sin Rol): Editar 1 y Eliminar 1
UPDATE tb_users SET email = 'norole_usr1_edited@example.com' WHERE nick = 'norole_usr1';
DELETE FROM tb_users WHERE nick = 'norole_usr2';

-- 2.3 Conectado como 'usr_support' (Support): Editar 1 y Eliminar 1
UPDATE tb_users SET email = 'supp_usr1_edited@example.com' WHERE nick = 'supp_usr1';
DELETE FROM tb_users WHERE nick = 'supp_usr2';


-- 3.1 Conectado como 'usr_superadmin' (Root): Insertar 2 productos
INSERT INTO tb_products (SKU, name, description, current_price, current_stock) VALUES
('SKU-ROOT-001', 'Laptop Pro 15', 'Laptop de alto rendimiento', 25000.00, 10),
('SKU-ROOT-002', 'Monitor 4K 27', 'Monitor UHD IPS 144Hz', 8500.00, 15);

-- 3.2 Conectado como 'usr_seller1' (Seller 1): Insertar 5 productos
INSERT INTO tb_products (SKU, name, description, current_price, current_stock) VALUES
('SKU-SELL1-001', 'Teclado Mecánico RGB', 'Teclado switch blue', 1200.00, 50),
('SKU-SELL1-002', 'Mouse Inalámbrico', 'Sensor óptico 16000 DPI', 850.00, 40),
('SKU-SELL1-003', 'Audífonos Gamer 7.1', 'Cancelación de ruido', 1500.00, 30),
('SKU-SELL1-004', 'Mousepad XL', 'Superficie de tela 90x40cm', 350.00, 100),
('SKU-SELL1-005', 'Silla Ergonómica', 'Silla de oficina reclinable', 4200.00, 8);

-- 3.3 Conectado como 'usr_seller2' (Seller 2): Carga masiva de 5,000 productos (CSV)
-- En PostgreSQL:
COPY tb_products(SKU, name, description, current_price, current_stock)
FROM '/ruta/al/archivo/productos_5000.csv' DELIMITER ',' CSV HEADER;

-- En MySQL:
LOAD DATA INFILE '/var/lib/mysql-files/productos_5000.csv'
INTO TABLE tb_products
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
(SKU, name, description, current_price, current_stock);


-- Consultar los eventos generados en los logs
SELECT * FROM vw_trazabilidad_usuarios ORDER BY id DESC;
SELECT * FROM vw_trazabilidad_productos ORDER BY id DESC LIMIT 20;

