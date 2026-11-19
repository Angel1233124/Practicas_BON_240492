-- Recategoriza los productos del respaldo Practica_3_finish (1).
-- MySQL 8.0. La tabla se rehace completa; ejecuta este archivo una sola vez
-- por corrida. Al final, cada categoría tendrá al menos un vínculo a un
-- producto activo y otro a uno inactivo. Para cumplir la regla de práctica,
-- el bloque de respaldo puede asignar el mismo producto a varias categorías.

USE `db_test_7b`;

START TRANSACTION;

-- product_ID es parte de la clave primaria; la condición evita el bloqueo
-- de DELETE sin WHERE cuando MySQL Workbench tiene activado safe updates.
DELETE FROM `tbd_products_categories`
WHERE `product_ID` >= 1;

-- Primera pasada: usar el nombre/descripción de categorías presentes en el
-- nombre/descripcion del producto (incluye productos de ejemplo PRA3-ADIC).
-- Cuando no hay coincidencia, usar el prefijo SKU como familia de producto.
INSERT INTO `tbd_products_categories`
    (`product_ID`, `categories_ID`, `status`, `creation_date`, `last_update`)
SELECT
    p.`ID`,
    COALESCE(
        (SELECT c.`ID`
         FROM `tbc_categories` c
         WHERE CONCAT(COALESCE(p.`name`, ''), ' ', COALESCE(p.`description`, ''))
                   COLLATE utf8mb4_0900_ai_ci
               LIKE CONCAT('%', c.`name`, '%') COLLATE utf8mb4_0900_ai_ci
         ORDER BY CHAR_LENGTH(c.`name`) DESC, c.`ID`
         LIMIT 1),
        CASE
          WHEN p.`SKU` LIKE 'ROPA-%' THEN 13
          WHEN p.`SKU` LIKE 'DEPO-%' THEN 70
          WHEN p.`SKU` LIKE 'JUG-%' THEN 78
          WHEN p.`SKU` LIKE 'LIBR-%' THEN 85
          WHEN p.`SKU` LIKE 'COMP-%' THEN 43
          WHEN p.`SKU` LIKE 'ELEC-%' THEN 39
          WHEN p.`SKU` LIKE 'HOG-%' THEN 51
          WHEN p.`SKU` LIKE 'AUTO-%' THEN 90
          WHEN p.`SKU` LIKE 'SALU-%' THEN 60
          WHEN p.`SKU` LIKE 'HERR-%' THEN 89
          WHEN p.`SKU` LIKE 'PRA3-ADIC-%' THEN 1 + MOD(p.`ID`, 100)
          ELSE 84
        END
    ), COALESCE(p.`status`, b'1'), CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM `tb_products` p;

-- Propagar cada asignación hacia sus antecesoras: categoría padre y, cuando
-- exista, abuelo/raíz. Se conserva también la asignación más específica.
CREATE TEMPORARY TABLE `tmp_product_category_seed` AS
SELECT `product_ID`, `categories_ID`
FROM `tbd_products_categories`;

INSERT IGNORE INTO `tbd_products_categories`
    (`product_ID`, `categories_ID`, `status`, `creation_date`, `last_update`)
WITH RECURSIVE `category_ancestors` AS (
    SELECT s.`product_ID`, c.`ID` AS `category_ID`, c.`sup_id_category` AS `parent_ID`
    FROM `tmp_product_category_seed` s
    JOIN `tbc_categories` c ON c.`ID` = s.`categories_ID`
    UNION ALL
    SELECT a.`product_ID`, parent.`ID`, parent.`sup_id_category`
    FROM `category_ancestors` a
    JOIN `tbc_categories` parent ON parent.`ID` = a.`parent_ID`
    WHERE a.`parent_ID` IS NOT NULL
)
SELECT a.`product_ID`, a.`category_ID`, COALESCE(p.`status`, b'1'),
       CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM `category_ancestors` a
JOIN `tb_products` p ON p.`ID` = a.`product_ID`;

DROP TEMPORARY TABLE `tmp_product_category_seed`;

