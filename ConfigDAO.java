package com.foodanalyzer.db.dao;

import com.foodanalyzer.db.DBManager;

import java.sql.*;
import java.util.HashMap;
import java.util.Map;

/**
 * Data Access Object for application configuration
 */
public class ConfigDAO {
    private final DBManager dbManager;
    
    public ConfigDAO() {
        this.dbManager = DBManager.getInstance();
    }
    
    /**
     * Get configuration value
     */
    public String getValue(String key, String defaultValue) {
        String sql = "SELECT config_value FROM app_config WHERE config_key = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, key);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("config_value");
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting config value: " + e.getMessage());
        }
        
        return defaultValue;
    }
    
    /**
     * Set configuration value
     */
    public boolean setValue(String key, String value) {
        String sql = "INSERT INTO app_config (config_key, config_value) VALUES (?, ?) " +
                    "ON DUPLICATE KEY UPDATE config_value = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, key);
            ps.setString(2, value);
            ps.setString(3, value);
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error setting config value: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Get all configuration values
     */
    public Map<String, String> getAll() {
        Map<String, String> config = new HashMap<>();
        String sql = "SELECT config_key, config_value FROM app_config";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                config.put(rs.getString("config_key"), rs.getString("config_value"));
            }
        } catch (SQLException e) {
            System.err.println("Error getting all config: " + e.getMessage());
        }
        
        return config;
    }
    
    /**
     * Get double value
     */
    public double getDouble(String key, double defaultValue) {
        try {
            String value = getValue(key, String.valueOf(defaultValue));
            return Double.parseDouble(value);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
    
    /**
     * Get integer value
     */
    public int getInt(String key, int defaultValue) {
        try {
            String value = getValue(key, String.valueOf(defaultValue));
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
    
    /**
     * Get boolean value
     */
    public boolean getBoolean(String key, boolean defaultValue) {
        String value = getValue(key, String.valueOf(defaultValue));
        return Boolean.parseBoolean(value);
    }
}

