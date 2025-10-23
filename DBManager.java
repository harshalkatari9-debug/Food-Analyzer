package com.foodanalyzer.db;

import com.foodanalyzer.util.Config;
import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;

/**
 * Database manager with HikariCP connection pooling
 */
public class DBManager {
    private static DBManager instance;
    private HikariDataSource dataSource;
    private Config config;
    
    private DBManager() {
        config = Config.getInstance();
        initializeDataSource();
    }
    
    public static synchronized DBManager getInstance() {
        if (instance == null) {
            instance = new DBManager();
        }
        return instance;
    }
    
    /**
     * Initialize HikariCP data source
     */
    private void initializeDataSource() {
        try {
            HikariConfig hikariConfig = new HikariConfig();
            
            // JDBC settings
            hikariConfig.setJdbcUrl(config.getJdbcUrl());
            hikariConfig.setUsername(config.getDbUsername());
            hikariConfig.setPassword(config.getDbPassword());
            
            // Pool configuration
            hikariConfig.setMaximumPoolSize(config.getInt("db.pool.maximumPoolSize", 10));
            hikariConfig.setConnectionTimeout(config.getInt("db.pool.connectionTimeout", 30000));
            hikariConfig.setIdleTimeout(config.getInt("db.pool.idleTimeout", 600000));
            hikariConfig.setMaxLifetime(config.getInt("db.pool.maxLifetime", 1800000));

            // Additional settings
            hikariConfig.setPoolName("FoodAnalyzerPool");
            hikariConfig.addDataSourceProperty("cachePrepStmts", "true");
            hikariConfig.addDataSourceProperty("prepStmtCacheSize", "250");
            hikariConfig.addDataSourceProperty("prepStmtCacheSqlLimit", "2048");
            hikariConfig.addDataSourceProperty("useServerPrepStmts", "true");
            
            dataSource = new HikariDataSource(hikariConfig);
            
            // Test connection
            try (Connection conn = getConnection()) {
                System.out.println("✓ Database connection established successfully");
                System.out.println("  JDBC URL: " + config.getJdbcUrl());
            }
            
        } catch (Exception e) {
            System.err.println("✗ Failed to initialize database connection");
            System.err.println("  Error: " + e.getMessage());
            System.err.println("  Please check your database configuration in config.properties");
            // Don't throw exception, allow app to start but show connection error in UI
        }
    }
    
    /**
     * Get connection from pool
     */
    public Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("DataSource not initialized");
        }
        return dataSource.getConnection();
    }
    
    /**
     * Get data source
     */
    public DataSource getDataSource() {
        return dataSource;
    }
    
    /**
     * Test database connection
     */
    public boolean testConnection() {
        try (Connection conn = getConnection()) {
            return conn != null && !conn.isClosed();
        } catch (SQLException e) {
            System.err.println("Connection test failed: " + e.getMessage());
            return false;
        }
    }
    
    /**
     * Close data source
     */
    public void close() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            System.out.println("✓ Database connection pool closed");
        }
    }
    
    /**
     * Get connection pool statistics
     */
    public String getPoolStats() {
        if (dataSource == null) {
            return "DataSource not initialized";
        }
        
        return String.format(
            "Pool Stats: Active=%d, Idle=%d, Total=%d, Waiting=%d",
            dataSource.getHikariPoolMXBean().getActiveConnections(),
            dataSource.getHikariPoolMXBean().getIdleConnections(),
            dataSource.getHikariPoolMXBean().getTotalConnections(),
            dataSource.getHikariPoolMXBean().getThreadsAwaitingConnection()
        );
    }
}

