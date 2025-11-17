#!/bin/bash

# SP Automation Utility
# This script helps manage and execute stored procedures across multiple databases

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration file
CONFIG_FILE=".sp-config"

# Function to display usage
usage() {
    cat << EOF
${BLUE}SP Automation Utility${NC}

Usage: ./run-sp.sh [OPTIONS]

Options:
    -a, --all                   Run all stored procedures in all databases
    -d, --database <name>       Specify database (application-db, another-builder-db, cms-db)
    -i, --individual <file>     Run a specific SP file
    -f, --folder <name>         Run all SPs in a specific folder
    -l, --list                  List all available SPs
    -c, --configure             Configure database connection settings
    -h, --help                  Display this help message

Examples:
    ./run-sp.sh -a                                    # Run all SPs in all databases
    ./run-sp.sh -d application-db                     # Run all SPs in application-db
    ./run-sp.sh -d application-db -f user-management  # Run all SPs in specific folder
    ./run-sp.sh -i application-db/user-management/sp-create-user.sql  # Run specific SP

EOF
    exit 1
}

# Function to load configuration
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        source "$CONFIG_FILE"
    else
        echo -e "${YELLOW}Configuration file not found. Please run with -c to configure.${NC}"
        exit 1
    fi
}

# Function to configure database settings
configure_db() {
    echo -e "${BLUE}Database Configuration${NC}"
    echo "================================"

    read -p "Database Host [localhost]: " DB_HOST
    DB_HOST=${DB_HOST:-localhost}

    read -p "Database Port [1433]: " DB_PORT
    DB_PORT=${DB_PORT:-1433}

    read -p "Database User: " DB_USER

    read -sp "Database Password: " DB_PASSWORD
    echo

    read -p "Use Windows Authentication? (y/n) [n]: " USE_WIN_AUTH
    USE_WIN_AUTH=${USE_WIN_AUTH:-n}

    # Save configuration
    cat > "$CONFIG_FILE" << EOF
DB_HOST="$DB_HOST"
DB_PORT="$DB_PORT"
DB_USER="$DB_USER"
DB_PASSWORD="$DB_PASSWORD"
USE_WIN_AUTH="$USE_WIN_AUTH"
EOF

    chmod 600 "$CONFIG_FILE"
    echo -e "${GREEN}Configuration saved successfully!${NC}"
    echo -e "${YELLOW}Note: .sp-config contains sensitive data. It's already added to .gitignore${NC}"
}

# Function to get database name from folder
get_db_name() {
    local folder=$1
    case $folder in
        application-db)
            echo "ApplicationDB"
            ;;
        another-builder-db)
            echo "anotherBuilderDB"
            ;;
        cms-db)
            echo "CMSDB"
            ;;
        *)
            echo ""
            ;;
    esac
}

# Function to execute SQL file using sqlcmd
execute_sql_file() {
    local sql_file=$1
    local db_name=$2

    echo -e "${BLUE}Executing: ${sql_file}${NC}"

    if [ "$USE_WIN_AUTH" = "y" ]; then
        sqlcmd -S "$DB_HOST,$DB_PORT" -d "$db_name" -E -i "$sql_file"
    else
        sqlcmd -S "$DB_HOST,$DB_PORT" -d "$db_name" -U "$DB_USER" -P "$DB_PASSWORD" -i "$sql_file"
    fi

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Successfully executed: $sql_file${NC}"
        return 0
    else
        echo -e "${RED}✗ Failed to execute: $sql_file${NC}"
        return 1
    fi
}

# Function to list all SPs
list_sps() {
    echo -e "${BLUE}Available Stored Procedures:${NC}"
    echo "================================"

    for db_folder in application-db another-builder-db cms-db; do
        if [ -d "$db_folder" ]; then
            echo -e "\n${GREEN}$db_folder${NC}"
            find "$db_folder" -name "*.sql" -type f | while read -r file; do
                echo "  - $file"
            done
        fi
    done
}

# Function to run all SPs in a folder
run_folder_sps() {
    local folder_path=$1
    local db_name=$2
    local success_count=0
    local fail_count=0

    echo -e "${BLUE}Running all SPs in: $folder_path${NC}"

    find "$folder_path" -name "*.sql" -type f | sort | while read -r sql_file; do
        if execute_sql_file "$sql_file" "$db_name"; then
            ((success_count++))
        else
            ((fail_count++))
        fi
    done

    echo -e "\n${GREEN}Completed. Success: $success_count, Failed: $fail_count${NC}"
}

# Function to run all SPs in a database
run_database_sps() {
    local db_folder=$1
    local db_name=$(get_db_name "$db_folder")

    if [ -z "$db_name" ]; then
        echo -e "${RED}Invalid database folder: $db_folder${NC}"
        exit 1
    fi

    if [ ! -d "$db_folder" ]; then
        echo -e "${RED}Database folder not found: $db_folder${NC}"
        exit 1
    fi

    echo -e "${BLUE}Running all SPs in database: $db_name${NC}"
    echo "================================"

    local total_success=0
    local total_fail=0

    find "$db_folder" -name "*.sql" -type f | sort | while read -r sql_file; do
        if execute_sql_file "$sql_file" "$db_name"; then
            ((total_success++))
        else
            ((total_fail++))
        fi
        echo ""
    done

    echo -e "${GREEN}Database $db_name completed.${NC}"
}

# Function to run all SPs in all databases
run_all_sps() {
    echo -e "${BLUE}Running all stored procedures...${NC}"
    echo "================================"

    for db_folder in application-db another-builder-db cms-db; do
        if [ -d "$db_folder" ]; then
            echo -e "\n${YELLOW}Processing $db_folder...${NC}"
            run_database_sps "$db_folder"
        fi
    done

    echo -e "\n${GREEN}All databases processed!${NC}"
}

# Function to run individual SP
run_individual_sp() {
    local sp_file=$1

    if [ ! -f "$sp_file" ]; then
        echo -e "${RED}File not found: $sp_file${NC}"
        exit 1
    fi

    # Extract database folder from path
    local db_folder=$(echo "$sp_file" | cut -d'/' -f1)
    local db_name=$(get_db_name "$db_folder")

    if [ -z "$db_name" ]; then
        echo -e "${RED}Could not determine database from file path${NC}"
        exit 1
    fi

    execute_sql_file "$sp_file" "$db_name"
}

# Main script
main() {
    if [ $# -eq 0 ]; then
        usage
    fi

    case "$1" in
        -c|--configure)
            configure_db
            exit 0
            ;;
        -h|--help)
            usage
            ;;
        -l|--list)
            list_sps
            exit 0
            ;;
    esac

    # Load configuration for other operations
    load_config

    case "$1" in
        -a|--all)
            run_all_sps
            ;;
        -d|--database)
            if [ -z "$2" ]; then
                echo -e "${RED}Error: Database name required${NC}"
                usage
            fi
            if [ -n "$3" ] && [ "$3" = "-f" ] && [ -n "$4" ]; then
                run_folder_sps "$2/$4" "$(get_db_name $2)"
            else
                run_database_sps "$2"
            fi
            ;;
        -i|--individual)
            if [ -z "$2" ]; then
                echo -e "${RED}Error: File path required${NC}"
                usage
            fi
            run_individual_sp "$2"
            ;;
        *)
            echo -e "${RED}Invalid option: $1${NC}"
            usage
            ;;
    esac
}

main "$@"
