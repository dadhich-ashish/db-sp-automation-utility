# Contributing to SP Automation Utility

Thank you for considering contributing to this project! This document provides guidelines for contributing stored procedures and improvements.

## How to Contribute

### Adding New Stored Procedures

1. **Choose the Right Database Folder**
   - `application-db/`: Core application functionality

2. **Create or Use Existing Subfolder**
   ```bash
   # Create new feature folder if needed
   mkdir -p application-db/your-feature
   ```

3. **Write Your Stored Procedure**

   Follow this template:
   ```sql
   -- =============================================
   -- Stored Procedure: sp_YourProcedureName
   -- Description: Clear description of what it does
   -- Author: Your Name
   -- Created Date: YYYY-MM-DD
   -- Modified: [Date] - [Your Name] - [What changed]
   -- =============================================

   IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_YourProcedureName')
       DROP PROCEDURE sp_YourProcedureName
   GO

   CREATE PROCEDURE sp_YourProcedureName
       @Param1 DATATYPE,
       @Param2 DATATYPE = DEFAULT_VALUE
   AS
   BEGIN
       SET NOCOUNT ON;

       BEGIN TRY
           BEGIN TRANSACTION;

           -- Your logic here

           COMMIT TRANSACTION;
           PRINT 'sp_YourProcedureName executed successfully';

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

   PRINT 'Stored procedure sp_YourProcedureName created successfully';
   ```

4. **Document Your Procedure**

   Update or create `sp-readme.md` in the same folder:
   ```markdown
   ## sp_YourProcedureName
   **Purpose:** Brief description

   **Parameters:**
   - `@Param1` (DATATYPE) - Required/Optional: Description
   - `@Param2` (DATATYPE) - Required/Optional: Description

   **Usage Example:**
   \`\`\`sql
   EXEC sp_YourProcedureName
       @Param1 = 'value',
       @Param2 = 123;
   \`\`\`

   **Dependencies:**
   - List required tables
   - List other SPs if any

   **Notes:**
   - Important details
   - Edge cases
   - Performance considerations
   ```

5. **Test Locally**
   ```bash
   # Test your specific procedure
   ./run-sp.sh -i application-db/your-feature/sp-your-procedure.sql

   # Test all procedures in your folder
   ./run-sp.sh -d application-db -f your-feature
   ```

6. **Commit Your Changes**
   ```bash
   git add application-db/your-feature/
   git commit -m "Add sp_YourProcedureName for [feature description]"
   git push origin your-branch-name
   ```

## Code Standards

### Naming Conventions

- **Stored Procedures**: `sp_VerbNoun` (e.g., `sp_CreateUser`, `sp_GetanotherTemplate`)
- **Parameters**: `@PascalCase` (e.g., `@UserId`, `@FirstName`)
- **Variables**: `@PascalCase` (e.g., `@ErrorMessage`, `@TotalCount`)

### SQL Style Guide

1. **Keywords**: Use UPPERCASE for SQL keywords
   ```sql
   SELECT, INSERT, UPDATE, DELETE, WHERE, FROM, JOIN
   ```

2. **Indentation**: Use 4 spaces (or consistent tabs)

3. **Transactions**: Always use for data modifications
   ```sql
   BEGIN TRANSACTION;
   -- operations
   COMMIT TRANSACTION;
   ```

4. **Error Handling**: Always include TRY-CATCH
   ```sql
   BEGIN TRY
       -- code
   END TRY
   BEGIN CATCH
       IF @@TRANCOUNT > 0
           ROLLBACK TRANSACTION;
       -- error handling
   END CATCH
   ```

5. **Comments**:
   - Add header comments
   - Explain complex logic
   - Document assumptions

### Security Best Practices

1. **Prevent SQL Injection**
   - Use parameterized queries only
   - Never concatenate user input into SQL
   - Validate and sanitize all inputs

2. **Least Privilege**
   - Request only necessary permissions
   - Document required permissions

3. **Data Protection**
   - Don't log sensitive data
   - Use appropriate data types
   - Consider encryption for sensitive fields

### Performance Guidelines

1. **Indexing**
   - Document required indexes
   - Suggest optimal indexes in comments

2. **Avoid N+1 Queries**
   - Use JOINs instead of loops
   - Batch operations when possible

3. **Use SET NOCOUNT ON**
   - Include at the beginning of every procedure

4. **Return Only Needed Data**
   - Don't SELECT *
   - Limit result sets when appropriate

## Testing Checklist

Before submitting a pull request:

- [ ] Procedure creates/updates successfully
- [ ] All parameters are documented
- [ ] Error handling is implemented
- [ ] Transactions are used for data modifications
- [ ] Input validation is present
- [ ] Documentation is updated
- [ ] Examples are provided
- [ ] Tested on local database
- [ ] No credentials are committed
- [ ] Follows naming conventions
- [ ] Code is properly formatted

## Pull Request Process

1. **Create Feature Branch**
   ```bash
   git checkout -b feature/sp-your-feature-name
   ```

2. **Make Your Changes**
   - Add/modify stored procedures
   - Update documentation
   - Test thoroughly

3. **Commit with Clear Messages**
   ```bash
   git commit -m "Add sp_FeatureName for user management

   - Implements user creation with validation
   - Includes email uniqueness check
   - Adds comprehensive error handling"
   ```

4. **Push and Create PR**
   ```bash
   git push origin feature/sp-your-feature-name
   ```

5. **PR Description Should Include**
   - What procedures were added/modified
   - Why the changes were needed
   - Any breaking changes
   - Testing performed
   - Database schema changes (if any)

## Review Criteria

Reviewers will check:

1. **Functionality**
   - Does it solve the stated problem?
   - Are edge cases handled?

2. **Code Quality**
   - Follows style guide?
   - Proper error handling?
   - Well documented?

3. **Security**
   - No SQL injection vulnerabilities?
   - Input validation present?
   - Appropriate permissions?

4. **Performance**
   - Efficient queries?
   - Proper indexing suggested?
   - No obvious bottlenecks?

5. **Documentation**
   - README updated?
   - Parameters documented?
   - Examples provided?

## Getting Help

- Open an issue for questions
- Tag reviewers in PR for urgent reviews
- Consult with Ashish Dadhich for complex changes

## Recognition

Contributors will be:
- Listed in the CHANGELOG
- Credited in commit history
- Mentioned in release notes

Thank you for contributing!
