CREATE PROCEDURE dbo.UpdateDimDepartment
    @DepartmentID INT,
    @DepartmentName NVARCHAR(100)
AS
BEGIN
    IF NOT EXISTS (
        SELECT DepartmentSK FROM dbo.DimDepartment
        WHERE AlternateDepartmentID = @DepartmentID
    )
    BEGIN
        INSERT INTO dbo.DimDepartment (AlternateDepartmentID, DepartmentName, InsertDate, ModifiedDate)
        VALUES (@DepartmentID, @DepartmentName, GETDATE(), GETDATE())
    END
    ELSE
    BEGIN
        UPDATE dbo.DimDepartment
        SET DepartmentName = @DepartmentName,
            ModifiedDate = GETDATE()
        WHERE AlternateDepartmentID = @DepartmentID
    END
END;