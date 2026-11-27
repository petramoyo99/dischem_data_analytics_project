-- DIS-CHEM DATA ANALYST PRACTICE PROJECT
-- INVESTIGATION 01: DATA QUALITY AND SOURCE PROFILING
-- Run in Databricks SQL after the ten source tables have been loaded.
-- These are investigative checks; they do not change source data.

-- 1. Source table row counts
SELECT 'fact_sales_line' AS table_name, COUNT(*) AS row_count FROM workspace.dischem.fact_sales_line
UNION ALL SELECT 'dim_customer', COUNT(*) FROM workspace.dischem.dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM workspace.dischem.dim_product
UNION ALL SELECT 'dim_store', COUNT(*) FROM workspace.dischem.dim_store
UNION ALL SELECT 'dim_date', COUNT(*) FROM workspace.dischem.dim_date
UNION ALL SELECT 'fact_campaign_audience', COUNT(*) FROM workspace.dischem.fact_campaign_audience
UNION ALL SELECT 'legacy_reports', COUNT(*) FROM workspace.dischem.legacy_reports
UNION ALL SELECT 'legacy_report_figures', COUNT(*) FROM workspace.dischem.legacy_report_figures
UNION ALL SELECT 'product_cost_greg', COUNT(*) FROM workspace.dischem.product_cost_greg
UNION ALL SELECT 'mkt_category_month', COUNT(*) FROM workspace.dischem.mkt_category_month;

-- 2. Sales amount reconciliation: gross - discount + dispensing fee = net
SELECT
    COUNT(*) AS sales_lines,
    ROUND(SUM(gross_amount), 2) AS gross_sales,
    ROUND(SUM(discount_amount), 2) AS discounts,
    ROUND(SUM(dispensing_fee), 2) AS dispensing_fees,
    ROUND(SUM(net_amount), 2) AS net_sales,
    SUM(CASE WHEN ABS(net_amount - (gross_amount - discount_amount + dispensing_fee)) > 0.01
             THEN 1 ELSE 0 END) AS formula_mismatch_rows
FROM workspace.dischem.fact_sales_line;

-- 3. Duplicate sales-line key check
SELECT sales_line_key, COUNT(*) AS occurrences
FROM workspace.dischem.fact_sales_line
GROUP BY sales_line_key
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- 4. Missing customer link / walk-in trade
SELECT
    CASE WHEN customer_key IS NULL THEN 'Unlinked / walk-in' ELSE 'Linked customer' END AS customer_link_status,
    COUNT(*) AS sales_lines,
    ROUND(SUM(net_amount), 2) AS net_sales
FROM workspace.dischem.fact_sales_line
GROUP BY CASE WHEN customer_key IS NULL THEN 'Unlinked / walk-in' ELSE 'Linked customer' END;

-- 5. Unmatched product, store and date keys
SELECT 'product_key' AS key_name, COUNT(*) AS unmatched_rows
FROM workspace.dischem.fact_sales_line s
LEFT JOIN workspace.dischem.dim_product p ON s.product_key = p.product_key
WHERE p.product_key IS NULL
UNION ALL
SELECT 'store_key', COUNT(*)
FROM workspace.dischem.fact_sales_line s
LEFT JOIN workspace.dischem.dim_store st ON s.store_key = st.store_key
WHERE st.store_key IS NULL
UNION ALL
SELECT 'date_key', COUNT(*)
FROM workspace.dischem.fact_sales_line s
LEFT JOIN workspace.dischem.dim_date d ON s.date_key = d.date_key
WHERE d.date_key IS NULL
UNION ALL
SELECT 'non-null customer_key', COUNT(*)
FROM workspace.dischem.fact_sales_line s
LEFT JOIN workspace.dischem.dim_customer c ON s.customer_key = c.customer_key
WHERE s.customer_key IS NOT NULL AND c.customer_key IS NULL;

-- 6. Negative quantities: investigate as returns or reversals; do not remove automatically
SELECT
    COUNT(*) AS negative_quantity_lines,
    ROUND(SUM(quantity), 2) AS net_negative_units,
    ROUND(SUM(net_amount), 2) AS net_amount_on_negative_quantity_lines
FROM workspace.dischem.fact_sales_line
WHERE quantity < 0;

-- 7. Negative discounts and dispensing fees: inspect sign conventions / reversals
SELECT
    SUM(CASE WHEN discount_amount < 0 THEN 1 ELSE 0 END) AS negative_discount_rows,
    ROUND(SUM(CASE WHEN discount_amount < 0 THEN discount_amount ELSE 0 END), 2) AS negative_discount_value,
    SUM(CASE WHEN dispensing_fee < 0 THEN 1 ELSE 0 END) AS negative_fee_rows,
    ROUND(SUM(CASE WHEN dispensing_fee < 0 THEN dispensing_fee ELSE 0 END), 2) AS negative_fee_value
FROM workspace.dischem.fact_sales_line;

-- 8. Customer tier history versus unique members
SELECT
    COUNT(*) AS customer_tier_history_rows,
    COUNT(DISTINCT customer_key) AS unique_members,
    SUM(CASE WHEN is_current_tier = true THEN 1 ELSE 0 END) AS current_tier_rows
FROM workspace.dischem.dim_customer;

-- 9. Product-cost coverage: compare received cost rows with product master
SELECT
    COUNT(*) AS cost_rows,
    COUNT(DISTINCT product_key) AS products_with_cost,
    (SELECT COUNT(DISTINCT product_key) FROM workspace.dischem.dim_product) AS products_in_product_dimension
FROM workspace.dischem.product_cost_greg;

-- 10. Campaign audience sizes and send-date patterns
SELECT
    campaign_id,
    campaign_name,
    audience_group,
    COUNT(DISTINCT customer_key) AS members,
    MIN(sent_date) AS first_sent_date,
    MAX(sent_date) AS last_sent_date,
    SUM(CASE WHEN sent_date IS NULL THEN 1 ELSE 0 END) AS null_sent_date_rows
FROM workspace.dischem.fact_campaign_audience
GROUP BY campaign_id, campaign_name, audience_group
ORDER BY campaign_id, audience_group;

-- 11. Marketing source coverage by month and category
SELECT
    COUNT(*) AS marketing_rows,
    COUNT(DISTINCT month) AS distinct_months,
    COUNT(DISTINCT category) AS distinct_categories,
    ROUND(SUM(sales_value), 2) AS total_marketing_sales
FROM workspace.dischem.mkt_category_month;

-- 12. Legacy report usage: lowest-viewed reports for owner review
SELECT report_id, report_name, owner_team, views_90d, last_viewed
FROM workspace.dischem.legacy_reports
ORDER BY views_90d ASC, last_viewed ASC;
