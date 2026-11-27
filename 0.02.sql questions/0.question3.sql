 --------------------------------------------------------------------
-- vw_q3_monthly_sales_trend
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q3_monthly_sales_trend AS
SELECT
    CAST(DATE_TRUNC('MONTH', d.date_key) AS DATE)
        AS sales_month,

    ROUND(SUM(s.net_amount), 2)
        AS total_net_sales,

    SUM(s.quantity)
        AS total_units_sold,

    ROUND(
        SUM(s.net_amount) / NULLIF(SUM(s.quantity), 0),
        2
    ) AS average_net_revenue_per_unit

FROM workspace.dischem.vw_fact_sales_line s

INNER JOIN workspace.dischem.vw_dim_date d
    ON s.date_key = d.date_key

WHERE d.date_key >= DATE '2025-01-01'
  AND d.date_key < DATE '2026-07-01'

GROUP BY CAST(DATE_TRUNC('MONTH', d.date_key) AS DATE);


 --------------------------------------------------------------------
-- vw_q3_category_growth
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q3_category_growth AS
WITH category_sales AS (
    SELECT
        p.category,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2025-01-01'
                 AND d.date_key < DATE '2025-07-01'
                THEN s.net_amount
                ELSE 0
            END
        ) AS sales_2025,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2026-01-01'
                 AND d.date_key < DATE '2026-07-01'
                THEN s.net_amount
                ELSE 0
            END
        ) AS sales_2026,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2025-01-01'
                 AND d.date_key < DATE '2025-07-01'
                THEN s.quantity
                ELSE 0
            END
        ) AS units_2025,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2026-01-01'
                 AND d.date_key < DATE '2026-07-01'
                THEN s.quantity
                ELSE 0
            END
        ) AS units_2026

    FROM workspace.dischem.vw_fact_sales_line s

    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key

    INNER JOIN workspace.dischem.vw_dim_product p
        ON s.product_key = p.product_key

    WHERE d.date_key >= DATE '2025-01-01'
      AND d.date_key < DATE '2026-07-01'

    GROUP BY p.category
)

SELECT
    category,
    ROUND(sales_2025, 2) AS sales_2025,
    ROUND(sales_2026, 2) AS sales_2026,
    ROUND(sales_2026 - sales_2025, 2) AS sales_difference,

    ROUND(
        (sales_2026 - sales_2025) * 100.0
        / NULLIF(sales_2025, 0),
        2
    ) AS sales_growth_percentage,

    units_2025,
    units_2026,

    ROUND(
        (units_2026 - units_2025) * 100.0
        / NULLIF(units_2025, 0),
        2
    ) AS unit_growth_percentage

FROM category_sales;


 --------------------------------------------------------------------
-- vw_q3_store_growth
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q3_store_growth AS
WITH store_sales AS (
    SELECT
        st.store_key,
        st.store_name,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2025-01-01'
                 AND d.date_key < DATE '2025-07-01'
                THEN s.net_amount
                ELSE 0
            END
        ) AS sales_2025,

        SUM(
            CASE
                WHEN d.date_key >= DATE '2026-01-01'
                 AND d.date_key < DATE '2026-07-01'
                THEN s.net_amount
                ELSE 0
            END
        ) AS sales_2026

    FROM workspace.dischem.vw_fact_sales_line s

    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key

    INNER JOIN workspace.dischem.vw_dim_store st
        ON s.store_key = st.store_key

    WHERE d.date_key >= DATE '2025-01-01'
      AND d.date_key < DATE '2026-07-01'

    GROUP BY
        st.store_key,
        st.store_name
)

SELECT
    store_key,
    store_name,
    ROUND(sales_2025, 2) AS sales_2025,
    ROUND(sales_2026, 2) AS sales_2026,
    ROUND(sales_2026 - sales_2025, 2) AS sales_difference,

    ROUND(
        (sales_2026 - sales_2025) * 100.0
        / NULLIF(sales_2025, 0),
        2
    ) AS growth_percentage

FROM store_sales;


 --------------------------------------------------------------------
-- vw_q3_store_volume_analysis
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q3_store_volume_analysis AS
SELECT
    st.store_key,
    st.store_name,

    SUM(CASE
        WHEN d.date_key >= DATE '2025-01-01'
         AND d.date_key < DATE '2025-07-01'
        THEN s.net_amount ELSE 0
    END) AS sales_2025,

    SUM(CASE
        WHEN d.date_key >= DATE '2026-01-01'
         AND d.date_key < DATE '2026-07-01'
        THEN s.net_amount ELSE 0
    END) AS sales_2026,

    SUM(CASE
        WHEN d.date_key >= DATE '2025-01-01'
         AND d.date_key < DATE '2025-07-01'
        THEN s.quantity ELSE 0
    END) AS units_2025,

    SUM(CASE
        WHEN d.date_key >= DATE '2026-01-01'
         AND d.date_key < DATE '2026-07-01'
        THEN s.quantity ELSE 0
    END) AS units_2026

FROM workspace.dischem.vw_fact_sales_line s

INNER JOIN workspace.dischem.vw_dim_date d
    ON s.date_key = d.date_key

INNER JOIN workspace.dischem.vw_dim_store st
    ON s.store_key = st.store_key

WHERE d.date_key >= DATE '2025-01-01'
  AND d.date_key < DATE '2026-07-01'

GROUP BY
    st.store_key,
    st.store_name;