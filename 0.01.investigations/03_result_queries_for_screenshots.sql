-- DIS-CHEM PRACTICE PROJECT
-- RESULT QUERIES FOR SCREENSHOTS
-- Run these AFTER running views.sql.
-- Each numbered section produces a result table you can screenshot in Databricks.

-- =========================================================
-- QUESTION 1: NET SALES BY CATEGORY AND FISCAL PERIOD
-- Screenshot 1A: all categories by FY2026 and FY2027 period
-- =========================================================
SELECT
    fiscal_year,
    fiscal_period,
    fiscal_period_label,
    category,
    ROUND(total_net_sales, 2) AS total_net_sales
FROM workspace.dischem.vw_q1_net_sales_by_category_fiscal_period
ORDER BY fiscal_year, fiscal_period, category;

-- Screenshot 1B: like-for-like category growth, P01-P04
SELECT
    category,
    fy2026_net_sales,
    fy2027_net_sales,
    sales_difference,
    growth_percentage
FROM workspace.dischem.vw_q1_category_sales_growth
ORDER BY growth_percentage DESC;


-- =========================================================
-- QUESTION 2: MEMBER COUNT AND AVERAGE ANNUAL SPEND
-- Screenshot 2A: total member counts
-- =========================================================
SELECT *
FROM workspace.dischem.vw_q2_member_count;

-- Screenshot 2B: registered-member and purchasing-member averages
SELECT
    COUNT(*) AS registered_members,
    SUM(CASE WHEN annual_net_spend > 0 THEN 1 ELSE 0 END)
        AS members_with_positive_spend,
    ROUND(SUM(annual_net_spend), 2) AS total_member_net_sales,
    ROUND(AVG(annual_net_spend), 2)
        AS average_spend_per_registered_member,
    ROUND(
        SUM(annual_net_spend)
        / NULLIF(SUM(CASE WHEN annual_net_spend > 0 THEN 1 ELSE 0 END), 0),
        2
    ) AS average_spend_per_positive_spend_member
FROM workspace.dischem.vw_q2_member_annual_spend;

-- Screenshot 2C: current member tier distribution
SELECT *
FROM workspace.dischem.vw_q2_member_tier_distribution
ORDER BY member_count DESC;

-- Screenshot 2D: FY2026 spend by tier, tier active on sale date
SELECT *
FROM workspace.dischem.vw_q2_spend_by_tier
ORDER BY average_spend_per_member DESC;


-- =========================================================
-- QUESTION 3: SALES GROWTH OVER 18 MONTHS
-- Screenshot 3A: monthly sales, units and average revenue per unit
-- =========================================================
SELECT *
FROM workspace.dischem.vw_q3_monthly_sales_trend
ORDER BY sales_month;

-- Screenshot 3B: six-month overall comparison Jan-Jun 2025 vs Jan-Jun 2026
SELECT
    ROUND(SUM(CASE WHEN sales_month >= DATE '2025-01-01'
                    AND sales_month < DATE '2025-07-01'
                   THEN total_net_sales ELSE 0 END), 2) AS sales_jan_jun_2025,
    ROUND(SUM(CASE WHEN sales_month >= DATE '2026-01-01'
                    AND sales_month < DATE '2026-07-01'
                   THEN total_net_sales ELSE 0 END), 2) AS sales_jan_jun_2026,
    SUM(CASE WHEN sales_month >= DATE '2025-01-01'
              AND sales_month < DATE '2025-07-01'
             THEN total_units_sold ELSE 0 END) AS units_jan_jun_2025,
    SUM(CASE WHEN sales_month >= DATE '2026-01-01'
              AND sales_month < DATE '2026-07-01'
             THEN total_units_sold ELSE 0 END) AS units_jan_jun_2026,
    ROUND(
        (
          SUM(CASE WHEN sales_month >= DATE '2026-01-01'
                    AND sales_month < DATE '2026-07-01'
                   THEN total_net_sales ELSE 0 END)
          -
          SUM(CASE WHEN sales_month >= DATE '2025-01-01'
                    AND sales_month < DATE '2025-07-01'
                   THEN total_net_sales ELSE 0 END)
        ) * 100.0
        / NULLIF(
          SUM(CASE WHEN sales_month >= DATE '2025-01-01'
                    AND sales_month < DATE '2025-07-01'
                   THEN total_net_sales ELSE 0 END), 0
        ), 2
    ) AS sales_growth_percentage
