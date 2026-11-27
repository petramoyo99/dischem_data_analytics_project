-- Dis-Chem Data Analyst Practice Project

--Project status and environment

This document records the analysis completed as a learning/practice exercise in Databricks SQL. The source CSV files were loaded into `workspace.dischem`, and the analysis was organised into reusable SQL views.

The project contains 10 source tables and 27 views: 10 source views and 17 analytical views. The fact sales table contains 315,182 sales-line records, matching the row count specified in the assessment brief.

Important: The assessment brief specifies DuckDB 1.1+ as its execution environment and asks for SQL that also runs on Databricks SQL. This project was practised in Databricks as agreed for learning. The attached `views.sql` is therefore the Databricks version of the definitions retrieved from the workspace. It has not yet been independently executed in DuckDB. A formal DuckDB run would require adapting and testing any dialect-specific syntax and confirming the load process.

 Run instructions

1. Upload/load the ten source CSV files into the `workspace.dischem` schema.
2. Confirm the base tables exist: `dim_customer`, `dim_date`, `dim_product`, `dim_store`, `fact_campaign_audience`, `fact_sales_line`, `legacy_report_figures`, `legacy_reports`, `mkt_category_month`, and `product_cost_greg`.
3. Open `views.sql` in a Databricks SQL notebook or SQL editor.
4. Run the file from top to bottom. Source views are created before analytical views that depend on them.
5. Check the results by querying the relevant `vw_q...` views.

The source views select from the already-loaded tables. They do not load the CSV files themselves.

 Business question 1  Net sales by category and fiscal period

Net sales were calculated from sales-line `net_amount`, grouped by product category and the fiscal year/period fields in `dim_date`.

- FY2026 contains 12 fiscal periods, with total net sales of R141,892,832.34
- FY2027 has five periods available, totallingR57,770,458.57. Period 5 is partial, covering only 22 June to 1 July 2026.
- A like-for-like comparison of periods 1–4 gives FY2026 net sales of R45,205,757.61 and FY2027 net sales ofR53,597,984.60.
- This is an increase of R8,392,226.99, or approximately 18.56%.

All six categories grew in the matching P01–P04 comparison:

| Category | FY2026 P01–P04 | FY2027 P01–P04 | Growth |
|---|---:|---:|---:|
| Beauty | R11,792,626.28 | R15,518,351.34 | 31.59% |
| Wellness food | R1,417,385.47 | R1,804,483.65 | 27.31% |
| Baby | R6,480,212.62 | R8,195,348.22 | 26.47% |
| Pharmacy OTC | R4,464,974.94 | R5,196,894.78 | 16.39% |
| Dispensary | R11,934,222.98 | R13,096,705.37 | 9.74% |
| Front shop | R9,116,135.32 | R9,786,201.24 | 7.35% |

Finding:Beauty had the largest rand increase and the highest percentage growth among these categories. FY2027 P05 should not be compared as if it were a complete period.

 Business question 2 — Member count and average annual spend

The customer dimension contains historical tier versions, not one row per person. Therefore, unique members are counted using `COUNT(DISTINCT customer_key)`. The current tier row is identified by `is_current_tier = true`.

- Customer dimension records: 8,474.
- Unique members: 6,240.
- Current tier records: 6,240.
- Members with FY2026 purchases: 6,237.
- FY2026 member net sales: R133,830,992.21.
- Average FY2026 spend per purchasing member: R21,457.59.
- Average including all 6,240 registered members, including zero spend: R21,447.27.
- Three registered members had no FY2026 purchases.

Current membership tier distribution:

| Tier | Members | Share |
|---|---:|---:|
| Blue | 3,040 | 48.72% |
| Silver | 2,018 | 32.34% |
| Gold | 921 | 14.76% |
| Platinum | 261 | 4.18% |

