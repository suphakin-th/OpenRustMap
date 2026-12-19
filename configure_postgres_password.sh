#!/bin/bash
# Configure PostgreSQL password for external access
# This allows DBeaver and other tools to connect

set -e

echo "=== Configuring PostgreSQL Password and Authentication ==="
echo ""

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Step 1: Set password for postgres user
echo -e "${BLUE}[1/3] Setting password for postgres user...${NC}"
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'test';"
echo -e "${GREEN}✓ Password set to 'test'${NC}"

# Step 2: Update pg_hba.conf for password authentication
echo -e "${BLUE}[2/3] Configuring PostgreSQL authentication...${NC}"
PG_HBA="/var/lib/pgsql/data/pg_hba.conf"

# Backup original file
sudo cp "$PG_HBA" "$PG_HBA.backup.$(date +%s)"

# Update authentication methods
# Change 'peer' and 'ident' to 'md5' for password authentication
sudo sed -i 's/^\(local.*all.*postgres.*\)peer/\1md5/' "$PG_HBA"
sudo sed -i 's/^\(host.*all.*all.*127\.0\.0\.1\/32.*\)ident/\1md5/' "$PG_HBA"
sudo sed -i 's/^\(host.*all.*all.*::1\/128.*\)ident/\1md5/' "$PG_HBA"

# Add explicit rule for openrustmap database if not exists
if ! sudo grep -q "local.*openrustmap.*postgres.*md5" "$PG_HBA"; then
    sudo sed -i '/^# "local" is for Unix domain socket connections only/a local   openrustmap     postgres                                md5' "$PG_HBA"
fi

echo -e "${GREEN}✓ Authentication configured${NC}"

# Step 3: Reload PostgreSQL
echo -e "${BLUE}[3/3] Reloading PostgreSQL configuration...${NC}"
sudo systemctl reload postgresql
sleep 1

echo -e "${GREEN}✓ PostgreSQL reloaded${NC}"
echo ""
echo -e "${GREEN}=== Configuration Complete! ===${NC}"
echo ""
echo "Connection details for DBeaver:"
echo "  Host: localhost"
echo "  Port: 5432"
echo "  Database: openrustmap"
echo "  Username: postgres"
echo "  Password: test"
echo ""
echo "Test connection:"
echo "  psql -U postgres -d openrustmap -h localhost"
echo "  (Password: test)"
echo ""
