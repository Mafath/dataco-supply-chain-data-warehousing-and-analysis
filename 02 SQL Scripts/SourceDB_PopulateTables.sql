-- ============================================================
-- DataCo Supply Chain - Populate Normalized Tables
-- Database: DWBI_SourceDB
--
-- Source: dbo.DataCoSupplyChainDataset (already loaded)
-- Run this AFTER SourceDB_CreateTables.sql
-- Inserts are done in FK-safe order (parents before children).
-- ============================================================

USE DWBI_SourceDB;
GO

-- ============================================================
-- 1. Departments (no FK)
-- ============================================================
INSERT INTO dbo.Departments (DepartmentID, DepartmentName)
SELECT DISTINCT Department_Id, Department_Name
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'Departments populated.';

-- ============================================================
-- 2. Categories (FK -> Departments)
-- ============================================================
INSERT INTO dbo.Categories (CategoryID, CategoryName, DepartmentID)
SELECT DISTINCT Category_Id, Category_Name, Department_Id
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'Categories populated.';

-- ============================================================
-- 3. Customers (no FK)
-- ============================================================
INSERT INTO dbo.Customers (CustomerID, FirstName, LastName, Segment)
SELECT DISTINCT
    Customer_Id, Customer_Fname, Customer_Lname, Customer_Segment
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'Customers populated.';

-- ============================================================
-- 3b. CustomerAddresses (FK -> Customers)
-- ============================================================
INSERT INTO dbo.CustomerAddresses (CustomerID, City, State, Country, Street, Zipcode)
SELECT DISTINCT
    Customer_Id, Customer_City, Customer_State, Customer_Country,
    Customer_Street, Customer_Zipcode
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'CustomerAddresses populated.';

-- ============================================================
-- 4. Products (FK -> Categories)
-- ============================================================
INSERT INTO dbo.Products (ProductCardID, ProductName, ProductPrice,
                          ProductStatus, ProductImage, ProductDescription, CategoryID)
SELECT DISTINCT
    Product_Card_Id, Product_Name, Product_Price,
    Product_Status, Product_Image, Product_Description,
    Category_Id
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'Products populated.';

-- ============================================================
-- 5. Orders (FK -> Customers)
--    ROW_NUMBER picks one row per OrderID since an order can
--    appear on multiple rows (one per order item)
-- ============================================================
INSERT INTO dbo.Orders (
    OrderID, OrderDate, ShippingDate, ShippingMode,
    DaysForShippingReal, DaysForShipmentScheduled, DeliveryStatus,
    LateDeliveryRisk, OrderStatus, OrderCity, OrderState,
    OrderCountry, OrderRegion, OrderZipcode, Market,
    Latitude, Longitude, PaymentType, CustomerID
)
SELECT
    Order_Id,
    TRY_CONVERT(DATETIME, order_date_DateOrders, 101),
    TRY_CONVERT(DATETIME, shipping_date_DateOrders, 101),
    Shipping_Mode,
    Days_for_shipping_real,
    Days_for_shipment_scheduled,
    Delivery_Status,
    Late_delivery_risk,
    Order_Status,
    Order_City,
    Order_State,
    Order_Country,
    Order_Region,
    NULLIF(Order_Zipcode, ''),
    Market,
    Latitude,
    Longitude,
    [Type],
    Customer_Id
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY Order_Id ORDER BY Order_Item_Id) AS rn
    FROM dbo.DataCoSupplyChainDataset
) sub
WHERE rn = 1;
GO
PRINT 'Orders populated.';

-- ============================================================
-- 6. OrderItems (FK -> Orders, FK -> Products)
-- ============================================================
INSERT INTO dbo.OrderItems (
    OrderItemID, OrderID, ProductCardID, Quantity,Discount, 
    DiscountRate, ProfitRatio, Sales, OrderItemTotal,
    BenefitPerOrder, SalesPerCustomer, OrderProfitPerOrder
)
SELECT
    Order_Item_Id, Order_Id, Product_Card_Id,
    Order_Item_Quantity,Order_Item_Discount, 
    Order_Item_Discount_Rate,
    Order_Item_Profit_Ratio, Sales, Order_Item_Total,
    Benefit_per_order, Sales_per_customer, Order_Profit_Per_Order
FROM dbo.DataCoSupplyChainDataset;
GO
PRINT 'OrderItems populated.';

-- ============================================================
-- 7. Verify row counts
-- ============================================================
SELECT 'Departments' AS TableName, COUNT(*) AS [RowCount] FROM dbo.Departments
UNION ALL SELECT 'Categories',  COUNT(*) FROM dbo.Categories
UNION ALL SELECT 'Customers',          COUNT(*) FROM dbo.Customers
UNION ALL SELECT 'CustomerAddresses',  COUNT(*) FROM dbo.CustomerAddresses
UNION ALL SELECT 'Products',    COUNT(*) FROM dbo.Products
UNION ALL SELECT 'Orders',      COUNT(*) FROM dbo.Orders
UNION ALL SELECT 'OrderItems',  COUNT(*) FROM dbo.OrderItems;
GO

PRINT 'All tables populated successfully.';
GO
