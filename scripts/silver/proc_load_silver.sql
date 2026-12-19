/*
===============================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
===============================================================================
Script Purpose:
    This stored procedure performs the ETL (Extract, Transform, Load) process to
    populate the 'silver' schema tables from the 'bronze' schema.
    Actions Performed:
        - Truncates Silver tables.
        - Inserts transformed and cleansed data from Bronze into Silver tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC Silver.load_silver;
===============================================================================
*/
create or alter procedure silver.load_silver as 
begin
      DECLARE @start_time datetime,@endtime datetime,@BATCH_start_time datetime,@BATCH_end_time datetime
		  begin try
		   set @BATCH_start_time=GETDATE();
		 print'**************************************';
		 print' loading silver layer ';
		 print'**************************************';
	 
		 print'------------------------------';
		 print'loading CRM Tables';
		 print'------------------------------';
		 set @start_time=Getdate();
		 print'>> Trancating table:silver.crm_cust_info'
		truncate table silver.crm_cust_info;
		print'>> inserting data into table: silver.crm_cust_info'
        INSERT INTO silver.crm_cust_info(
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date
        ) 
        select
        cst_id,
        cst_key,
        Trim(Coalesce(cst_firstname,'N/A'))as cst_firstname,
        Trim(Coalesce(cst_lastname,'N/A'))as cst_lastname,
        case UPPER(TRIM(cst_marital_status))
             when 'S' THEN 'Single'
             when 'M' THEN 'Married'
             else 'N/A'
        END cst_marital_status,
        case UPPER(TRIM(cst_gndr))
             when 'F' THEN 'Female'
             when  'M' THEN 'Male'
             else 'N/A'
        END cst_gndr,
        cst_create_date
        from(
        select
        *,
        ROW_NUMBER()over (partition by cst_id order by cst_create_date) flag_last
        from bronze.crm_cust_info
        where cst_id is not null
        )t where flag_last =1;
         set @endtime=GETDATE();
	   print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	   	   print'______________________________';

         set @start_time=GETDATE();
		 print'>> trancating table:silver.crm_prd_info'
		truncate table silver.crm_prd_info;
		print'>> inserting data into table:silver.crm_prd_info'
        INSERT INTO silver.crm_prd_info(
        prd_id,       
        prd_key,           
        cat_id,               
        prd_nm ,              
        prd_cost,             
        prd_line ,          
        prd_start_dt,         
        prd_end_dt           
        )
        select
        prd_id,
        SUBSTRING(prd_key,7,len(prd_key))as prd_key,
        REPLACE(SUBSTRING(prd_key,1,5),'-','_')as cat_id,
        TRIM(prd_nm)as prd_nm,
        ISNULL(prd_cost,0)as prd_cost,
        case UPPER(TRIM(prd_line))
             when 'M' THEN 'Mountian'
             when 'R' THEN 'Road'
             when 'S' THEN 'Other Sales'
             when 'T' THEN 'Touring'
             else'N/A'
        END prd_line,
        CAST(prd_start_dt AS DATE)prd_start_dt  ,
         CAST(lead(prd_start_dt) OVER(PARTITION BY prd_key ORDER BY prd_start_dt)-1 AS DATE) prd_end_dt
        from bronze.crm_prd_info; 
        SET @endtime=GETDATE();
		  print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
		  print'______________________________';

         SET @start_time=GETDATE();
		 print'>> trancating table:silver.crm_sales_details'
		truncate table silver.crm_sales_details;
		print'>> inserting data into table:silver.crm_sales_details'
        INSERT INTO silver.crm_sales_details(
                sls_ord_num,       
                sls_prd_key,     
                sls_cust_id,       
                sls_order_dt,    
                sls_ship_dt,     
                sls_due_dt,      
                sls_sales,      
                sls_quantity,       
                sls_price 
            )
            select
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
         CASE WHEN sls_order_dt = 0 or LEN(sls_order_dt)!=8
                 THEN NULL 
                 else CAST(CAST(sls_order_dt as varchar)as Date)
            END sls_order_dt,
      CASE WHEN sls_ship_dt = 0 or LEN(sls_ship_dt )!=8
                 THEN NULL 
                 else CAST(CAST(sls_ship_dt  as varchar)as Date)
            END sls_ship_dt,
            CASE WHEN sls_due_dt = 0 or LEN(sls_due_dt )!=8
                  THEN NULL 
                  else CAST(CAST(sls_due_dt  as varchar)as Date)
            end sls_due_dt,
            CASE WHEN  sls_sales <=0 or sls_sales is null or sls_sales!= sls_quantity*ABS(sls_price)
                 THEN sls_quantity *ABS(sls_price)
                 else sls_sales
            END sls_sales,
            sls_quantity,
            CASE WHEN sls_price is null or sls_price=0
                 THEN sls_sales/NULLIF (sls_quantity,0)
                 else sls_price
            END sls_price 
            from bronze.crm_sales_details;
            SET @endtime=GETDATE();
	  print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	  PRINT'____________________________________'

		 print'------------------------------';
		 print'loading ERP Tables';
		 print'------------------------------';

        SET @start_time=GETDATE();
		 print'>> Trancating table:silver.erp_CUST_AZ12'
		truncate table silver.erp_CUST_AZ12;
		print'>> inserting data into table:silver.erp_CUST_AZ12'
        INSERT INTO silver.erp_CUST_AZ12 (
	    CID ,      
	    BDATE,              
	    GEN
     )
    select
    CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID,4,LEN(CID))
         ELSE CID
    END CID,
     CASE WHEN BDATE>GETDATE() THEN NULL
          ELSE BDATE
     END BDATE,
     CASE WHEN UPPER(TRIM(GEN)) in ('F','Female') THEN 'Female'
          WHEN  UPPER(TRIM(GEN)) in ('M','Male') THEN 'Male'
          ELSE 'N/A'
     END GEN
    from bronze.erp_CUST_AZ12;
    SET @endtime=GETDATE();
	print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	Print'----------------------------------------';

        set @start_time=GETDATE();
		print'>> trancating table:silver.erp_LOC_A101'
		truncate table silver.erp_LOC_A101;
		print'>> inserting data into table: silver.erp_LOC_A101'
        INSERT INTO silver.erp_LOC_A101(
          CID,
          CNTRY
        )
        SELECT
        REPLACE(CID,'-','')AS CID,
        CASE
            WHEN TRIM(cntry) = 'DE' THEN 'Germany'
            WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
            WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
            ELSE TRIM(cntry)
        END cntry
        FROM bronze.erp_LOC_A101;
         set @endtime=GETDATE();
	print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	print'-------------------------------------';

        Set @start_time=GETDATE();
		print'>> trancating table:silver.erp_PX_CAT_G1V2'
		truncate table silver.erp_PX_CAT_G1V2;
		print'>> inserting data into table:silver.erp_PX_CAT_G1V2'
        INSERT INTO silver.erp_PX_CAT_G1V2(
	    ID ,
	    CAT,
	    SUBCAT,
	    MAINTENANCE
    )
    select 
    ID ,
    CAT,
    SUBCAT,
    MAINTENANCE
    from bronze.erp_PX_CAT_G1V2;
    SET @endtime =GETDATE();
	   print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	   print'----------------------------------';
     print'*************************';
	   SET @BATCH_end_time=GETDATE();
   print'**loading Duration silver layer : '+ cast(datediff(second,@BATCH_start_time,@BATCH_end_time) as nvarchar) + 'seconds';
   print'**************************';
	end TRY 
begin catch
	print'**************************************'
	print'ERROR OCCURED LOADING silver LAYER'
	PRINT'ERROR Message'+ ERROR_MESSAGE();
	print'ERROR Message' + CAST(ERROR_NUMBER() AS NVARCHAR);
	print'ERROR Message' + CAST(ERROR_STATE() AS NVARCHAR);
	print'**************************************'
   end catch
 end
