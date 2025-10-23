#!/bin/bash

# Food Label Analyzer - Database Setup Script

echo "🗄️  Food Label Analyzer - Database Setup"
echo "========================================"
echo ""

# Check if MySQL is installed
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL is not installed or not in PATH"
    echo "   Please install MySQL 8.0+ first"
    exit 1
fi

echo "✓ MySQL found"
echo ""

# Get MySQL credentials
read -p "Enter MySQL username [root]: " DB_USER
DB_USER=${DB_USER:-root}

read -sp "Enter MySQL password: " DB_PASS
echo ""
echo ""

# Test connection
echo "Testing MySQL connection..."
mysql -u"$DB_USER" -p"$DB_PASS" -e "SELECT VERSION();" > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "❌ Failed to connect to MySQL"
    echo "   Please check your credentials"
    exit 1
fi

echo "✓ MySQL connection successful"
echo ""

# Create database and tables
echo "Creating database schema..."
mysql -u"$DB_USER" -p"$DB_PASS" < database/schema.sql

if [ $? -ne 0 ]; then
    echo "❌ Failed to create database schema"
    exit 1
fi

echo "✓ Database schema created"
echo ""

# Load seed data
echo "Loading ingredient seed data..."
mysql -u"$DB_USER" -p"$DB_PASS" < database/seed_ingredients.sql

if [ $? -ne 0 ]; then
    echo "❌ Failed to load seed data"
    exit 1
fi

echo "✓ Seed data loaded successfully"
echo ""

# Verify setup
echo "Verifying setup..."
INGREDIENT_COUNT=$(mysql -u"$DB_USER" -p"$DB_PASS" -D food_analyzer -se "SELECT COUNT(*) FROM ingredients WHERE is_active = TRUE;")

echo "  📊 Total ingredients in database: $INGREDIENT_COUNT"
echo ""

# Update config file
echo "Updating configuration file..."

if [ ! -f "config.properties" ]; then
    cat > config.properties << EOF
# Database Configuration
db.host=localhost
db.port=3306
db.name=food_analyzer
db.username=$DB_USER
db.password=$DB_PASS
db.useSSL=false
db.serverTimezone=UTC

# HikariCP settings
db.pool.maximumPoolSize=10
db.pool.connectionTimeout=30000
db.pool.idleTimeout=600000
db.pool.maxLifetime=1800000

# Gemini API settings (configure later)
gemini.api.key=
gemini.model=gemini-pro
gemini.timeout=30000
gemini.enabled=false

# Score calculation settings
score.harmful.weight=1.5
score.moderate.weight=0.75
score.safe.threshold=80
score.moderate.threshold=50

# Application settings
app.version=1.0.0
app.enable.local.fallback=true
app.max.history.records=1000
EOF
    echo "✓ Configuration file created: config.properties"
else
    echo "✓ Configuration file already exists"
fi

echo ""
echo "========================================"
echo "✅ Database setup complete!"
echo ""
echo "Next steps:"
echo "1. Review config.properties and update if needed"
echo "2. Add your Gemini API key (Phase 3)"
echo "3. Run the application: ./run.sh"
echo ""
echo "To test the database:"
echo "  mysql -u$DB_USER -p -D food_analyzer"
echo ""

