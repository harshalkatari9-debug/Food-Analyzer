-- Food Label Analyzer Database Schema
-- MySQL 8.0+

-- Create database
CREATE DATABASE IF NOT EXISTS food_analyzer 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE food_analyzer;

-- Drop existing tables if they exist (for fresh setup)
DROP TABLE IF EXISTS analyses;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS app_config;

-- ============================================================
-- Table: analyses
-- Stores each food label analysis event
-- ============================================================
CREATE TABLE analyses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    input_type ENUM('image','text','paste') NOT NULL,
    product_name VARCHAR(255) COMMENT 'Parsed or user-provided product name',
    raw_input TEXT COMMENT 'Raw OCR text or typed ingredient list',
    normalized_ingredients JSON COMMENT 'Array of cleaned ingredient strings',
    classified_ingredients JSON COMMENT 'Array of {name,category,explanation,confidence,source}',
    harmful_count INT NOT NULL DEFAULT 0,
    moderate_count INT NOT NULL DEFAULT 0,
    safe_count INT NOT NULL DEFAULT 0,
    total_count INT NOT NULL DEFAULT 0,
    health_score DECIMAL(5,2) NOT NULL,
    verdict ENUM('harmful','moderately_harmful','safe') NOT NULL,
    gemini_response LONGTEXT COMMENT 'Raw Gemini API response for audit',
    image_path VARCHAR(1024) COMMENT 'Path to saved image file',
    user_note VARCHAR(1024),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_timestamp (timestamp),
    INDEX idx_verdict (verdict),
    INDEX idx_health_score (health_score),
    INDEX idx_product_name (product_name),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table: ingredients
-- Canonical ingredient mapping maintained by app/admin
-- ============================================================
CREATE TABLE ingredients (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    canonical_name VARCHAR(255) NOT NULL UNIQUE,
    synonyms JSON COMMENT 'Array of alternative names: ["sugar","sucrose","glucose"]',
    risk_level ENUM('harmful','moderate','safe','unknown') DEFAULT 'unknown',
    category VARCHAR(100) COMMENT 'Ingredient category (preservative, sweetener, etc)',
    notes TEXT COMMENT 'Detailed notes and references',
    scientific_name VARCHAR(255) COMMENT 'Scientific/chemical name',
    common_uses TEXT COMMENT 'Common uses in food products',
    health_effects TEXT COMMENT 'Known health effects',
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_risk_level (risk_level),
    INDEX idx_category (category),
    INDEX idx_is_active (is_active),
    FULLTEXT idx_canonical_name (canonical_name),
    FULLTEXT idx_notes (notes)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Table: app_config
-- Application configuration storage
-- ============================================================
CREATE TABLE app_config (
    id INT AUTO_INCREMENT PRIMARY KEY,
    config_key VARCHAR(100) NOT NULL UNIQUE,
    config_value TEXT NOT NULL,
    data_type ENUM('string','number','boolean','json') DEFAULT 'string',
    description VARCHAR(255),
    is_user_editable BOOLEAN DEFAULT TRUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Insert default configuration values
-- ============================================================
INSERT INTO app_config (config_key, config_value, data_type, description, is_user_editable) VALUES
    ('harmful_weight', '1.5', 'number', 'Weight multiplier for harmful ingredients in score calculation', TRUE),
    ('moderate_weight', '0.75', 'number', 'Weight multiplier for moderate ingredients', TRUE),
    ('safe_threshold', '80', 'number', 'Minimum score for safe verdict (0-100)', TRUE),
    ('moderate_threshold', '50', 'number', 'Minimum score for moderately harmful verdict (0-100)', TRUE),
    ('db_version', '1.0', 'string', 'Database schema version', FALSE),
    ('app_version', '1.0.0', 'string', 'Application version', FALSE),
    ('enable_gemini', 'true', 'boolean', 'Enable Gemini API integration', TRUE),
    ('enable_local_fallback', 'true', 'boolean', 'Enable local ingredient matching fallback', TRUE),
    ('max_history_records', '1000', 'number', 'Maximum number of history records to keep', TRUE),
    ('auto_delete_old_records', 'false', 'boolean', 'Automatically delete old records', TRUE),
    ('ocr_enabled', 'false', 'boolean', 'Enable OCR for image processing', TRUE);

-- ============================================================
-- Views for easier querying
-- ============================================================

-- View: Recent analyses
CREATE OR REPLACE VIEW recent_analyses AS
SELECT 
    id,
    timestamp,
    product_name,
    health_score,
    verdict,
    total_count,
    harmful_count,
    moderate_count,
    safe_count
FROM analyses
ORDER BY timestamp DESC
LIMIT 100;

-- View: Ingredient statistics
CREATE OR REPLACE VIEW ingredient_stats AS
SELECT 
    risk_level,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM ingredients WHERE is_active = TRUE), 2) as percentage
FROM ingredients
WHERE is_active = TRUE
GROUP BY risk_level;

-- ============================================================
-- Database information
-- ============================================================
SELECT 'Database schema created successfully!' as message,
       VERSION() as mysql_version,
       DATABASE() as current_database,
       NOW() as created_at;

