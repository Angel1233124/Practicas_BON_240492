-- ==========================================
-- 1. ESTRUCTURA DE TABLAS (PostgreSQL)
-- ==========================================

-- Tabla de Usuarios
CREATE TABLE IF NOT EXISTS tb_users (
    ID SERIAL PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    nick VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    creation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_update TIMESTAMP DEFAULT NULL,
    last_login TIMESTAMP DEFAULT NULL,
    status BOOLEAN DEFAULT TRUE
);

-- Tabla de Productos
CREATE TABLE IF NOT EXISTS tb_products (
    ID SERIAL PRIMARY KEY,
    SKU VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(250) NOT NULL,
    description TEXT,
    current_price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    current_stock INT NOT NULL DEFAULT 0,
    status BOOLEAN DEFAULT TRUE,
    creation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_update TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Logs (Optimizada con record_id)
CREATE TABLE IF NOT EXISTS tb_logs (
    ID SERIAL PRIMARY KEY,
    table_name VARCHAR(80) NOT NULL,
    table_operation VARCHAR(10) CHECK (table_operation IN ('Create', 'Read', 'Update', 'Delete')),
    record_id INT NOT NULL,
    db_user VARCHAR(80) NOT NULL,
    operation_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operation_description TEXT NOT NULL,
    operation_status BOOLEAN DEFAULT TRUE
);

-- Índice de rendimiento
CREATE INDEX IF NOT EXISTS idx_logs_table_record ON tb_logs(table_name, record_id);


-- ==========================================
-- TRIGGERS PARA tb_users (PostgreSQL)
-- ==========================================

-- 1. Función manejadora de auditoría de usuarios
CREATE OR REPLACE FUNCTION fn_trg_users_audit()
RETURNS TRIGGER AS $$
DECLARE
    v_record_id INT;
    v_desc TEXT;
    v_op VARCHAR(10);
BEGIN
    IF (TG_OP = 'INSERT') THEN
        v_op := 'Create';
        v_record_id := NEW.ID;
        v_desc := CONCAT('Usuario creado ID: ', NEW.ID, ', Email: ', NEW.email, ', Nick: ', NEW.nick);
        
    ELSIF (TG_OP = 'UPDATE') THEN
        v_op := 'Update';
        v_record_id := NEW.ID;
        v_desc := CONCAT('Usuario actualizado ID: ', NEW.ID, ', Email anterior: ', OLD.email, ', Email nuevo: ', NEW.email);
        
    ELSIF (TG_OP = 'DELETE') THEN
        v_op := 'Delete';
        v_record_id := OLD.ID;
        v_desc := CONCAT('Usuario eliminado ID: ', OLD.ID, ', Email: ', OLD.email);
    END IF;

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
        v_op,
        v_record_id,
        CURRENT_USER,
        CURRENT_TIMESTAMP,
        v_desc,
        TRUE
    );

    IF (TG_OP = 'DELETE') THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Asignación del Trigger a la tabla tb_users
DROP TRIGGER IF EXISTS trg_users_audit ON tb_users;
CREATE TRIGGER trg_users_audit
AFTER INSERT OR UPDATE OR DELETE ON tb_users
FOR EACH ROW EXECUTE FUNCTION fn_trg_users_audit();


-- ==========================================
-- TRIGGERS PARA tb_products (PostgreSQL)
-- ==========================================

-- 1. Función manejadora de auditoría de productos
CREATE OR REPLACE FUNCTION fn_trg_products_audit()
RETURNS TRIGGER AS $$
DECLARE
    v_record_id INT;
    v_desc TEXT;
    v_op VARCHAR(10);
BEGIN
    IF (TG_OP = 'INSERT') THEN
        v_op := 'Create';
        v_record_id := NEW.ID;
        v_desc := CONCAT('Producto creado ID: ', NEW.ID, ', SKU: ', NEW.SKU, ', Nombre: ', NEW.name, ', Precio: ', NEW.current_price);
        
    ELSIF (TG_OP = 'UPDATE') THEN
        v_op := 'Update';
        v_record_id := NEW.ID;
        v_desc := CONCAT('Producto actualizado ID: ', NEW.ID, ', SKU: ', NEW.SKU, ', Precio anterior: ', OLD.current_price, ', Precio nuevo: ', NEW.current_price);
        
    ELSIF (TG_OP = 'DELETE') THEN
        v_op := 'Delete';
        v_record_id := OLD.ID;
        v_desc := CONCAT('Producto eliminado ID: ', OLD.ID, ', SKU: ', OLD.SKU, ', Nombre: ', OLD.name);
    END IF;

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
        v_op,
        v_record_id,
        CURRENT_USER,
        CURRENT_TIMESTAMP,
        v_desc,
        TRUE
    );

    IF (TG_OP = 'DELETE') THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Asignación del Trigger a la tabla tb_products
DROP TRIGGER IF EXISTS trg_products_audit ON tb_products;
CREATE TRIGGER trg_products_audit
AFTER INSERT OR UPDATE OR DELETE ON tb_products
FOR EACH ROW EXECUTE FUNCTION fn_trg_products_audit();


-- ==========================================
-- VISTA DE TRAZABILIDAD DE USUARIOS (PostgreSQL)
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
-- VISTA DE TRAZABILIDAD DE PRODUCTOS (PostgreSQL)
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
-- ROLES Y PERMISOS DE E-COMMERCE (PostgreSQL)
-- ==========================================

-- 1. Eliminación y creación limpia de los 8 roles del sistema
DROP ROLE IF EXISTS superadmin, admin, seller, buyer, guest, support, common, user_not_registered;

CREATE ROLE superadmin;
CREATE ROLE admin;
CREATE ROLE seller;
CREATE ROLE buyer;
CREATE ROLE guest;
CREATE ROLE support;
CREATE ROLE common;
CREATE ROLE user_not_registered;

-- 2. Asignación de privilegios a los roles
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO superadmin;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO admin;

GRANT SELECT, INSERT, UPDATE ON tb_users TO support;
GRANT SELECT, INSERT, UPDATE ON tb_products TO support;

GRANT SELECT, INSERT, UPDATE ON tb_products TO seller;
GRANT SELECT ON tb_products TO buyer, guest, common;



-- ==========================================
-- CREACIÓN DE USUARIOS (PLANTILLA PENDIENTE) Y ROLES (PostgreSQL)
-- ==========================================

-- 1. Limpieza preventiva de usuarios plantilla
DROP USER IF EXISTS usr_superadmin;
DROP USER IF EXISTS usr_admin;
DROP USER IF EXISTS usr_seller1;
DROP USER IF EXISTS usr_seller2;
DROP USER IF EXISTS usr_support;
DROP USER IF EXISTS usr_direct_perms;

-- 2. Creación de los 6 usuarios
CREATE USER usr_superadmin WITH PASSWORD 'Password123!';
CREATE USER usr_admin WITH PASSWORD 'Password123!';
CREATE USER usr_seller1 WITH PASSWORD 'Password123!';
CREATE USER usr_seller2 WITH PASSWORD 'Password123!';
CREATE USER usr_support WITH PASSWORD 'Password123!';
CREATE USER usr_direct_perms WITH PASSWORD 'Password123!'; -- Sin rol, solo permisos directos

-- 3. Asignación de permisos directos al usuario sin rol
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO usr_direct_perms;

-- 4. Asignación de roles a las cuentas
GRANT superadmin TO usr_superadmin;
GRANT admin TO usr_admin;
GRANT seller TO usr_seller1;
GRANT seller TO usr_seller2;
GRANT support TO usr_support;