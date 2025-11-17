-- =============================================
-- Stored Procedure: sp_CreateUser
-- Description: Creates a new user in the system
-- Author: Ashish Dadhich
-- Created Date: 2025-01-17
-- =============================================

IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_CreateUser')
    DROP PROCEDURE sp_CreateUser
GO

CREATE PROCEDURE sp_CreateUser
    @Username NVARCHAR(100),
    @Email NVARCHAR(255),
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @PasswordHash NVARCHAR(255),
    @CreatedBy INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validate inputs
        IF @Username IS NULL OR @Email IS NULL
        BEGIN
            RAISERROR('Username and Email are required', 16, 1);
            RETURN;
        END

        -- Check if user already exists
        IF EXISTS (SELECT 1 FROM Users WHERE Username = @Username OR Email = @Email)
        BEGIN
            RAISERROR('User with this username or email already exists', 16, 1);
            RETURN;
        END

        -- Insert new user
        INSERT INTO Users (Username, Email, FirstName, LastName, PasswordHash, CreatedDate, CreatedBy, IsActive)
        VALUES (@Username, @Email, @FirstName, @LastName, @PasswordHash, GETDATE(), @CreatedBy, 1);

        COMMIT TRANSACTION;

        PRINT 'User created successfully: ' + @Username;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

PRINT 'Stored procedure sp_CreateUser created successfully';
