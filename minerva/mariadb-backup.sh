#!/bin/bash

# =============================================================================
# mariadb-backup.sh — MariaDB Daily Backup
# Dumps all MariaDB databases to a compressed .sql.gz file.
# Retains backups for 30 days, then prunes automatically.
#
# Credentials are loaded from /etc/mariadb-backup.env
# Create this file with the following content:
#   DB_PASSWORD=your_password_here
# Then lock it down:
#   sudo chown root:root /etc/mariadb-backup.env
#   sudo chmod 600 /etc/mariadb-backup.env
# =============================================================================

CREDENTIALS_FILE="/etc/mariadb-backup.env"

# Check credentials file exists
if [ ! -f "$CREDENTIALS_FILE" ]; then
    echo "Error: Credentials file not found at $CREDENTIALS_FILE"
    echo "Create it with: DB_PASSWORD=your_password_here"
    echo "Then run:"
    echo "  sudo chown root:root $CREDENTIALS_FILE"
    echo "  sudo chmod 600 $CREDENTIALS_FILE"
    exit 1
fi

# Load credentials
source "$CREDENTIALS_FILE"

# Verify password was loaded
if [ -z "$DB_PASSWORD" ]; then
    echo "Error: DB_PASSWORD is not set in $CREDENTIALS_FILE"
    exit 1
fi

# Ensure backup directory exists
BACKUP_DIR="/srv/backups/mariadb"
mkdir -p "$BACKUP_DIR"

# Run backup
DATE=$(date +%Y-%m-%d_%H-%M-%S)
FILENAME="$BACKUP_DIR/bookstack-$DATE.sql.gz"

docker exec mariadb mariadb-dump -u root -p"$DB_PASSWORD" --all-databases | gzip > "$FILENAME"

# Prune backups older than 30 days
find "$BACKUP_DIR" -name "*.sql.gz" -mtime +30 -delete

echo "Backup saved to $FILENAME"