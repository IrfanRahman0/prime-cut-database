-- Prime Cut Halal Steakhouse: queries (MySQL 8)

-- -------------------------------------------------------------
-- QUERY 1: HALAL CHECK
-- -------------------------------------------------------------
-- Halal check: before scheduling a batch, confirm every ingredient
-- in the planned dishes comes from a supplier with a cert that is
-- valid on the batch date. Any dish marked BLOCKED can't be scheduled.
WITH valid_suppliers AS (
    -- suppliers holding at least one cert active on the batch date
    SELECT DISTINCT supplier_id
    FROM halal_certs
    WHERE DATE '2026-12-19' BETWEEN issue_date AND expiry_date
)
SELECT
    d.dish_name,
    COUNT(*)                          AS total_ingredients,
    COUNT(*) - COUNT(vs.supplier_id)  AS uncertified_ingredients,
    CASE
        WHEN COUNT(*) = COUNT(vs.supplier_id) THEN 'OK'
        ELSE 'BLOCKED'
    END                               AS halal_status
FROM dishes d
JOIN dish_ingredients di     ON di.dish_id = d.dish_id
JOIN ingredients i           ON i.ingredient_id = di.ingredient_id
LEFT JOIN valid_suppliers vs ON vs.supplier_id = i.supplier_id
WHERE d.dish_id IN (1, 3, 5)          -- dishes planned for this batch
GROUP BY d.dish_id, d.dish_name
ORDER BY halal_status, d.dish_name;


-- -------------------------------------------------------------
-- QUERY 2: PURCHASE ORDER BY SUPPLIER
-- -------------------------------------------------------------
-- Purchase order: for a given batch date, total how much of each
-- ingredient is needed from each supplier across all batches that
-- day, and flag any supplier without a valid halal cert that date.
SET @order_date = '2026-12-19';

WITH valid_suppliers AS (
    -- suppliers with at least one cert active on the order date
    SELECT DISTINCT supplier_id
    FROM halal_certs
    WHERE @order_date BETWEEN issue_date AND expiry_date
)
SELECT
    s.supplier_name,
    i.ingredient_name,
    -- orders x qty per serving x grams per unit, summed
    ROUND(SUM(bd.num_orders * di.quantity * c.grams_per_unit), 1)
        AS total_grams,
    ROUND(SUM(bd.num_orders * di.quantity * c.grams_per_unit)
        / 453.59, 2) AS total_lbs,
    CASE
        WHEN vs.supplier_id IS NULL THEN 'NO VALID CERT'
        ELSE 'CERT OK'
    END AS cert_status
FROM deliver_batch b
JOIN batch_dishes bd         ON bd.batch_id = b.batch_id
JOIN dish_ingredients di     ON di.dish_id = bd.dish_id
JOIN ingredients i           ON i.ingredient_id = di.ingredient_id
JOIN convert_to_grams c      ON c.ingredient_id = di.ingredient_id
                            AND c.unit = di.unit
JOIN suppliers s             ON s.supplier_id = i.supplier_id
LEFT JOIN valid_suppliers vs ON vs.supplier_id = s.supplier_id
WHERE b.batch_date = @order_date
GROUP BY s.supplier_id, s.supplier_name,
         i.ingredient_id, i.ingredient_name, vs.supplier_id
ORDER BY s.supplier_name, total_grams DESC;
