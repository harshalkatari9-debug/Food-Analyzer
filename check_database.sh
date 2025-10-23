#!/bin/bash

# Database Check Script for Food Label Analyzer

echo "🗄️  Food Label Analyzer - Database Status"
echo "=========================================="
echo ""

# Database credentials
DB_USER="root"
DB_PASS="gundu"
DB_NAME="food_analyzer"

# Check if MySQL is running
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL not found in PATH"
    exit 1
fi

echo "✓ MySQL is installed"
echo ""

# Test connection
if ! mysql -u"$DB_USER" -p"$DB_PASS" -e "USE $DB_NAME;" 2>/dev/null; then
    echo "❌ Cannot connect to database '$DB_NAME'"
    echo "   Run: ./database/setup.sh"
    exit 1
fi

echo "✓ Database connection successful"
echo ""

# Show tables
echo "📊 Database Tables:"
echo "==================="
mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "SHOW TABLES;" 2>/dev/null
echo ""

# Show ingredient summary
echo "🍎 Ingredient Summary:"
echo "======================"
mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "
SELECT risk_level as Category, COUNT(*) as Count 
FROM ingredients 
WHERE is_active = TRUE 
GROUP BY risk_level 
ORDER BY FIELD(risk_level, 'harmful', 'moderate', 'safe');
" 2>/dev/null
echo ""

# Show sample ingredients
echo "📋 Sample Ingredients (First 10):"
echo "=================================="
mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "
SELECT canonical_name as Ingredient, risk_level as Risk, category as Type 
FROM ingredients 
WHERE is_active = TRUE 
LIMIT 10;
" 2>/dev/null
echo ""

# Show analyses count
echo "📊 Analysis History:"
echo "===================="
mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "
SELECT COUNT(*) as Total_Analyses FROM analyses;
" 2>/dev/null
echo ""

# Show recent analyses (if any)
ANALYSIS_COUNT=$(mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -se "SELECT COUNT(*) FROM analyses;" 2>/dev/null)

if [ "$ANALYSIS_COUNT" -gt 0 ]; then
    echo "📝 Recent Analyses (Last 5):"
    echo "============================"
    mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "
    SELECT 
        DATE_FORMAT(timestamp, '%Y-%m-%d %H:%i') as Time,
        COALESCE(product_name, 'Unknown') as Product,
        CONCAT(ROUND(health_score), '/100') as Score,
        verdict as Verdict,
        total_count as Ingredients
    FROM analyses 
    ORDER BY timestamp DESC 
    LIMIT 5;
    " 2>/dev/null
    echo ""
fi

# Configuration check
echo "⚙️  Configuration:"
echo "=================="
mysql -u"$DB_USER" -p"$DB_PASS" -D"$DB_NAME" -e "
SELECT config_key as Setting, config_value as Value 
FROM app_config 
WHERE config_key IN ('harmful_weight', 'moderate_weight', 'safe_threshold', 'moderate_threshold')
ORDER BY config_key;
" 2>/dev/null
echo ""

echo "=========================================="
echo "✅ Database is healthy and operational!"
echo ""
echo "Database:   food_analyzer"
echo "Username:   root"
echo "Password:   gundu"
echo ""
echo "To explore interactively:"
echo "  mysql -u root -pgundu -D food_analyzer"
echo ""

