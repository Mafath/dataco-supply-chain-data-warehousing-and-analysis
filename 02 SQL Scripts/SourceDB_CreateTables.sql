-- ============================================================
-- DataCo Supply Chain - Create Normalized Source Tables
-- Database: DWBI_SourceDB
--
-- Creates 7 normalized tables from the existing
-- dbo.DataCoSupplyChainDataset table.
--
-- After running this, run SourceDB_PopulateTables.sql
-- ============================================================

USE DWBI_SourceDB;
GO

-- Drop tables in reverse dependency order (safe for re-runs)
IF OBJECT_ID('dbo.OrderItems', 'U')         IS NOT NULL DROP TABLE dbo.OrderItems;
IF OBJECT_ID('dbo.Orders', 'U')             IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.Products', 'U')           IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Categories', 'U')         IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID('dbo.Departments', 'U')        IS NOT NULL DROP TABLE dbo.Departments;
IF OBJECT_ID('dbo.CustomerAddresses', 'U')  IS NOT NULL DROP TABLE dbo.CustomerAddresses;
IF OBJECT_ID('dbo.Customers', 'U')          IS NOT NULL DROP TABLE dbo.Customers;
GO

CREATE TABLE dbo.Customers (
    CustomerID  INT            NOT NULL PRIMARY KEY,
    FirstName   NVARCHAR(100)  NULL,
    LastName    NVARCHAR(100)  NULL,
    Segment     NVARCHAR(50)   NULL
);
GO

CREATE TABLE dbo.CustomerAddresses (
    CustomerID  INT            NOT NULL,
    City        NVARCHAR(100)  NULL,
    State       NVARCHAR(100)  NULL,
    Country     NVARCHAR(100)  NULL,
    Street      NVARCHAR(200)  NULL,
    Zipcode     NVARCHAR(20)   NULL,
    CONSTRAINT FK_CustomerAddresses_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);
GO

CREATE TABLE dbo.Departments (
    DepartmentID   INT            NOT NULL PRIMARY KEY,
    DepartmentName NVARCHAR(100)  NULL
);
GO

CREATE TABLE dbo.Categories (
    CategoryID   INT            NOT NULL PRIMARY KEY,
    CategoryName NVARCHAR(100)  NULL,
    DepartmentID INT            NOT NULL,
    CONSTRAINT FK_Categories_Departments
        FOREIGN KEY (DepartmentID) REFERENCES dbo.Departments(DepartmentID)
);
GO

CREATE TABLE dbo.Products (
    ProductCardID      INT            NOT NULL PRIMARY KEY,
    ProductName        NVARCHAR(200)  NULL,
    ProductPrice       DECIMAL(10,2)  NULL,
    ProductStatus      INT            NULL,
    ProductImage       NVARCHAR(500)  NULL,
    ProductDescription NVARCHAR(MAX)  NULL,
    CategoryID         INT            NOT NULL,
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID)
);
GO

CREATE TABLE dbo.Orders (
    OrderID                  INT            NOT NULL PRIMARY KEY,
    OrderDate                DATETIME       NULL,
    ShippingDate             DATETIME       NULL,
    ShippingMode             NVARCHAR(50)   NULL,
    DaysForShippingReal      INT            NULL,
    DaysForShipmentScheduled INT            NULL,
    DeliveryStatus           NVARCHAR(50)   NULL,
    LateDeliveryRisk         INT            NULL,
    OrderStatus              NVARCHAR(50)   NULL,
    OrderCity                NVARCHAR(100)  NULL,
    OrderState               NVARCHAR(100)  NULL,
    OrderCountry             NVARCHAR(100)  NULL,
    OrderRegion              NVARCHAR(100)  NULL,
    OrderZipcode             NVARCHAR(20)   NULL,
    Market                   NVARCHAR(50)   NULL,
    Latitude                 DECIMAL(12,8)  NULL,
    Longitude                DECIMAL(12,8)  NULL,
    PaymentType              NVARCHAR(50)   NULL,
    CustomerID               INT            NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID)
);
GO

CREATE TABLE dbo.OrderItems (
    OrderItemID         INT            NOT NULL PRIMARY KEY,
    OrderID             INT            NOT NULL,
    ProductCardID       INT            NOT NULL,
    Quantity            INT            NULL,
    Discount            DECIMAL(10,2)  NULL,
    DiscountRate        DECIMAL(5,3)   NULL,
    ProfitRatio         DECIMAL(5,3)   NULL,
    Sales               DECIMAL(12,2)  NULL,
    OrderItemTotal      DECIMAL(12,2)  NULL,
    BenefitPerOrder     DECIMAL(12,2)  NULL,
    SalesPerCustomer    DECIMAL(12,2)  NULL,
    OrderProfitPerOrder DECIMAL(12,2)  NULL,
    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductCardID) REFERENCES dbo.Products(ProductCardID)
);
GO

PRINT 'All tables created successfully.';
GO