The tier spend analysis attributes each sale to the tier version active on the transaction date. The average spend per purchasing member was approximately R86,816.78 for Platinum, R38,203.29 for Gold, R15,382.29 for Silver and R6,770.73 for Blue.

Caution: A member can appear in more than one tier during a year. The tier purchasing-member counts are therefore not mutually exclusive. Higher spend among higher tiers does not prove that tier status causes higher spend; tier assignment is itself based on prior spending.

 Business question 3 — Sources of net sales growth over 18 months

The analysis covers January 2025 to June 2026. July 2026 is excluded because only one day was available.

For a like-for-like six-month comparison (January–June):

- Net sales increased from R68,822,078.98 in 2025 to R78,640,798.21 in 2026: +R9,818,719.23 (+14.27%)
- Units increased from 124,720 to 133,960: +7.41%.
- Average net revenue per unit increased from approximately R551.81 to R587.05: +6.39%

Category findings:

- Beauty contributed the largest rand increase: R4,601,291.40 (+25.52%).
- Wellness food had the highest percentage sales growth: 26.73%, from a smaller base.
- Baby increased by 20.09%.
- Pharmacy OTC increased by 11.13%.
- Dispensary increased by8.08%; its units grew while average net revenue per unit declined slightly.
- Front shop had the lowest growth at 3.30%.

Store findings:

- Western Park 026 (S026) had the largest rand increase: R1,743,032.83 (+30.58%).
- Western Park 017 (S017) increased by R1,087,144.10 (+19.98%).
- Gauteng Crossing 009 (S009) increased by R765,178.84 (+37.97%).
- KwaZulu-Natal Plaza 032 (S032) was the only store in the comparison with a decline:R72,026.32 (-4.64%). Both its units and average net revenue per unit declined.

Interpretation limit: Average net revenue per unit is a blended measure, not a pure selling-price measure. It can change because of product mix, discounts, dispensing fees and other effects. The available cost table is incomplete and cannot support a reliable full-period margin or profit analysis. Its 621 records cover 575 distinct products, with dates mainly from November 2025 to June 2026.

 Business question 4 — Category performance and Marketing reconciliation

The Marketing monthly summary contains 108 rows: six categories for each month from January 2025 to June 2026. Its total across the 18 months is R201,775,346.52.

The gold-layer calculation uses transaction-level `net_amount`. Gold net sales are higher than Marketing's figure in every one of the 108 category-month comparisons.

Examples of monthly total differences:

- January 2025: gold R11,661,172.20; Marketing R11,016,888.52; difference R644,283.68.
- April 2026: gold R14,810,060.58; Marketing R12,688,716.40; difference R2,121,344.1.
- June 2026: gold R12,404,814.25; Marketing R7,813,037.07; difference R4,591,777.18.

For June 2026, the category differences were:

| Category | Gold net sales | Marketing sales | Difference |
|---|---:|---:|---:|
| Beauty | R3,572,679.19 | R2,242,593.84 | R1,330,085.35 |
| Dispensary | R3,230,721.83 | R2,098,491.75 | R1,132,230.08 |
| Front shop | R2,182,225.65 | R1,347,290.03 | R834,935.62 |
| Baby | R1,835,996.00 | R1,132,650.44 | R703,345.56 |
| Pharmacy OTC | R1,156,808.65 | R725,113.06 | R431,695.59 |
| Wellness food | R426,382.93 | R266,897.95 | R159,484.98 |

The gold sales data covers all 30 calendar days in June 2026. The six Marketing category values add to the Marketing monthly total. The available information does **not** reveal the underlying Market Extra query, filters or transaction-level source, so it does not explain why Marketing is lower. Returns or discounts should not be blamed without supporting evidence.

Recommendation: Use gold-layer `net_amount` as the primary net-sales measure for this analysis. The formula `gross_amount - discount_amount + dispensing_fee` reconciled across all 315,182 sales lines. Confidence is high in the internal arithmetic and traceability of this gold calculation, but the reconciliation with Marketing remains unresolved. The data does not establish which categories are most profitable because the cost data is incomplete.

