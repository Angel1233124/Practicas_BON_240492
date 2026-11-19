-- Crea o reemplaza la vista con una fila TOTAL al final.
USE `db_test_7b`;

CREATE OR REPLACE VIEW `vw_total_products_by_category` AS
WITH RECURSIVE category_tree AS (
    SELECT
        c.ID AS category_id,
        CAST(c.name AS CHAR(500) CHARACTER SET utf8mb4) AS category_path,
        1 AS category_level
    FROM tbc_categories AS c
    WHERE c.sup_id_category IS NULL
       OR c.sup_id_category = ''
       OR c.sup_id_category = 'N'

    UNION ALL

    SELECT
        child.ID AS category_id,
        CONCAT(parent.category_path, ' -> ', child.name) AS category_path,
        parent.category_level + 1 AS category_level
    FROM tbc_categories AS child
    INNER JOIN category_tree AS parent
        ON child.sup_id_category = parent.category_id
), category_totals AS (
    SELECT
        ct.category_id,
        ct.category_path,
        ct.category_level,
        COUNT(p.ID) AS total_products,
        COALESCE(SUM(CASE WHEN p.status IN (1, 0x01) THEN 1 ELSE 0 END), 0)
            AS total_active_products,
        COALESCE(SUM(CASE WHEN p.status IN (0, 0x00) THEN 1 ELSE 0 END), 0)
            AS total_inactive_products
    FROM category_tree AS ct
    LEFT JOIN tbd_products_categories AS pc
        ON ct.category_id = pc.categories_ID
    LEFT JOIN tb_products AS p
        ON pc.product_ID = p.ID
    GROUP BY ct.category_id, ct.category_path, ct.category_level
), uncategorized_totals AS (
    SELECT
        COUNT(*) AS total_uncategorized_products,
        COALESCE(SUM(CASE WHEN p.status IN (1, 0x01) THEN 1 ELSE 0 END), 0)
            AS total_active_products,
        COALESCE(SUM(CASE WHEN p.status IN (0, 0x00) THEN 1 ELSE 0 END), 0)
            AS total_inactive_products
    FROM tb_products AS p
    WHERE NOT EXISTS (
        SELECT 1
        FROM tbd_products_categories AS pc
        WHERE pc.product_ID = p.ID
    )
)
SELECT
    category_id,
    category_path,
    category_level,
    total_products,
    total_active_products,
    total_inactive_products,
    (SELECT total_uncategorized_products FROM uncategorized_totals)
        AS total_uncategorized_products
FROM category_totals

UNION ALL

SELECT
    NULL AS category_id,
    'SIN CATEGORÍAS' AS category_path,
    NULL AS category_level,
    ut.total_uncategorized_products AS total_products,
    ut.total_active_products,
    ut.total_inactive_products,
    ut.total_uncategorized_products
FROM uncategorized_totals AS ut
ORDER BY category_id IS NULL, category_id;
