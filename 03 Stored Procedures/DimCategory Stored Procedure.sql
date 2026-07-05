CREATE PROCEDURE dbo.UpdateDimCategory
    @CategoryID INT,
    @CategoryName NVARCHAR(100),
    @DepartmentKey INT
AS
BEGIN
    IF NOT EXISTS (
        SELECT CategorySK FROM dbo.DimCategory
        WHERE AlternateCategoryID = @CategoryID
    )
    BEGIN
        INSERT INTO dbo.DimCategory (AlternateCategoryID, CategoryName, DepartmentKey, InsertDate, ModifiedDate)
        VALUES (@CategoryID, @CategoryName, @DepartmentKey, GETDATE(), GETDATE())
    END
    ELSE
    BEGIN
        UPDATE dbo.DimCategory
        SET CategoryName = @CategoryName,
            DepartmentKey = @DepartmentKey,
            ModifiedDate = GETDATE()
        WHERE AlternateCategoryID = @CategoryID
    END
END;