Follow-up required: Ask Marketing for the Market Extra metric definition and source query; Data Engineering for the extraction/transformation logic; and Finance for the approved reporting definition.

 Business question 5 — March 2026 Wellness Club activation

The campaign audience contains 2,422 treatment members and 1,054 holdout members. The comparison uses a 12-week post-campaign period from 2 March to 24 May 2026 and includes members with zero spend.

| Group | Members | Average pre-campaign spend | Average post-campaign spend |
|---|---:|---:|---:|
| Treatment | 2,422 | R8,010.13 | R9,961.80 |
| Holdout | 1,054 | R8,138.39 | R8,396.68 |

Treatment members spent 18.64% more on average than holdout members in the post period. This is not the same as 180% more: 180% more would mean 2.8 times the holdout spend. The available results therefore do not support Marketing's 180% claim.

A difference-in-differences calculation gives:

- Treatment average spend change:R1,951.67.
- Holdout average spend change:R258.29.
- Difference-in-differences estimate: R1,693.38 per treated member

This is an encouraging association, but random assignment has not been verified. The calculation alone does not establish a causal campaign effect. The data also does not provide campaign costs or profit margin, so it cannot establish campaign profitability.

For a future test designed to detect a 5% uplift, the approximate normal-theory calculation gives 8,921 members per group (17,842 total), using a two-sided 5% significance level, 80% power, equal-sized groups and the observed spend variability. This is a planning estimate; spend is variable and potentially skewed, so the design should be validated with the campaign analytics/statistics team.

Recommendation: Do not scale the campaign on the basis of the 180% claim. Run a properly randomized, adequately powered holdout test and evaluate incremental margin as well as sales.

 Business question 6 — Legacy reports and R01 reconciliation

Three reports to review first for retirement or replacement:

1. R03 — Loyalty Member Count: its definition counts customer records, not distinct people. The dimension has 8,474 tier-version records but 6,240 unique members. Replace the measure with a distinct member count.
2. R09 — Baby Range Performance:it had zero views in the last 90 days and was last viewed on 11 February 2026. Confirm with the Baby team that it is no longer needed before retiring it.
3. R10 — Front Shop Promo Tracker:** it had four views in the last 90 days. It may overlap with R05, but R10 is front-shop-specific while R05 covers all categories. Confirm the business requirement and any unique users before retirement.

R07 is also a candidate to archive because it is a once-off report for a historical campaign. R01 should not be retired simply because its definition needs investigation: it had 412 views in the last 90 days.

 R01 — March 2026

R01 is defined as sales value by calendar month before discounts, with returns included. Therefore, the appropriate gold-layer comparison is gross sales, not net sales.

- R01 reported total: *R14,182,547.49
- Gold-layer gross sales: R13,661,486.57.
- Difference: R521,060.92.

Category differences (R01 minus gold gross):

| Category | R01 | Gold gross | Difference |
|---|---:|---:|---:|
| Baby | R2,249,005.00 | R2,164,962.82 | R84,042.18 |
| Beauty | R4,602,737.88 | R4,442,731.72 | R160,006.16 |
| Dispensary | R2,646,973.04 | R2,555,514.62 | R91,458.42 |
| Front shop | R2,777,620.33 | R2,651,368.57 | R126,251.76 |
| Pharmacy OTC | R1,413,663.25 | R1,369,994.57 | R43,668.68 |
| Wellness food | R492,547.99 | R476,914.27 | R15,633.72 |

The gold calculation separately records discounts and dispensing fees, and its net sales formula reconciles. Since R01 says it reports pre-discount till value, discounts do not explain the difference between R01 and gold gross. The available files do not include the SAP BW source query or transaction-level extract, so the exact cause of the R521,060.92 difference cannot be identified. The next step is to obtain the SAP BW query, filters, date logic and source extract from the report owner and reconcile them to the gold sales lines.

