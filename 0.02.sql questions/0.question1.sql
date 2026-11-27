-- --------------------------------------------------------------------
-- vw_q1_net_sales_by_category_fiscal_period
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q1_net_sales_by_category_fiscal_period AS
SELECT
    d.fiscal_year,
    d.fiscal_period,
    d.fiscal_period_label,
    p.category,
    SUM(s.net_amount) AS total_net_sales

FROM workspace.dischem.vw_fact_sales_line s

INNER JOIN workspace.dischem.vw_dim_date d
    ON s.date_key = d.date_key

INNER JOIN workspace.dischem.vw_dim_product p
    ON s.product_key = p.product_key

WHERE d.fiscal_year IN (2026, 2027)

GROUP BY
    d.fiscal_year,
    d.fiscal_period,
    d.fiscal_period_label,
    p.category;


 --------------------------------------------------------------------
-- vw_q1_category_sales_growth
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q1_category_sales_growth AS
SELECT
    category,

    ROUND(SUM(
        CASE WHEN fiscal_year = 2026
        THEN total_net_sales ELSE 0 END
    ), 2) AS fy2026_net_sales,

    ROUND(SUM(
        CASE WHEN fiscal_year = 2027
        THEN total_net_sales ELSE 0 END
    ), 2) AS fy2027_net_sales,

    ROUND(
        SUM(CASE WHEN fiscal_year = 2027
            THEN total_net_sales ELSE 0 END)
        -
        SUM(CASE WHEN fiscal_year = 2026
            THEN total_net_sales ELSE 0 END),
        2
    ) AS sales_difference,

    ROUND(
        (
            SUM(CASE WHEN fiscal_year = 2027
                THEN total_net_sales ELSE 0 END)
            -
            SUM(CASE WHEN fiscal_year = 2026
                THEN total_net_sales ELSE 0 END)
        )
        /
        NULLIF(
            SUM(CASE WHEN fiscal_year = 2026
                THEN total_net_sales ELSE 0 END),
            0
        ) * 100,
        2
    ) AS growth_percentage

FROM workspace.dischem.vw_q1_net_sales_by_category_fiscal_period

WHERE
    (fiscal_year = 2026 AND fiscal_period BETWEEN 1 AND 4)
    OR
    (fiscal_year = 2027 AND fiscal_period BETWEEN 1 AND 4)

GROUP BY category;
