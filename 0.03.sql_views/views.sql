-- Dis-Chem Data Analyst Practice Project
-- Databricks SQL version generated from the 27 view definitions exported
-- from workspace.dischem on 20 November 2026.
-- Run after the ten base tables have been created and loaded.
-- This file recreates the source views first, then the analytical views.
-- Note: this is the Databricks practice version, not yet DuckDB-tested.


-- --------------------------------------------------------------------
-- vw_dim_customer
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_customer AS
SELECT *
FROM workspace.dischem.dim_customer;


-- --------------------------------------------------------------------
-- vw_dim_date
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_date AS
SELECT *
FROM workspace.dischem.dim_date;


-- --------------------------------------------------------------------
-- vw_dim_product
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_product AS
SELECT *
FROM workspace.dischem.dim_product;


-- --------------------------------------------------------------------
-- vw_dim_store
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_store AS
SELECT *
FROM workspace.dischem.dim_store;


-- --------------------------------------------------------------------
-- vw_fact_campaign_audience
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_fact_campaign_audience AS
SELECT *
FROM workspace.dischem.fact_campaign_audience;


-- --------------------------------------------------------------------
-- vw_fact_sales_line
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_fact_sales_line AS
SELECT *
FROM workspace.dischem.fact_sales_line;


-- --------------------------------------------------------------------
-- vw_legacy_report_figures
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_legacy_report_figures AS
SELECT *
FROM workspace.dischem.legacy_report_figures;


-- --------------------------------------------------------------------
-- vw_legacy_reports
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_legacy_reports AS
SELECT *
FROM workspace.dischem.legacy_reports;


-- --------------------------------------------------------------------
-- vw_mkt_category_month
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_mkt_category_month AS
SELECT *
FROM workspace.dischem.mkt_category_month;


-- --------------------------------------------------------------------
-- vw_product_cost_greg
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_product_cost_greg AS
SELECT *
FROM workspace.dischem.product_cost_greg;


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


-- --------------------------------------------------------------------
-- vw_q1_category_sales_growth
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q2_member_count
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q2_member_count AS
SELECT
    COUNT(DISTINCT customer_key) AS unique_members,
    COUNT(*) AS customer_tier_records,
    SUM(
        CASE
            WHEN is_current_tier = true THEN 1
            ELSE 0
        END
    ) AS current_tier_records
FROM workspace.dischem.vw_dim_customer;


-- --------------------------------------------------------------------
-- vw_q2_member_annual_spend
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q2_member_annual_spend AS
WITH fy2026_sales AS (
    SELECT
        s.customer_key,
        SUM(s.net_amount) AS annual_net_spend,
        COUNT(s.sales_line_key) AS sales_lines
    FROM workspace.dischem.vw_fact_sales_line s
    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key
    WHERE d.fiscal_year = 2026
      AND s.customer_key IS NOT NULL
    GROUP BY s.customer_key
)
SELECT
    c.customer_key,
    c.tier,
    c.province,
    c.age_band,
    COALESCE(f.annual_net_spend, 0) AS annual_net_spend,
    COALESCE(f.sales_lines, 0) AS sales_lines
FROM workspace.dischem.vw_dim_customer c
LEFT JOIN fy2026_sales f
    ON c.customer_key = f.customer_key
WHERE c.is_current_tier = true;


-- --------------------------------------------------------------------
-- vw_q2_member_tier_distribution
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q2_member_tier_distribution AS
SELECT
    tier,
    COUNT(DISTINCT customer_key) AS member_count,
    ROUND(
        COUNT(DISTINCT customer_key) * 100.0
        / SUM(COUNT(DISTINCT customer_key)) OVER (),
        2
    ) AS percentage_of_members
FROM workspace.dischem.vw_dim_customer
WHERE is_current_tier = true
GROUP BY tier;


-- --------------------------------------------------------------------
-- vw_q2_spend_by_tier
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q2_spend_by_tier AS
SELECT
    c.tier,

    COUNT(DISTINCT s.customer_key)
        AS purchasing_members,

    ROUND(SUM(s.net_amount), 2)
        AS total_net_sales,

    ROUND(
        SUM(s.net_amount)
        / COUNT(DISTINCT s.customer_key),
        2
    ) AS average_spend_per_member

FROM workspace.dischem.vw_fact_sales_line s

INNER JOIN workspace.dischem.vw_dim_date d
    ON s.date_key = d.date_key

INNER JOIN workspace.dischem.vw_dim_customer c
    ON s.customer_key = c.customer_key
    AND s.date_key BETWEEN c.tier_valid_from
                       AND c.tier_valid_to

WHERE d.fiscal_year = 2026
  AND s.customer_key IS NOT NULL

GROUP BY c.tier;


-- --------------------------------------------------------------------
-- vw_q3_monthly_sales_trend
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q3_category_growth
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q3_store_growth
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q3_store_volume_analysis
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q4_gold_vs_marketing
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q5_campaign_member_spend
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q5_campaign_member_spend AS
WITH pre_campaign AS (
    SELECT
        s.customer_key,
        SUM(s.net_amount) AS pre_campaign_spend
    FROM workspace.dischem.vw_fact_sales_line s
    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key
    WHERE d.date_key >= DATE '2025-12-08'
      AND d.date_key < DATE '2026-03-02'
    GROUP BY s.customer_key
),

