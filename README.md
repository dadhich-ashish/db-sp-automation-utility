# Stored Procedure Automation Utility

A comprehensive automation utility for managing and deploying SQL Server stored procedures across multiple databases. This tool helps database developers and engineers maintain and execute stored procedures efficiently in a team environment.

## Overview

This utility provides a centralized way to manage stored procedures for multiple databases:
- **application-db**: Core application database procedures
- **another-db**: Another DB functionality procedures

## Features

- Execute all stored procedures across all databases
- Run procedures for a specific database
- Execute individual stored procedure files
- Run all procedures in a specific folder
- List all available stored procedures
- Interactive database configuration
- Color-coded output for better visibility
- Transaction-based execution with error handling

## Directory Structure

```
sp-automation-utility/
├── run-sp.sh                           # Main execution script
├── .sp-config                          # Database configuration (auto-generated)
├── .gitignore                          # Git ignore rules
├── README.md                           # This file
│
├── application-db/                     # Application database SPs
│   ├── user-management/
│   │   ├── sp-create-user.sql
│   │   └── sp-readme.md
│   └── auth-procedures/
│       ├── sp-authenticate-user.sql
│       └── sp-readme.md
│
├── another-db/                  #  Database SPs
│   ├── templates/
│   │   ├── sp-get-template.sql
│   │   └── sp-readme.md
│   └── user/
│       ├── sp-save.sql
│       └── sp-readme.md
```

## Prerequisites

- SQL Server (2016 or later)
- `sqlcmd` utility installed and available in PATH
- Bash shell (Linux, macOS, or Git Bash on Windows)
- Appropriate database permissions to create/modify stored procedures

### Installing sqlcmd

**Windows:**
- Install SQL Server Management Studio (SSMS) or
- Download [SQL Server Command Line Utilities](https://docs.microsoft.com/en-us/sql/tools/sqlcmd-utility)

**macOS:**
```bash
brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
brew update
brew install mssql-tools
```

**Linux (Ubuntu/Debian):**
```bash
curl https://packages.microsoft.com/keys/microsoft.asc | sudo apt-key add -
curl https://packages.microsoft.com/config/ubuntu/$(lsb_release -rs)/prod.list | sudo tee /etc/apt/sources.list.d/mssql-release.list
sudo apt-get update
sudo apt-get install mssql-tools unixodbc-dev
```

## Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd sp-automation-utility
```

### 2. Make the Script Executable

```bash
chmod +x run-sp.sh
```

### 3. Configure Database Connection

```bash
./run-sp.sh -c
```

You'll be prompted for:
- Database Host (default: localhost)
- Database Port (default: 1433)
- Database User
- Database Password
- Windows Authentication (y/n)

**Note:** Configuration is saved in `.sp-config` which is automatically excluded from git.

## Usage

### View Help

```bash
./run-sp.sh -h
```

### List All Available Stored Procedures

```bash
./run-sp.sh -l
```

### Run All Stored Procedures

Execute all SPs across all databases:

```bash
./run-sp.sh -a
```

### Run All SPs for a Specific Database

```bash
# Application database
./run-sp.sh -d application-db

# another builder database
./run-sp.sh -d another-builder-db

# CMS database
./run-sp.sh -d cms-db
```

### Run All SPs in a Specific Folder

```bash
./run-sp.sh -d application-db -f user-management
./run-sp.sh -d another-builder-db -f another-templates
./run-sp.sh -d cms-db -f content-management
```

### Run Individual Stored Procedure

```bash
./run-sp.sh -i application-db/user-management/sp-create-user.sql
./run-sp.sh -i another-builder-db/another-templates/sp-get-template.sql
./run-sp.sh -i cms-db/content-management/sp-create-content.sql
```

## Database Mappings

The utility automatically maps folder names to database names:

| Folder Name | Database Name |
|------------|---------------|
| application-db | ApplicationDB |
| another-db | AnotherDB |

**Note:** You can modify these mappings in the `get_db_name()` function in [run-sp.sh](run-sp.sh).

## Adding New Stored Procedures

### 1. Create a New Folder (Optional)

```bash
mkdir -p application-db/new-feature
```

### 2. Add Your SQL File

Create your stored procedure file (e.g., `sp-your-procedure.sql`):

```sql
-- =============================================
-- Stored Procedure: sp_YourProcedure
-- Description: What this procedure does
-- Author: Your Name
-- Created Date: YYYY-MM-DD
-- =============================================

IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND name = 'sp_YourProcedure')
    DROP PROCEDURE sp_YourProcedure
