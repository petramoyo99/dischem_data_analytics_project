-- Dis-Chem Data Analyst Practice Project
-- Databricks SQL version generated from the 27 view definitions exported
-- from workspace.dischem on 20 November 2026.
-- Run after the ten base tables have been created and loaded.
-- This file recreates the source views first, then the analytical views.



--creating my views first before doing anything 
-- i first created 10 views which follows


 --------------------------------------------------------------------
-- vw_dim_customer
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_customer AS
SELECT *
FROM workspace.dischem.dim_customer;


 --------------------------------------------------------------------
-- vw_dim_date
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_date AS
SELECT *
FROM workspace.dischem.dim_date;


 --------------------------------------------------------------------
-- vw_dim_product
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_product AS
SELECT *
FROM workspace.dischem.dim_product;


 --------------------------------------------------------------------
-- vw_dim_store
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_dim_store AS
SELECT *
FROM workspace.dischem.dim_store;


 --------------------------------------------------------------------
-- vw_fact_campaign_audience
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_fact_campaign_audience AS
SELECT *
FROM workspace.dischem.fact_campaign_audience;


 --------------------------------------------------------------------
-- vw_fact_sales_line
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_fact_sales_line AS
SELECT *
FROM workspace.dischem.fact_sales_line;


 --------------------------------------------------------------------
-- vw_legacy_report_figures
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_legacy_report_figures AS
SELECT *
FROM workspace.dischem.legacy_report_figures;


--------------------------------------------------------------------
-- vw_legacy_reports
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_legacy_reports AS
SELECT *
FROM workspace.dischem.legacy_reports;


 --------------------------------------------------------------------
-- vw_mkt_category_month
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_mkt_category_month AS
SELECT *
FROM workspace.dischem.mkt_category_month;


 --------------------------------------------------------------------
-- vw_product_cost_greg
 --------------------------------------------------------------------
CREATE OR REPLACE VIEW workspace.dischem.vw_product_cost_greg AS
SELECT *
FROM workspace.dischem.product_cost_greg;


