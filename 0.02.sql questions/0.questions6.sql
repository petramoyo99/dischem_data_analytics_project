
 --------------------------------------------------------------------
-- vw_q6_legacy_report_usage
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q6_legacy_report_usage AS
SELECT
    report_id,
    report_name,
    tool,
    owner_team,
    refresh,
    definition,
    views_90d,
    last_viewed
FROM workspace.dischem.vw_legacy_reports;


 --------------------------------------------------------------------
-- vw_q6_r01_march_reconciliation
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q6_r01_march_reconciliation AS
WITH gold_sales AS (
    SELECT
        p.category,
        SUM(s.gross_amount) AS gold_gross_sales,
        SUM(s.discount_amount) AS gold_discounts,
        SUM(s.dispensing_fee) AS gold_fees,
        SUM(s.net_amount) AS gold_net_sales
    FROM workspace.dischem.vw_fact_sales_line s
    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key
    INNER JOIN workspace.dischem.vw_dim_product p
        ON s.product_key = p.product_key
    WHERE d.date_key >= DATE '2026-03-01'
      AND d.date_key < DATE '2026-04-01'
    GROUP BY p.category
),

r01_sales AS (
    SELECT
        dimension AS category,
        value AS r01_sales_value
    FROM workspace.dischem.vw_legacy_report_figures
    WHERE report_id = 'R01'
      AND as_of LIKE '2026-03%'
      AND measure = 'Sales value'
)

SELECT
    r.category,
    ROUND(r.r01_sales_value, 2) AS r01_sales_value,
    ROUND(g.gold_gross_sales, 2) AS gold_gross_sales,
    ROUND(r.r01_sales_value - g.gold_gross_sales, 2) AS difference,
    ROUND(g.gold_discounts, 2) AS gold_discounts,
    ROUND(g.gold_fees, 2) AS gold_fees,
    ROUND(g.gold_net_sales, 2) AS gold_net_sales
FROM r01_sales r
INNER JOIN gold_sales g
    ON r.category = g.category;
