-- ============================================================
-- DataCo Supply Chain - Create Data Warehouse Tables
-- Database: DWBI_DW
--
-- Dimensions: DimDate, DimCustomer (SCD2), DimDepartment,
--             DimCategory, DimProduct
-- Fact:       FactSales
--
-- Hierarchy: DimProduct -> DimCategory -> DimDepartment
--
-- Drop order:  Fact -> DimProduct -> DimCategory -> DimDepartment
--              -> DimCustomer -> DimDate
-- Create order: DimDate -> DimCustomer -> DimDepartment
--               -> DimCategory -> DimProduct -> Fact
-- ============================================================

USE DWBI_DW;
GO

-- ============================================================
-- Drop tables (respect FK dependencies)
-- ============================================================
IF OBJECT_ID('dbo.FactSales', 'U')       IS NOT NULL DROP TABLE dbo.FactSales;
IF OBJECT_ID('dbo.DimProduct', 'U')      IS NOT NULL DROP TABLE dbo.DimProduct;
IF OBJECT_ID('dbo.DimCategory', 'U')     IS NOT NULL DROP TABLE dbo.DimCategory;
IF OBJECT_ID('dbo.DimDepartment', 'U')   IS NOT NULL DROP TABLE dbo.DimDepartment;
IF OBJECT_ID('dbo.DimCustomer', 'U')     IS NOT NULL DROP TABLE dbo.DimCustomer;
IF OBJECT_ID('dbo.DimDate', 'U')         IS NOT NULL DROP TABLE dbo.DimDate;
GO

-- ============================================================
-- 1. DimDate
-- ============================================================
CREATE TABLE dbo.DimDate (
    DateKey     INT            NOT NULL PRIMARY KEY,
    FullDate    DATETIME       NOT NULL,
    [Year]      INT            NOT NULL,
    [Quarter]   INT            NOT NULL,
    [Month]     INT            NOT NULL,
    MonthName   NVARCHAR(20)   NOT NULL,
    [Day]       INT            NOT NULL,
    [DayName]   NVARCHAR(20)   NOT NULL,
    [DayOfWeek] INT            NOT NULL,
    WeekOfYear  INT            NOT NULL,
    IsWeekend   BIT            NOT NULL,
    InsertDate  DATETIME       NULL DEFAULT GETDATE()
);
GO
PRINT 'DimDate created.';

-- ============================================================
-- 2. DimCustomer (SCD Type 2)
-- ============================================================
CREATE TABLE dbo.DimCustomer (
    CustomerSK          INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    AlternateCustomerID INT            NOT NULL,
    FirstName           NVARCHAR(100)  NULL,
    LastName            NVARCHAR(100)  NULL,
    Segment             NVARCHAR(50)   NULL,
    City                NVARCHAR(100)  NULL,
    [State]             NVARCHAR(100)  NULL,
    Country             NVARCHAR(100)  NULL,
    Street              NVARCHAR(200)  NULL,
    Zipcode             NVARCHAR(20)   NULL,
    StartDate           DATETIME       NOT NULL,
    EndDate             DATETIME       NULL,
    InsertDate          DATETIME       NULL DEFAULT GETDATE(),
    ModifiedDate        DATETIME       NULL DEFAULT GETDATE()
);
GO
PRINT 'DimCustomer created.';

-- ============================================================
-- 3. DimDepartment
-- ============================================================
CREATE TABLE dbo.DimDepartment (
    DepartmentSK          INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    AlternateDepartmentID INT            NOT NULL,
    DepartmentName        NVARCHAR(100)  NULL,
    InsertDate            DATETIME       NULL DEFAULT GETDATE(),
    ModifiedDate          DATETIME       NULL DEFAULT GETDATE()
);
GO
PRINT 'DimDepartment created.';