-- El respaldo contiene únicamente productos activos. Para poder demostrar
-- ambos estados en la práctica, se desactiva el producto de mayor ID de cada
-- categoría que ya tenga productos. La pasada de abajo vuelve a asegurar un
-- producto activo por categoría, incluso si esa categoría tenía solo uno.
UPDATE `tb_products` p
JOIN (
    SELECT pc.`categories_ID`, MAX(pc.`product_ID`) AS `product_ID`
    FROM `tbd_products_categories` pc
    GROUP BY pc.`categories_ID`
) chosen ON chosen.`product_ID` = p.`ID`
SET p.`status` = b'0'
WHERE p.`ID` >= 1;

-- Mantener el estado de la relación alineado con el estado del producto.
UPDATE `tbd_products_categories` pc
JOIN `tb_products` p ON p.`ID` = pc.`product_ID`
SET pc.`status` = COALESCE(p.`status`, b'1')
WHERE pc.`product_ID` >= 1;

-- Segunda pasada: para cualquier categoría que aún no tenga productos de
-- alguno de los dos estados, agregarle un producto de ese estado. Se escoge
-- primero un producto ya relacionado con esa categoría; si no existe, el de
-- menor ID del estado requerido. Esto completa la regla de la práctica.
INSERT IGNORE INTO `tbd_products_categories`
    (`product_ID`, `categories_ID`, `status`, `creation_date`, `last_update`)
SELECT pick.`ID`, c.`ID`, b'1', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM `tbc_categories` c
JOIN `tb_products` pick
  ON pick.`ID` = (
      SELECT p.`ID`
      FROM `tb_products` p
      LEFT JOIN `tbd_products_categories` pc
        ON pc.`product_ID` = p.`ID` AND pc.`categories_ID` = c.`ID`
      WHERE p.`status` = b'1'
      ORDER BY (pc.`product_ID` IS NULL), p.`ID`
      LIMIT 1
  )
WHERE NOT EXISTS (
    SELECT 1 FROM `tbd_products_categories` pc
    JOIN `tb_products` p ON p.`ID` = pc.`product_ID`
    WHERE pc.`categories_ID` = c.`ID` AND p.`status` = b'1'
);

INSERT IGNORE INTO `tbd_products_categories`
    (`product_ID`, `categories_ID`, `status`, `creation_date`, `last_update`)
SELECT pick.`ID`, c.`ID`, b'0', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM `tbc_categories` c
JOIN `tb_products` pick
  ON pick.`ID` = (
      SELECT p.`ID`
      FROM `tb_products` p
      LEFT JOIN `tbd_products_categories` pc
        ON pc.`product_ID` = p.`ID` AND pc.`categories_ID` = c.`ID`
      WHERE p.`status` = b'0'
      ORDER BY (pc.`product_ID` IS NULL), p.`ID`
      LIMIT 1
  )
WHERE NOT EXISTS (
    SELECT 1 FROM `tbd_products_categories` pc
    JOIN `tb_products` p ON p.`ID` = pc.`product_ID`
    WHERE pc.`categories_ID` = c.`ID` AND p.`status` = b'0'
);

-- Revisión: ambas columnas de faltantes deben devolver cero filas.
SELECT COUNT(*) AS `total_relaciones_producto_categoria`
FROM `tbd_products_categories`;

SELECT c.`ID`, c.`name`,
       SUM(p.`status` = b'1') AS `productos_activos`,
       SUM(p.`status` = b'0') AS `productos_inactivos`
FROM `tbc_categories` c
LEFT JOIN `tbd_products_categories` pc ON pc.`categories_ID` = c.`ID`
LEFT JOIN `tb_products` p ON p.`ID` = pc.`product_ID`
GROUP BY c.`ID`, c.`name`
ORDER BY c.`ID`;

SELECT c.`ID`, c.`name`,
       SUM(p.`status` = b'1') AS `productos_activos`,
       SUM(p.`status` = b'0') AS `productos_inactivos`
FROM `tbc_categories` c
LEFT JOIN `tbd_products_categories` pc ON pc.`categories_ID` = c.`ID`
LEFT JOIN `tb_products` p ON p.`ID` = pc.`product_ID`
GROUP BY c.`ID`, c.`name`
HAVING COALESCE(SUM(p.`status` = b'1'), 0) = 0
    OR COALESCE(SUM(p.`status` = b'0'), 0) = 0;

COMMIT;
