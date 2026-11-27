 --------------------------------------------------------------------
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


 --------------------------------------------------------------------
-- vw_q5_campaign_group_summary
 --------------------------------------------------------------------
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


 --------------------------------------------------------------------
-- vw_q5_campaign_effect
 --------------------------------------------------------------------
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


 --------------------------------------------------------------------
-- vw_q5_campaign_sample_size
 --------------------------------------------------------------------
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