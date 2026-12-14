/*
4.2 – Understand Warehouse Ordering Behaviour
Database: PostgreSQL
Purpose: Analyse how warehouses manage procurement demand and how ordering
behaviour differs by product category, supplier and purchase priority.

Main analyses:
1. Warehouse procurement performance
2. Product category ordering behaviour
3. Warehouse-wise product category demand
4. Warehouse-wise category spending
5. Supplier usage by warehouse
6. Purchase priority by warehouse
7. Monthly warehouse ordering trends
8. Warehouse procurement contribution
*/

-- 1. WAREHOUSE PROCUREMENT PERFORMANCE
-- Which warehouses place the highest number of purchase orders,
-- order the highest quantities and contribute the most spending?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    w.region,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending,
    ROUND(AVG(p.total_cost), 2) AS avg_order_value,
    ROUND(
        SUM(p.total_cost) / NULLIF(SUM(p.quantity_ordered), 0),
        2
    ) AS avg_cost_per_unit
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id, w.warehouse_name, w.city, w.region
ORDER BY total_quantity DESC;


-- 2. PRODUCT CATEGORY ORDERING BEHAVIOUR
-- Which product categories are ordered most frequently and which
-- categories generate the highest procurement spending?
SELECT
    product_category,
    COUNT(DISTINCT po_id) AS total_orders,
    SUM(quantity_ordered) AS total_quantity,
    SUM(total_cost) AS total_spending,
    ROUND(AVG(quantity_ordered), 2) AS avg_quantity_per_order,
    ROUND(AVG(total_cost), 2) AS avg_order_value
FROM purchase_orders
GROUP BY product_category
ORDER BY total_quantity DESC;


-- 3. WAREHOUSE-WISE PRODUCT CATEGORY DEMAND
-- Which warehouses purchase the highest quantity in each product category?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    p.product_category,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id, w.warehouse_name, w.city, p.product_category
ORDER BY
    p.product_category,
    total_quantity DESC;


-- 4. WAREHOUSE-WISE PRODUCT CATEGORY SPENDING
-- Which warehouses spend the most on each product category?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    w.city,
    p.product_category,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id, w.warehouse_name, w.city, p.product_category
ORDER BY
    p.product_category,
    total_spending DESC;


-- 5. SUPPLIER USAGE BY WAREHOUSE
-- Which suppliers are used most by each warehouse, and how much
-- procurement spending is associated with those supplier relationships?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    s.supplier_id,
    s.supplier_name,
    s.supplier_category,
    s.reliability_rating,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
JOIN suppliers s
    ON p.supplier_id = s.supplier_id
GROUP BY
    w.warehouse_id, w.warehouse_name,
    s.supplier_id, s.supplier_name,
    s.supplier_category, s.reliability_rating
ORDER BY
    w.warehouse_id,
    total_spending DESC;


-- 6. PURCHASE PRIORITY BY WAREHOUSE
-- How does each warehouse distribute its orders across Standard,
-- Bulk and Urgent priorities?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    p.order_priority,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending,
    ROUND(AVG(p.total_cost), 2) AS avg_order_value
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id, w.warehouse_name, p.order_priority
ORDER BY
    w.warehouse_id,
    total_orders DESC;


-- 7. MONTHLY WAREHOUSE ORDERING TRENDS
-- How does purchase demand change month by month for each warehouse?
SELECT
    w.warehouse_id,
    w.warehouse_name,
    TO_CHAR(p.order_date, 'YYYY-MM') AS order_month,
    COUNT(DISTINCT p.po_id) AS total_orders,
    SUM(p.quantity_ordered) AS total_quantity,
    SUM(p.total_cost) AS total_spending
FROM purchase_orders p
JOIN warehouses w
    ON p.warehouse_id = w.warehouse_id
GROUP BY
    w.warehouse_id, w.warehouse_name,
    TO_CHAR(p.order_date, 'YYYY-MM')
ORDER BY
    w.warehouse_id,
    order_month;


-- 8. WAREHOUSE PROCUREMENT CONTRIBUTION
-- What percentage of total procurement spending is contributed by
-- each warehouse?
WITH warehouse_spending AS (
    SELECT
        w.warehouse_id,
        w.warehouse_name,
        COUNT(DISTINCT p.po_id) AS total_orders,
        SUM(p.quantity_ordered) AS total_quantity,
        SUM(p.total_cost) AS total_spending
    FROM purchase_orders p
    JOIN warehouses w
        ON p.warehouse_id = w.warehouse_id
    GROUP BY w.warehouse_id, w.warehouse_name
)
SELECT
    warehouse_id,
    warehouse_name,
    total_orders,
    total_quantity,
    total_spending,
    ROUND(
        total_spending * 100.0 /
        NULLIF(SUM(total_spending) OVER (), 0),
        2
    ) AS spending_contribution_percentage
FROM warehouse_spending
ORDER BY total_spending DESC;