-- ============================================================
-- 4. DimCategory (FK -> DimDepartment)
-- ============================================================
CREATE TABLE dbo.DimCategory (
    CategorySK          INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    AlternateCategoryID INT            NULL,
    CategoryName        NVARCHAR(100)  NULL,
    DepartmentKey       INT            NULL,
    InsertDate          DATETIME       NULL DEFAULT GETDATE(),
    ModifiedDate        DATETIME       NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Category_Department FOREIGN KEY (DepartmentKey) REFERENCES dbo.DimDepartment(DepartmentSK)
);
GO
PRINT 'DimCategory created.';

-- ============================================================
-- 5. DimProduct (FK -> DimCategory)
-- ============================================================
CREATE TABLE dbo.DimProduct (
    ProductSK              INT            NOT NULL IDENTITY(1,1) PRIMARY KEY,
    AlternateProductCardID INT            NOT NULL,
    ProductName            NVARCHAR(200)  NULL,
    ProductPrice           DECIMAL(10,2)  NULL,
    ProductStatus          INT            NULL,
    ProductImage           NVARCHAR(500)  NULL,
    ProductDescription     NVARCHAR(MAX)  NULL,
    CategoryKey            INT            NOT NULL,
    InsertDate             DATETIME       NULL DEFAULT GETDATE(),
    ModifiedDate           DATETIME       NULL DEFAULT GETDATE(),

    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryKey) REFERENCES dbo.DimCategory(CategorySK)
);
GO
PRINT 'DimProduct created.';

-- ============================================================
-- 6. FactSales (FK -> DimDate x2, DimCustomer, DimProduct)
-- ============================================================
CREATE TABLE dbo.FactSales (
    OrderDateKey              INT            NOT NULL,
    ShipDateKey               INT            NULL,
    CustomerKey               INT            NOT NULL,
    ProductKey                INT            NOT NULL,
    OrderID                   INT            NOT NULL,
    OrderItemID               INT            NOT NULL,
    Quantity                  INT            NULL,
    Discount                  DECIMAL(10,2)  NULL,
    DiscountRate              DECIMAL(5,3)   NULL,
    ProfitRatio               DECIMAL(5,3)   NULL,
    Sales                     DECIMAL(12,2)  NULL,
    OrderItemTotal            DECIMAL(12,2)  NULL,
    BenefitPerOrder           DECIMAL(12,2)  NULL,
    SalesPerCustomer          DECIMAL(12,2)  NULL,
    OrderProfitPerOrder       DECIMAL(12,2)  NULL,
    ShippingMode              NVARCHAR(50)   NULL,
    DaysForShippingReal       INT            NULL,
    DaysForShipmentScheduled  INT            NULL,
    DeliveryStatus            NVARCHAR(50)   NULL,
    LateDeliveryRisk          INT            NULL,
    OrderStatus               NVARCHAR(50)   NULL,
    OrderCity                 NVARCHAR(100)  NULL,
    OrderState                NVARCHAR(100)  NULL,
    OrderCountry              NVARCHAR(100)  NULL,
    OrderRegion               NVARCHAR(100)  NULL,
    OrderZipcode              NVARCHAR(20)   NULL,
    Market                    NVARCHAR(50)   NULL,
    Latitude                  DECIMAL(12,8)  NULL,
    Longitude                 DECIMAL(12,8)  NULL,
    PaymentType               NVARCHAR(50)   NULL,
    accm_txn_create_time      DATETIME       NULL,
    accm_txn_complete_time    DATETIME       NULL,
    txn_process_time_hours    DECIMAL(10,2)  NULL,

    CONSTRAINT FK_Fact_OrderDate FOREIGN KEY (OrderDateKey) REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_Fact_ShipDate  FOREIGN KEY (ShipDateKey)  REFERENCES dbo.DimDate(DateKey),
    CONSTRAINT FK_Fact_Customer  FOREIGN KEY (CustomerKey)  REFERENCES dbo.DimCustomer(CustomerSK),
    CONSTRAINT FK_Fact_Product   FOREIGN KEY (ProductKey)   REFERENCES dbo.DimProduct(ProductSK)
);
GO
PRINT 'FactSales created.';

PRINT 'All Data Warehouse tables created successfully.';
GO
