/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse.
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/
-- ***************************************************************
-- Create Dimension: gold.dim_customers
-- ***************************************************************
IF OBJECT_ID ('gold.dim_customers','U') IS NOT NULL
DROP view gold.dim_customers;
GO
create view gold.dim_customers as
select 
    ROW_NUMBER() over (order by ci.cst_id) as customer_key,
    ci.cst_id             as customer_id,
    ci.cst_key            as customer_number,
    ci.cst_firstname      as first_name,
    ci.cst_lastname       as last_name,
    ci.cst_marital_status as marital_status,
    la.CNTRY              as country,
CASE WHEN ci.cst_gndr != 'N/A' THEN ci.cst_gndr
     else COALESCE(ca.GEN,'N/A') 
END gender,
     ca.BDATE              as birthdate,
     ci.cst_create_date    as create_date
from silver.crm_cust_info ci
left join silver.erp_CUST_AZ12 ca
on ci.cst_key = ca.CID
left join silver.erp_LOC_A101 la
on ci.cst_key = la.CID

--""""""""""""""""""""""""""""""""""""""""""""""""""""""""
-- Create Dimension: gold.dim_products
--""""""""""""""""""""""""""""""""""""""""""""""""""""""""
IF OBJECT_ID('gold.dim_products','U') IS NOT NULL
DROP view gold.dim_products;
GO
create view gold.dim_products as
select
ROW_NUMBER() over (order by pi.prd_start_dt,pi.prd_key) product_key,
	pi.prd_id    as product_id,
	pi.prd_key   as product_number,
	pi.prd_nm    as product_name,
	pi.cat_id    as category_id,
	pc.CAT       as category,
	pc.SUBCAT    as subcategory,
    pc.MAINTENANCE,
	pi.prd_cost     as cost,
	pi.prd_line     as product_line,
	pi.prd_start_dt as Start_date
from silver.crm_prd_info pi
left join silver.erp_PX_CAT_G1V2 pc
on pi.cat_id = pc.ID
where pi.prd_end_dt is null

--::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
---- Create Fact Table: gold.fact_sales
--::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::::
If OBJECT_ID('gold.fact_sales','U') IS NOT NULL
DROP view gold.fact_sales;
GO
create view gold.fact_sales as
select
sd.sls_ord_num   as order_number,
pr.product_key,
cu.customer_key,
sd.sls_order_dt  as order_date,
sd.sls_ship_dt   as shipping_date,
sd.sls_due_dt    as due_date,
sd.sls_sales     as sales_amount,
sd.sls_quantity  as quanity,
sd.sls_price     as price 
from silver.crm_sales_details sd
left join Gold.dim_products pr 
ON sd.sls_prd_key = pr.product_number
left join Gold.dim_customers cu
ON sd.sls_cust_id = cu.customer_id
