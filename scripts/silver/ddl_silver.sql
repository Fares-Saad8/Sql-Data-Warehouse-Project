/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables
    if they already exist.
      Run this script to re-define the DDL structure of 'silver' Tables
===============================================================================
*/
if object_id ('silver.crm_cust_info','u') is not null
drop table silver.crm_cust_info
create table silver.crm_cust_info(
cst_id             int,
cst_key            nvarchar(50),
cst_firstname      nvarchar(50),
cst_lastname       nvarchar(50),
cst_marital_status nvarchar(50),
cst_gndr           nvarchar(50),
cst_create_date    date,
dwh_create_date    datetime default Getdate()
);
IF OBJECT_ID ('silver.crm_prd_info','U') IS NOT NULL
DROP TABLE silver.crm_prd_info;
create table silver.crm_prd_info(
	prd_id               int,
	prd_key              nvarchar(50),
	cat_id               nvarchar(50),
	prd_nm               nvarchar(50),
	prd_cost             int,
	prd_line             nvarchar(50),
	prd_start_dt         date,
	prd_end_dt           date,
	dwh_create_date      Datetime default Getdate()
	);
IF OBJECT_ID ('silver.crm_sales_details','U') IS NOT NULL
DROP TABLE silver.crm_sales_details;
create table silver.crm_sales_details(
sls_ord_num        nvarchar(50),
sls_prd_key        nvarchar(50),
sls_cust_id        int,
sls_order_dt       DATE,
sls_ship_dt        DATE,
sls_due_dt         DATE,
sls_sales          int,
sls_quantity       int,
sls_price          int,
dwh_create_date    Datetime default Getdate()
);
IF OBJECT_ID ('silver.erp_CUST_AZ12','U') IS NOT NULL
DROP TABLE silver.erp_CUST_AZ12;
create table silver.erp_CUST_AZ12 (
	CID                NVARCHAR(50),
	BDATE              DATE,
	GEN                NVARCHAR(50),
	dwh_create_date    datetime default Getdate()
);
IF OBJECT_ID ('silver.erp_LOC_A101','U') IS NOT NULL
DROP TABLE silver.erp_LOC_A101;
CREATE table silver.erp_LOC_A101(
	CID                NVARCHAR(50),
	CNTRY              NVARCHAR(50),
	dwh_create_date    datetime default Getdate()
);
IF OBJECT_ID ('silver.erp_PX_CAT_G1V2','U') IS NOT NULL
DROP TABLE silver.erp_PX_CAT_G1V2;
CREATE TABLE silver.erp_PX_CAT_G1V2(
	ID                 NVARCHAR(50),
	CAT                NVARCHAR(50),
	SUBCAT             NVARCHAR(50),
	MAINTENANCE        NVARCHAR(50),
	dwh_create_date    Datetime default Getdate()
);
