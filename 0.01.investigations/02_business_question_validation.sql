-- DIS-CHEM DATA ANALYST PRACTICE PROJECT
-- INVESTIGATION 02: BUSINESS QUESTION VALIDATION CHECKS
-- Run after 02_Final_Views/views.sql has been executed.

-- Q1: Compare only like-for-like fiscal periods P01-P04.
SELECT
    fiscal_year,
    fiscal_period,
    fiscal_period_label,
    ROUND(SUM(total_net_sales), 2) AS net_sales
FROM workspace.dischem.vw_q1_net_sales_by_category_fiscal_period
WHERE fiscal_period BETWEEN 1 AND 4
GROUP BY fiscal_year, fiscal_period, fiscal_period_label
ORDER BY fiscal_year, fiscal_period;

-- Q2: Compare average annual spend using an explicit denominator.
SELECT
    COUNT(*) AS registered_members,
    SUM(CASE WHEN annual_net_spend > 0 THEN 1 ELSE 0 END) AS purchasing_members,
    ROUND(SUM(annual_net_spend), 2) AS total_member_spend,
    ROUND(AVG(annual_net_spend), 2) AS average_per_registered_member,
    ROUND(SUM(annual_net_spend) / NULLIF(SUM(CASE WHEN annual_net_spend > 0 THEN 1 ELSE 0 END), 0), 2)
        AS average_per_purchasing_member
FROM workspace.dischem.vw_q2_member_annual_spend;

-- Q3: Show sales, units and blended average net revenue per unit by category.
SELECT *
FROM workspace.dischem.vw_q3_category_growth
ORDER BY sales_difference DESC;

-- Q3: Identify stores with negative sales growth.
SELECT store_name, sales_2025, sales_2026, sales_difference, growth_percentage
FROM workspace.dischem.vw_q3_store_growth
WHERE sales_difference < 0
ORDER BY sales_difference;

-- Q4: Reconcile gold net sales to Marketing's monthly category summary.
SELECT
    SUM(gold_net_sales) AS gold_net_sales,
    SUM(marketing_sales) AS marketing_sales,
    SUM(difference) AS total_difference
FROM workspace.dischem.vw_q4_gold_vs_marketing;

-- Q5: Compare treatment and holdout results, including pre/post changes.
SELECT * FROM workspace.dischem.vw_q5_campaign_group_summary ORDER BY audience_group;
SELECT * FROM workspace.dischem.vw_q5_campaign_effect;
SELECT * FROM workspace.dischem.vw_q5_campaign_sample_size;

-- Q6: Review usage and R01 March category reconciliation.
SELECT report_id, report_name, views_90d, last_viewed
FROM workspace.dischem.vw_q6_legacy_report_usage
ORDER BY views_90d;

SELECT *
FROM workspace.dischem.vw_q6_r01_march_reconciliation
ORDER BY category;