post_campaign AS (
    SELECT
        s.customer_key,
        SUM(s.net_amount) AS post_campaign_spend
    FROM workspace.dischem.vw_fact_sales_line s
    INNER JOIN workspace.dischem.vw_dim_date d
        ON s.date_key = d.date_key
    WHERE d.date_key >= DATE '2026-03-02'
      AND d.date_key < DATE '2026-05-25'
    GROUP BY s.customer_key
)

SELECT
    a.campaign_id,
    a.campaign_name,
    a.customer_key,
    a.audience_group,
    a.sent_date,
    COALESCE(pre.pre_campaign_spend, 0) AS pre_campaign_spend,
    COALESCE(post.post_campaign_spend, 0) AS post_campaign_spend
FROM workspace.dischem.vw_fact_campaign_audience a
LEFT JOIN pre_campaign pre
    ON a.customer_key = pre.customer_key
LEFT JOIN post_campaign post
    ON a.customer_key = post.customer_key
WHERE a.campaign_id = 'WC-2026-03';


-- --------------------------------------------------------------------
-- vw_q5_campaign_group_summary
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q5_campaign_group_summary AS
SELECT
    audience_group,
    COUNT(DISTINCT customer_key) AS total_members,

    SUM(CASE
        WHEN pre_campaign_spend > 0 THEN 1
        ELSE 0
    END) AS members_with_pre_spend,

    SUM(CASE
        WHEN post_campaign_spend > 0 THEN 1
        ELSE 0
    END) AS members_with_post_spend,

    ROUND(SUM(pre_campaign_spend), 2) AS total_pre_campaign_spend,
    ROUND(AVG(pre_campaign_spend), 2) AS average_pre_campaign_spend,

    ROUND(SUM(post_campaign_spend), 2) AS total_post_campaign_spend,
    ROUND(AVG(post_campaign_spend), 2) AS average_post_campaign_spend

FROM workspace.dischem.vw_q5_campaign_member_spend
GROUP BY audience_group;


-- --------------------------------------------------------------------
-- vw_q5_campaign_effect
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q5_campaign_effect AS
SELECT
    ROUND(
        MAX(CASE WHEN audience_group = 'treatment'
            THEN average_post_campaign_spend END)
        -
        MAX(CASE WHEN audience_group = 'treatment'
            THEN average_pre_campaign_spend END),
        2
    ) AS treatment_spend_change,

    ROUND(
        MAX(CASE WHEN audience_group = 'holdout'
            THEN average_post_campaign_spend END)
        -
        MAX(CASE WHEN audience_group = 'holdout'
            THEN average_pre_campaign_spend END),
        2
    ) AS holdout_spend_change,

    ROUND(
        (
            MAX(CASE WHEN audience_group = 'treatment'
                THEN average_post_campaign_spend END)
            -
            MAX(CASE WHEN audience_group = 'treatment'
                THEN average_pre_campaign_spend END)
        )
        -
        (
            MAX(CASE WHEN audience_group = 'holdout'
                THEN average_post_campaign_spend END)
            -
            MAX(CASE WHEN audience_group = 'holdout'
                THEN average_pre_campaign_spend END)
        ),
        2
    ) AS difference_in_differences

FROM workspace.dischem.vw_q5_campaign_group_summary;


-- --------------------------------------------------------------------
-- vw_q5_campaign_sample_size
-- --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_q5_campaign_sample_size AS
WITH group_statistics AS (
    SELECT
        audience_group,
        COUNT(*) AS members,
        AVG(post_campaign_spend) AS average_spend,
        STDDEV_SAMP(post_campaign_spend) AS standard_deviation
    FROM workspace.dischem.vw_q5_campaign_member_spend
    GROUP BY audience_group
),

combined_statistics AS (
    SELECT
        MAX(CASE WHEN audience_group = 'holdout'
            THEN average_spend END) AS holdout_average_spend,

        MAX(CASE WHEN audience_group = 'treatment'
            THEN average_spend END) AS treatment_average_spend,

        MAX(CASE WHEN audience_group = 'holdout'
            THEN standard_deviation END) AS holdout_stddev,

        MAX(CASE WHEN audience_group = 'treatment'
            THEN standard_deviation END) AS treatment_stddev

    FROM group_statistics
),

sample_calculation AS (
    SELECT
        *,
        SQRT(
            (POWER(holdout_stddev, 2)
            + POWER(treatment_stddev, 2)) / 2
        ) AS pooled_standard_deviation,

        holdout_average_spend * 0.05 AS target_uplift

    FROM combined_statistics
)

SELECT
    ROUND(holdout_average_spend, 2) AS holdout_average_spend,
    ROUND(treatment_average_spend, 2) AS treatment_average_spend,
    ROUND(pooled_standard_deviation, 2) AS pooled_standard_deviation,
    ROUND(target_uplift, 2) AS target_5_percent_uplift,

    CEIL(
        2 * POWER(1.96 + 0.841621, 2)
        * POWER(pooled_standard_deviation, 2)
        / POWER(target_uplift, 2)
    ) AS required_members_per_group,

    2 * CEIL(
        2 * POWER(1.96 + 0.841621, 2)
        * POWER(pooled_standard_deviation, 2)
        / POWER(target_uplift, 2)
    ) AS total_required_members

FROM sample_calculation;


-- --------------------------------------------------------------------
-- vw_q6_legacy_report_usage
-- --------------------------------------------------------------------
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


-- --------------------------------------------------------------------
-- vw_q6_r01_march_reconciliation
-- --------------------------------------------------------------------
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
