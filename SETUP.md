# 🗄️ Database Setup Guide

## Prerequisites

- **MySQL 8.0+** installed and running
- MySQL root access or a user with database creation privileges

## Quick Setup (Recommended)

### Option 1: Using MySQL Command Line

```bash
# 1. Login to MySQL
mysql -u root -p

# 2. Run the schema script
source database/schema.sql

# 3. Run the seed data script
source database/seed_ingredients.sql

# 4. Exit MySQL
exit
```

### Option 2: Using MySQL Workbench

1. Open MySQL Workbench
2. Connect to your MySQL server
3. Open `database/schema.sql`
4. Execute the script (⚡ Execute button)
5. Open `database/seed_ingredients.sql`
6. Execute the script

### Option 3: Using setup script (macOS/Linux)

```bash
chmod +x database/setup.sh
./database/setup.sh
```

## Manual Setup Steps

### Step 1: Create Database

```sql
CREATE DATABASE IF NOT EXISTS food_analyzer 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE food_analyzer;
```

### Step 2: Create Tables

Run the `schema.sql` file or copy-paste the SQL commands.

**Tables created:**
- `analyses` - Stores food label analysis records
- `ingredients` - Canonical ingredient database
- `app_config` - Application configuration

### Step 3: Load Seed Data

Run the `seed_ingredients.sql` file to populate the ingredient database with:
- **12 Harmful ingredients** (e.g., Sodium Nitrite, Artificial Colors, MSG)
- **13 Moderate ingredients** (e.g., Sugar, Salt, Carrageenan)
- **15 Safe ingredients** (e.g., Water, Citric Acid, Olive Oil)

**Total: 40 ingredients** with detailed health information

## Configuration

### Update `config.properties`

The application will create `config.properties` automatically with default values:

```properties
# Database Configuration
db.host=localhost
db.port=3306
db.name=food_analyzer
db.username=root
db.password=YOUR_PASSWORD_HERE

# Connection Pool
db.pool.maximumPoolSize=10
db.pool.connectionTimeout=30000

# Score Calculation
score.harmful.weight=1.5
score.moderate.weight=0.75
score.safe.threshold=80
score.moderate.threshold=50
```

**Important:** Update `db.password` with your MySQL password!

## Verification

### Test Connection

```sql
-- Check if database exists
SHOW DATABASES LIKE 'food_analyzer';

-- Check tables
USE food_analyzer;
SHOW TABLES;

-- Verify seed data
SELECT risk_level, COUNT(*) as count 
FROM ingredients 
WHERE is_active = TRUE 
GROUP BY risk_level;
```

**Expected output:**
```
+------------+-------+
| risk_level | count |
+------------+-------+
| harmful    |    12 |
| moderate   |    13 |
| safe       |    15 |
+------------+-------+
```

### Test from Application

1. Run the application
2. Go to Settings
3. Click "Test Connection"
4. Should see ✅ success message

## Database Schema

### `analyses` Table

| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT | Primary key (auto-increment) |
| timestamp | DATETIME | Analysis timestamp |
| input_type | ENUM | image/text/paste |
| product_name | VARCHAR(255) | Product name |
| raw_input | TEXT | Raw ingredient text |
| normalized_ingredients | JSON | Cleaned ingredient list |
| classified_ingredients | JSON | Analysis results |
| harmful_count | INT | Count of harmful ingredients |
| moderate_count | INT | Count of moderate ingredients |
| safe_count | INT | Count of safe ingredients |
| total_count | INT | Total ingredient count |
| health_score | DECIMAL(5,2) | Calculated score (0-100) |
| verdict | ENUM | harmful/moderately_harmful/safe |
| gemini_response | LONGTEXT | Raw API response |
| image_path | VARCHAR(1024) | Path to saved image |
| user_note | VARCHAR(1024) | User notes |

### `ingredients` Table

| Column | Type | Description |
|--------|------|-------------|
| id | BIGINT | Primary key (auto-increment) |
| canonical_name | VARCHAR(255) | Standard ingredient name |
| synonyms | JSON | Alternative names array |
| risk_level | ENUM | harmful/moderate/safe/unknown |
| category | VARCHAR(100) | Type (preservative, sweetener, etc) |
| notes | TEXT | General notes |
| scientific_name | VARCHAR(255) | Chemical/scientific name |
| common_uses | TEXT | Where it's commonly found |
| health_effects | TEXT | Known health impacts |
| is_active | BOOLEAN | Active status |

### `app_config` Table

| Column | Type | Description |
|--------|------|-------------|
| id | INT | Primary key (auto-increment) |
| config_key | VARCHAR(100) | Configuration key (unique) |
| config_value | TEXT | Configuration value |
| data_type | ENUM | string/number/boolean/json |
| description | VARCHAR(255) | Config description |
| is_user_editable | BOOLEAN | Can user edit? |

## Troubleshooting

### Connection Issues

**Problem:** Can't connect to database

**Solutions:**
1. Verify MySQL is running: `mysql -u root -p`
2. Check port: MySQL default is 3306
3. Verify credentials in `config.properties`
4. Check firewall settings

### Permission Issues

**Problem:** Access denied

**Solutions:**
```sql
-- Grant permissions
GRANT ALL PRIVILEGES ON food_analyzer.* TO 'your_user'@'localhost';
FLUSH PRIVILEGES;
```

### Character Encoding Issues

**Problem:** Special characters not displaying correctly

**Solution:**
```sql
-- Verify database charset
SHOW CREATE DATABASE food_analyzer;

-- Should show: CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
```

## Advanced Configuration

### Create Dedicated Database User

```sql
-- Create user
CREATE USER 'foodapp'@'localhost' IDENTIFIED BY 'secure_password';

-- Grant permissions
GRANT ALL PRIVILEGES ON food_analyzer.* TO 'foodapp'@'localhost';
FLUSH PRIVILEGES;

-- Update config.properties
db.username=foodapp
db.password=secure_password
```

### Backup Database

```bash
# Export database
mysqldump -u root -p food_analyzer > backup_food_analyzer.sql

# Restore database
mysql -u root -p food_analyzer < backup_food_analyzer.sql
```

### Reset Database

```bash
# Drop and recreate
mysql -u root -p -e "DROP DATABASE IF EXISTS food_analyzer;"
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed_ingredients.sql
```

## Next Steps

1. ✅ Database setup complete
2. ✅ Configuration updated
3. ✅ Connection tested
4. 🚀 Run the application: `./run.sh` or `mvn exec:java`

---

**Database Status:** ✅ Ready for Phase 2 Backend Integration!

