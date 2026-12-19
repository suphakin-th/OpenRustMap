#!/bin/bash
# Quick database setup status check

echo "=== Database Setup Status ==="
echo ""

# 1. PostgreSQL running?
if systemctl is-active --quiet postgresql 2>/dev/null; then
    echo "✓ PostgreSQL is running"
else
    echo "✗ PostgreSQL NOT running - run: sudo systemctl start postgresql"
fi

# 2. Database exists?
if sudo -u postgres psql -lqt 2>/dev/null | cut -d \| -f 1 | grep -qw openrustmap; then
    echo "✓ Database 'openrustmap' exists"
else
    echo "✗ Database 'openrustmap' NOT found"
fi

# 3. Can connect with password?
if PGPASSWORD=test psql -U postgres -d openrustmap -h localhost -c "SELECT 1;" &>/dev/null; then
    echo "✓ Password authentication works"
else
    echo "✗ Password authentication FAILED"
    echo "  → Run: ./configure_postgres_password.sh"
fi

# 4. Migrations run?
if PGPASSWORD=test psql -U postgres -d openrustmap -h localhost -c "\dt" 2>/dev/null | grep -q osm_features; then
    echo "✓ Migrations have been run"
else
    echo "✗ Migrations NOT run yet"
    echo "  → Run: sqlx migrate run"
fi

echo ""
