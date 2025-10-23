#!/bin/bash

# Food Label Analyzer - MySQL User Setup Script

echo "🔐 MySQL User Setup for Food Label Analyzer"
echo "==========================================="
echo ""

# Check if MySQL is accessible without password
echo "Testing MySQL connection..."
if mysql -u root -e "SELECT 1;" > /dev/null 2>&1; then
    echo "✓ Connected to MySQL without password"
    echo ""
    
    # Create dedicated user
    read -p "Create a new MySQL user for the app? [Y/n]: " CREATE_USER
    CREATE_USER=${CREATE_USER:-Y}
    
    if [[ $CREATE_USER == "Y" || $CREATE_USER == "y" ]]; then
        read -p "Enter username [foodapp]: " DB_USER
        DB_USER=${DB_USER:-foodapp}
        
        read -sp "Enter password for $DB_USER: " DB_PASS
        echo ""
        
        echo "Creating user $DB_USER..."
        mysql -u root << EOF
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON food_analyzer.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SELECT 'User created successfully!' as message;
EOF
        
        echo ""
        echo "✓ User created: $DB_USER"
        echo ""
        echo "Update your config.properties:"
        echo "  db.username=$DB_USER"
        echo "  db.password=$DB_PASS"
    fi
    
else
    echo "MySQL requires a password"
    echo ""
    read -p "Enter MySQL root username [root]: " ROOT_USER
    ROOT_USER=${ROOT_USER:-root}
    
    read -sp "Enter MySQL root password: " ROOT_PASS
    echo ""
    echo ""
    
    # Test connection
    if mysql -u"$ROOT_USER" -p"$ROOT_PASS" -e "SELECT 1;" > /dev/null 2>&1; then
        echo "✓ Connected successfully!"
        echo ""
        
        # Option to create dedicated user
        read -p "Create a dedicated app user? [Y/n]: " CREATE_USER
        CREATE_USER=${CREATE_USER:-Y}
        
        if [[ $CREATE_USER == "Y" || $CREATE_USER == "y" ]]; then
            read -p "Enter new username [foodapp]: " DB_USER
            DB_USER=${DB_USER:-foodapp}
            
            read -sp "Enter password for $DB_USER: " DB_PASS
            echo ""
            
            echo "Creating user..."
            mysql -u"$ROOT_USER" -p"$ROOT_PASS" << EOF
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON food_analyzer.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
EOF
            
            echo "✓ User created: $DB_USER"
            echo ""
            echo "Update your config.properties:"
            echo "  db.username=$DB_USER"
            echo "  db.password=$DB_PASS"
        else
            echo ""
            echo "Using root user"
            echo "Update your config.properties:"
            echo "  db.username=$ROOT_USER"
            echo "  db.password=$ROOT_PASS"
        fi
    else
        echo "❌ Failed to connect. Please check your password."
        exit 1
    fi
fi

echo ""
echo "==========================================="
echo "✅ MySQL user setup complete!"
echo ""

