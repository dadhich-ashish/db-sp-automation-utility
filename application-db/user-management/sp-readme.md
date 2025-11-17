# User Management Stored Procedures

This folder contains stored procedures related to user management functionality.

## Stored Procedures

### sp_CreateUser
**Purpose:** Creates a new user in the system

**Parameters:**
- `@Username` (NVARCHAR(100)) - Required: User's login username
- `@Email` (NVARCHAR(255)) - Required: User's email address
- `@FirstName` (NVARCHAR(100)) - Optional: User's first name
- `@LastName` (NVARCHAR(100)) - Optional: User's last name
- `@PasswordHash` (NVARCHAR(255)) - Required: Hashed password
- `@CreatedBy` (INT) - Optional: ID of the user creating this record

**Usage Example:**
```sql
EXEC sp_CreateUser
    @Username = 'johndoe',
    @Email = 'john.doe@example.com',
    @FirstName = 'John',
    @LastName = 'Doe',
    @PasswordHash = 'hashed_password_here',
    @CreatedBy = 1;
```

**Dependencies:**
- Requires `Users` table to exist

**Notes:**
- Validates that username and email are unique
- Sets user as active by default
- Transaction-based for data integrity

## Maintenance Notes
- Last Updated: 2025-01-17
- Database: ApplicationDB
- Schema: dbo
