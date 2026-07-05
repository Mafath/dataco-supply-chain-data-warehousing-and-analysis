CREATE PROCEDURE dbo.UpdateDimProduct
    @ProductCardID INT,
    @ProductName NVARCHAR(200),
    @ProductPrice DECIMAL(10,2),
    @ProductStatus INT,
    @ProductImage NVARCHAR(500),
    @ProductDescription NVARCHAR(MAX),
    @CategoryKey INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT ProductSK FROM dbo.DimProduct
        WHERE AlternateProductCardID = @ProductCardID
    )
    BEGIN
        INSERT INTO dbo.DimProduct (AlternateProductCardID, ProductName, ProductPrice, ProductStatus, ProductImage, ProductDescription, CategoryKey, InsertDate, ModifiedDate)
        VALUES (@ProductCardID, @ProductName, @ProductPrice, @ProductStatus, @ProductImage, @ProductDescription, @CategoryKey, GETDATE(), GETDATE())
    END
    ELSE
    BEGIN
        UPDATE dbo.DimProduct
        SET ProductName = @ProductName,
            ProductPrice = @ProductPrice,
            ProductStatus = @ProductStatus,
            ProductImage = @ProductImage,
            ProductDescription = @ProductDescription,
            CategoryKey = @CategoryKey,
            ModifiedDate = GETDATE()
        WHERE AlternateProductCardID = @ProductCardID
    END
END;