GO

CREATE PROCEDURE sp_YourProcedure
    @Param1 NVARCHAR(100),
    @Param2 INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Your procedure logic here

END
GO

PRINT 'Stored procedure sp_YourProcedure created successfully';
```

### 3. Create Documentation

Create a `sp-readme.md` file in the same folder documenting your procedures.

### 4. Run the Procedure

```bash
./run-sp.sh -i application-db/new-feature/sp-your-procedure.sql
```

## Best Practices

### Stored Procedure Guidelines

1. **Always include DROP IF EXISTS** before CREATE
2. **Add meaningful comments** and header documentation
3. **Use transactions** for data modification
4. **Implement error handling** with TRY-CATCH blocks
5. **Add PRINT statements** to confirm successful execution
6. **Validate inputs** before processing
7. **Use consistent naming** conventions (sp_FeatureName)

### Documentation

1. Each folder should have a `sp-readme.md` file
2. Document all parameters and their purposes
3. Include usage examples
4. Note any dependencies
5. Keep maintenance notes updated

### Version Control

1. Commit logical changes together
2. Use meaningful commit messages
3. Never commit `.sp-config` (contains credentials)
4. Review changes before executing on production

## Team Workflow

### For Database Developers

1. Create/update stored procedures in appropriate folders
2. Document changes in `sp-readme.md`
3. Test locally using the utility
4. Commit and push changes
5. Notify team of new procedures

### For Engineers

1. Pull latest changes from repository
2. Configure local database connection (one-time)
3. Run the utility to update local database:
   ```bash
   ./run-sp.sh -a
   ```
4. Stored procedures are now available in your local database

## Troubleshooting

### Connection Issues

```bash
# Test connection manually
sqlcmd -S localhost,1433 -U your_user -P your_password -Q "SELECT @@VERSION"
```

### Permission Issues

Ensure your database user has permissions:
```sql
GRANT CREATE PROCEDURE TO [your_user];
GRANT ALTER ON SCHEMA::dbo TO [your_user];
```

### Script Not Executable

```bash
chmod +x run-sp.sh
```

### Configuration Lost

Re-run configuration:
```bash
./run-sp.sh -c
```

## Security Considerations

- `.sp-config` contains database credentials and is excluded from git
- Never commit credentials to version control
- Use least-privilege accounts for different environments
- Consider using Windows Authentication when possible
- Rotate passwords regularly
- Review stored procedures for SQL injection vulnerabilities

## Environment-Specific Configuration

For different environments (dev, staging, production), you can:

1. Create separate config files:
   ```bash
   cp .sp-config .sp-config.dev
   cp .sp-config .sp-config.staging
   ```

2. Modify the script to accept environment parameter
3. Load appropriate config based on environment

## Contributing

1. Create a feature branch
2. Add/modify stored procedures
3. Update documentation
4. Test thoroughly in local environment
5. Submit pull request with description of changes

## License

[Your License Here]

## Support

For issues or questions:
- Create an issue in the repository
- Contact the Ashish Dadhich
- Check the documentation in individual `sp-readme.md` files

## Changelog

### Version 1.0.0 (2025-01-17)
- Initial release
- Support for three databases
- Basic CRUD operations for each database
- Interactive configuration
- Comprehensive documentation
