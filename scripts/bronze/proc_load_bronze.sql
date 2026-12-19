/*
===============================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files.
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from csv Files to bronze tables.

Parameters:
    None.
      This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;

Note:
    The BULK INSERT paths point to 'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm'.
    Change them to the folder where you saved the datasets.
===============================================================================
*/
create or alter procedure bronze.load_bronze as 
begin
      DECLARE @start_time datetime,@endtime datetime,@BATCH_start_time datetime,@BATCH_end_time datetime
		  begin try
		   set @BATCH_start_time=GETDATE();
		 print'**************************************';
		 print' loding Bronze layer ';
		 print'**************************************';
	 
		 print'------------------------------';
		 print'loading CRM Tables';
		 print'------------------------------';
--TABLE bronze.crm_cust_info
		 set @start_time=Getdate();
		 print'>> trancating table:bronze.crm_cust_info'
		truncate table bronze.crm_cust_info;
		print'>> inserting data into table: bronze.crm_cust_info'
		Bulk Insert bronze.crm_cust_info
		from 'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		with(
		firstrow =2,
		fieldterminator=',',
		tablock
	); set @endtime=GETDATE();
	   print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	   	   print'______________________________';


--TABLE bronze.crm_prd_info
        set @start_time=GETDATE();
		 print'>> trancating table:bronze.crm_prd_info'
		truncate table bronze.crm_prd_info;
		print'>> inserting data into table:bronze.crm_prd_info'
		Bulk insert bronze.crm_prd_info 
		from 'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		with(
		firstrow= 2,
		fieldterminator=',',
		tablock
	); 
	SET @endtime=GETDATE();
		  print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
		  print'______________________________';
--TABLE bronze.crm_sales_details
         SET @start_time=GETDATE();
		 print'>> trancating table:bronze.crm_sales_details'
		truncate table bronze.crm_sales_details;
		print'>> inserting data into table:bronze.crm_sales_details'
		Bulk insert bronze.crm_sales_details
		from 'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		with(
		firstrow= 2,
		fieldterminator=',',
		tablock
	); SET @endtime=GETDATE();
	  print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	  PRINT'____________________________________'

		 print'------------------------------';
		 print'loading ERP Tables';
		 print'------------------------------';
--TABLE bronze.erp_CUST_AZ12
          SET @start_time=GETDATE();
		 print'>> trancating table:bronze.erp_CUST_AZ12'
		truncate table bronze.erp_CUST_AZ12;
		print'>> inserting data into table:bronze.erp_CUST_AZ12'
		bulk insert bronze.erp_CUST_AZ12
		from 'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		with(
		firstrow= 2,
		fieldterminator=',',
		tablock
	); SET @endtime=GETDATE();
	print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	Print'----------------------------------------';
-- TABLE bronze.erp_LOC_A101 
	    set @start_time=GETDATE();
		print'>> trancating table:bronze.erp_LOC_A101'
		truncate table bronze.erp_LOC_A101;
		print'>> inserting data into table: bronze.erp_LOC_A101'
		bulk insert bronze.erp_LOC_A101
		from'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		with(
		firstrow=2,
		fieldterminator =',',
		tablock
	); set @endtime=GETDATE();
	print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	print'-------------------------------------';
--TABLE bronze.erp_PX_CAT_G1V2
        Set @start_time=GETDATE();
		print'>> trancating table:bronze.erp_PX_CAT_G1V2'
		truncate table bronze.erp_PX_CAT_G1V2;
		print'>> inserting data into table:bronze.erp_PX_CAT_G1V2'
		bulk insert bronze.erp_PX_CAT_G1V2
		from'E:\Data warehousing\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		with(
		firstrow=2,
		fieldterminator =',',
		tablock
	); SET @endtime =GETDATE();
	   print'**loading Duration: '+ cast(datediff(second,@start_time,@endtime) as nvarchar) + 'seconds';
	   print'----------------------------------';
     print'*************************';
	   SET @BATCH_end_time=GETDATE();
   print'**loading Duration Bronze layer : '+ cast(datediff(second,@BATCH_start_time,@BATCH_end_time) as nvarchar) + 'seconds';
   print'**************************';
	end TRY 
begin catch
	print'**************************************'
	print'ERROR OCCURED LOADING BRONZE LAYER'
	PRINT'ERROR Message'+ ERROR_MESSAGE();
	print'ERROR Message' + CAST(ERROR_NUMBER() AS NVARCHAR);
	print'ERROR Message' + CAST(ERROR_STATE() AS NVARCHAR);
	print'**************************************'
   end catch
 end
 
