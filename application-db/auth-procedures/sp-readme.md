# Authentication Stored Procedures

This folder contains stored procedures related to authentication and authorization.

## Stored Procedures

### sp_AuthenticateUser
**Purpose:** Authenticates a user and returns user information if credentials are valid

**Parameters:**
- `@Username` (NVARCHAR(100)) - Required: User's login username
- `@PasswordHash` (NVARCHAR(255)) - Required: Hashed password to verify

**Usage Example:**
```sql
EXEC sp_AuthenticateUser
    @Username = 'johndoe',
    @PasswordHash = 'hashed_password_here';
```

**Returns:**
- User information including UserId, Username, Email, Names, and dates
- Error message if authentication fails

**Dependencies:**
- Requires `Users` table to exist

**Notes:**
- Only authenticates active users (IsActive = 1)
- Updates LastLoginDate on successful authentication
- Returns error for invalid credentials

## Maintenance Notes
- Last Updated: 2025-01-17
- Database: ApplicationDB
- Schema: dbo