FROM workspace.dischem.vw_q3_monthly_sales_trend;

-- Screenshot 3C: category sales and unit growth
SELECT *
FROM workspace.dischem.vw_q3_category_growth
ORDER BY sales_difference DESC;

-- Screenshot 3D: stores ranked by rand increase
SELECT *
FROM workspace.dischem.vw_q3_store_growth
ORDER BY sales_difference DESC;

-- Screenshot 3E: stores ranked by decline / lowest growth
SELECT *
FROM workspace.dischem.vw_q3_store_growth
ORDER BY sales_difference ASC;

-- Screenshot 3F: store sales and unit volumes for the comparison periods
SELECT *
FROM workspace.dischem.vw_q3_store_volume_analysis
ORDER BY store_key;


-- =========================================================
-- QUESTION 4: GOLD LAYER VS MARKETING
-- Screenshot 4A: all 108 month-category comparisons
-- =========================================================
SELECT *
FROM workspace.dischem.vw_q4_gold_vs_marketing
ORDER BY sales_month, category;

-- Screenshot 4B: June 2026 category reconciliation
SELECT
    category,
    gold_net_sales,
    marketing_sales,
    difference
FROM workspace.dischem.vw_q4_gold_vs_marketing
WHERE sales_month = DATE '2026-06-01'
ORDER BY difference DESC;

-- Screenshot 4C: monthly totals and gaps for the full 18 months
SELECT
    sales_month,
    ROUND(SUM(gold_net_sales), 2) AS gold_net_sales,
    ROUND(SUM(marketing_sales), 2) AS marketing_sales,
    ROUND(SUM(difference), 2) AS difference
FROM workspace.dischem.vw_q4_gold_vs_marketing
GROUP BY sales_month
ORDER BY sales_month;


-- =========================================================
-- QUESTION 5: WELLNESS CLUB CAMPAIGN
-- Screenshot 5A: treatment vs holdout group summary
-- =========================================================
SELECT *
FROM workspace.dischem.vw_q5_campaign_group_summary
ORDER BY audience_group;

-- Screenshot 5B: difference-in-differences effect
SELECT *
FROM workspace.dischem.vw_q5_campaign_effect;

-- Screenshot 5C: sample size estimate for a future 5% uplift test
SELECT *
FROM workspace.dischem.vw_q5_campaign_sample_size;


-- =========================================================
-- QUESTION 6: LEGACY REPORTS AND R01
-- Screenshot 6A: all 12 reports with usage
-- =========================================================
SELECT *
FROM workspace.dischem.vw_q6_legacy_report_usage
ORDER BY views_90d ASC;

-- Screenshot 6B: R01 March 2026 comparison by category
SELECT *
FROM workspace.dischem.vw_q6_r01_march_reconciliation
ORDER BY category;

-- Screenshot 6C: totals for R01 vs gold gross and component totals
SELECT
    ROUND(SUM(r01_sales_value), 2) AS r01_report_total,
    ROUND(SUM(gold_gross_sales), 2) AS gold_gross_total,
    ROUND(SUM(difference), 2) AS total_difference,
    ROUND(SUM(gold_discounts), 2) AS gold_discounts,
    ROUND(SUM(gold_fees), 2) AS gold_dispensing_fees,
    ROUND(SUM(gold_net_sales), 2) AS gold_net_sales
FROM workspace.dischem.vw_q6_r01_march_reconciliation;