Other definition issues to certify include R08, which is described as a copy of the BW category report but uses net sales after discounts, and R12, whose tier averages should be checked to ensure historical tier versions are attributed correctly.

 Assumptions, definitions and data-quality notes

-Net sales: `gross_amount - discount_amount + dispensing_fee`; validated against all 315,182 fact rows.
- Sales units: `SUM(quantity)`. Negative quantities are retained because they represent negative sales/returns or reversals in the supplied data; excluding them would change net sales.
- Walk-in sales a null `customer_key` is treated as an unlinked/walk-in transaction and excluded from member spend calculations.
- Unique members: `COUNT(DISTINCT customer_key)`, not the number of customer dimension rows.
- Tier attribution:** use the tier record whose validity dates contain the transaction date.
- Average annual member spend: report the denominator explicitly. The purchasing-member average is R21,457.59; the registered-member average including zero spend is R21,447.27.
- *Period comparison: compare equivalent fiscal periods for Q1 and equivalent calendar months for Q3. Do not treat FY2027 P05 as a complete period.
- **Price/volume interpretation: average net revenue per unit is only a blended proxy and is not a pure price index.
- Marketing reconciliation: the supplied Marketing summary does not include enough lineage to explain its differences from gold.
- Cost/profit: the cost table is incomplete; category sales are not the same as category profit.
- Campaign evaluation: the treatment/holdout assignment mechanism is not documented in the supplied tables; causal claims require verified randomization.
- R01 reconciliation:compare its pre-discount definition to gold gross sales. Exact source-level explanation requires the SAP BW query and extract.

 Recurring metrics to certify

| Metric | Definition to certify |
|---|---|
| Net sales | Sum of `net_amount`; confirm gross less discounts plus dispensing fees |
| Gross sales | Sum of `gross_amount`, before discounts |
| Discounts | Sum of `discount_amount`; clarify sign convention and funder |
| Dispensing fees | Sum of `dispensing_fee`; report separately where useful |
| Units | Sum of `quantity`, retaining negative quantities unless an approved metric says otherwise |
| Unique members | Distinct `customer_key`, with a clear active/current-member rule |
| Average member spend | Net spend divided by a stated member denominator and period |
| Sales per unit | Net sales divided by units; label as blended average net revenue per unit |
| Campaign uplift | Defined pre/post windows, zero-spend handling, verified treatment assignment and holdout method |

 Recommendations

1. Certify one trusted sales definition.Use the validated gold-layer net-sales calculation as the starting point, document its grain and formula, and reconcile Market Extra and R01 before replacing business reports.
2. Improve campaign measurement Verify randomized assignment, use a sufficiently large holdout, and evaluate incremental profit/margin rather than relying only on average revenue.
3. Rationalise legacy reporting carefully. Replace R03's record count with a distinct-member measure; confirm R09 and R10 with their owners before retiring them; archive one-off R07 if no longer required; investigate R01 rather than retiring a heavily used report.

Dashboard and screen recording

A 10-question Metabase dashboard has been created and organised as a practice deliverable. The dashboard is stored in the local Metabase instance connected to Databricks; it is not embedded in this SQL file. Dashboard screenshots should be added under `05_Dashboard/Dashboard_Screenshots/`.

Three-minute screen recording [Add the shareable recording link here after recording and checking its access permissions.]

The recording should show the dashboard, explain the key sales and customer findings, and include one small live interaction or filter change. Do not include database passwords, personal access tokens, or other credentials in the recording or repository.

 Project status and limitations

The SQL views, six-question analysis and Metabase dashboard are prepared in Databricks. The SQL file in this repository is the Databricks SQL version exported from the workspace. It has not been independently executed in DuckDB; do not describe it as DuckDB-validated until it has been tested there. The three-minute recording link and supporting screenshots should be added before final submission.
