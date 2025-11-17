# Quick Start Guide

Get up and running with the SP Automation Utility in 5 minutes!

## 1. Initial Setup (One-Time)

### Clone and Navigate
```bash
cd sp-automation-utility
chmod +x run-sp.sh
```

### Configure Database Connection
```bash
./run-sp.sh -c
```

Enter your database details when prompted:
- **Host**: Your SQL Server hostname (e.g., localhost, 192.168.1.100)
- **Port**: Usually 1433
- **Username**: Your database username
- **Password**: Your database password
- **Windows Auth**: y or n

## 2. Verify Setup

### List Available Procedures
```bash
./run-sp.sh -l
```

You should see all stored procedures organized by database.

## 3. Common Usage Scenarios

### Scenario 1: Fresh Setup - Run Everything
```bash
./run-sp.sh -a
```
This runs all stored procedures across all databases. Perfect for initial setup!

### Scenario 2: Update Specific Database
```bash
# Update only application database
./run-sp.sh -d application-db

# Update only resume builder database
./run-sp.sh -d resume-builder-db

# Update only CMS database
./run-sp.sh -d cms-db
```

### Scenario 3: Test Single Procedure
```bash
./run-sp.sh -i application-db/user-management/sp-create-user.sql
```

### Scenario 4: Update Specific Feature Area
```bash
./run-sp.sh -d application-db -f user-management
```

## 4. Daily Workflow for Developers

### Morning Routine - Sync Your Database
```bash
# Pull latest code
git pull origin main

# Update your local database
./run-sp.sh -a

# Start coding!
```

### After Making Changes
```bash
# Test your new/modified procedure
./run-sp.sh -i path/to/your/sp-file.sql

# If successful, commit and push
git add .
git commit -m "Add/Update sp_YourProcedure"
git push
```

## 5. Troubleshooting Quick Fixes

### Can't Connect to Database?
```bash
# Test connection manually
sqlcmd -S localhost,1433 -U your_user -P your_password -Q "SELECT @@VERSION"

# If fails, reconfigure
./run-sp.sh -c
```

### Permission Denied on Script?
```bash
chmod +x run-sp.sh
```

### Forgot Your Configuration?
```bash
# Just reconfigure
./run-sp.sh -c
```

## 6. Adding Your First Stored Procedure

### Step-by-Step

1. **Create your SQL file**
   ```bash
   # Example: Adding to application-db/user-management
   nano application-db/user-management/sp-delete-user.sql
   ```

2. **Write your procedure** (use existing ones as templates)

3. **Test it**
   ```bash
   ./run-sp.sh -i application-db/user-management/sp-delete-user.sql
   ```

4. **Document it**
   - Add details to `sp-readme.md` in the same folder

5. **Commit and share**
   ```bash
   git add application-db/user-management/
   git commit -m "Add sp_DeleteUser procedure"
   git push
   ```

## 7. Help Commands

```bash
# Show all options
./run-sp.sh -h

# List all procedures
./run-sp.sh -l

# Configure database
./run-sp.sh -c
```

## Next Steps

- Read [README.md](README.md) for detailed documentation
- Check [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines
- Review example procedures in each database folder
- Explore `sp-readme.md` files for procedure documentation

## Pro Tips

1. **Alias for convenience**
   ```bash
   # Add to your .bashrc or .zshrc
   alias sp='./run-sp.sh'

   # Now you can use:
   sp -a
   sp -l
   sp -d application-db
   ```

2. **Multiple environments**
   - Create separate config files for dev/staging/prod
   - Example: `.sp-config.dev`, `.sp-config.prod`

3. **Before committing**
   - Always test locally first
   - Review your changes
   - Update documentation

4. **Working in teams**
   - Pull latest changes daily
   - Communicate new procedures to team
   - Keep documentation updated

## Common Commands Reference

| Task | Command |
|------|---------|
| Configure DB | `./run-sp.sh -c` |
| List all SPs | `./run-sp.sh -l` |
| Run everything | `./run-sp.sh -a` |
| Run one database | `./run-sp.sh -d database-name` |
| Run one folder | `./run-sp.sh -d database-name -f folder-name` |
| Run one file | `./run-sp.sh -i path/to/file.sql` |
| Get help | `./run-sp.sh -h` |

---

**Need more help?** Check the main [README.md](README.md) or create an issue!
