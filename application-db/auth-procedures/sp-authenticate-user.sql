-- =============================================
-- Stored Procedure: sp_AuthenticateUser
-- Description: Authenticates a user and returns user information
-- Author: Ashish Dadhich
-- Created Date: 2025-01-17
-- =============================================

IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_AuthenticateUser')
    DROP PROCEDURE sp_AuthenticateUser
GO

CREATE PROCEDURE sp_AuthenticateUser
    @Username NVARCHAR(100),
    @PasswordHash NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        -- Validate inputs
        IF @Username IS NULL OR @PasswordHash IS NULL
        BEGIN
            RAISERROR('Username and Password are required', 16, 1);
            RETURN;
        END

        -- Check if user exists and password matches
        IF EXISTS (
            SELECT 1
            FROM Users
            WHERE Username = @Username
                AND PasswordHash = @PasswordHash
                AND IsActive = 1
        )
        BEGIN
            -- Update last login time
            UPDATE Users
            SET LastLoginDate = GETDATE()
            WHERE Username = @Username;

            -- Return user information
            SELECT
                UserId,
                Username,
                Email,
                FirstName,
                LastName,
                IsActive,
                CreatedDate,
                LastLoginDate
            FROM Users
            WHERE Username = @Username;

            PRINT 'Authentication successful for user: ' + @Username;
        END
        ELSE
        BEGIN
            RAISERROR('Invalid username or password', 16, 1);
            RETURN;
        END

    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

PRINT 'Stored procedure sp_AuthenticateUser created successfully';
