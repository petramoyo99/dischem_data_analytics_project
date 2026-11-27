
 --------------------------------------------------------------------
-- vw_q4_gold_vs_marketing
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q4_gold_vs_marketing AS
WITH gold_sales AS (
    SELECT
        CAST(DATE_TRUNC('MONTH', d.date_key) AS DATE)
            AS sales_month,
        p.category,
        SUM(s.net_amount) AS gold_net_sales
    FROM workspace.dischem.vw_fact_sales_line s
    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key
    INNER JOIN workspace.dischem.vw_dim_product p
        ON s.product_key = p.product_key
    GROUP BY
        CAST(DATE_TRUNC('MONTH', d.date_key) AS DATE),
        p.category
)
SELECT
    g.sales_month,
    g.category,
    ROUND(g.gold_net_sales, 2) AS gold_net_sales,
    ROUND(m.sales_value, 2) AS marketing_sales,
    ROUND(g.gold_net_sales - m.sales_value, 2)
        AS difference
FROM gold_sales g
INNER JOIN workspace.dischem.vw_mkt_category_month m
    ON g.sales_month = m.month
    AND g.category = m.category;

