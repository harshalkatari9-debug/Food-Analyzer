package com.foodanalyzer.db.dao;

import com.foodanalyzer.db.DBManager;
import com.foodanalyzer.model.*;
import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for analysis records
 */
public class AnalysisDAO {
    private final DBManager dbManager;
    private final Gson gson;
    
    public AnalysisDAO() {
        this.dbManager = DBManager.getInstance();
        this.gson = new Gson();
    }
    
    /**
     * Save analysis to database
     */
    public Long save(Analysis analysis) {
        String sql = "INSERT INTO analyses (timestamp, input_type, product_name, raw_input, " +
                    "normalized_ingredients, classified_ingredients, harmful_count, moderate_count, " +
                    "safe_count, total_count, health_score, verdict, gemini_response, image_path, user_note) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setTimestamp(1, Timestamp.valueOf(analysis.getTimestamp()));
            ps.setString(2, analysis.getInputType().getValue());
            ps.setString(3, analysis.getProductName());
            ps.setString(4, analysis.getRawInput());
            ps.setString(5, gson.toJson(analysis.getNormalizedIngredients()));
            ps.setString(6, gson.toJson(analysis.getClassifiedIngredients()));
            ps.setInt(7, analysis.getHarmfulCount());
            ps.setInt(8, analysis.getModerateCount());
            ps.setInt(9, analysis.getSafeCount());
            ps.setInt(10, analysis.getTotalCount());
            ps.setBigDecimal(11, analysis.getHealthScore());
            ps.setString(12, analysis.getVerdict().getValue());
            ps.setString(13, analysis.getGeminiResponse());
            ps.setString(14, analysis.getImagePath());
            ps.setString(15, analysis.getUserNote());
            
            int affectedRows = ps.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        Long id = generatedKeys.getLong(1);
                        analysis.setId(id);
                        return id;
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Error saving analysis: " + e.getMessage());
            e.printStackTrace();
        }
        
        return null;
    }
    
    /**
     * Find analysis by ID
     */
    public Analysis findById(Long id) {
        String sql = "SELECT * FROM analyses WHERE id = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setLong(1, id);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAnalysis(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding analysis by ID: " + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * Get all analyses (most recent first)
     */
    public List<Analysis> findAll(int limit) {
        List<Analysis> analyses = new ArrayList<>();
        String sql = "SELECT * FROM analyses ORDER BY timestamp DESC LIMIT ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, limit);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    analyses.add(mapResultSetToAnalysis(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding all analyses: " + e.getMessage());
        }
        
        return analyses;
    }
    
    /**
     * Get recent analyses
     */
    public List<Analysis> findRecent(int days, int limit) {
        List<Analysis> analyses = new ArrayList<>();
        String sql = "SELECT * FROM analyses WHERE timestamp >= DATE_SUB(NOW(), INTERVAL ? DAY) " +
                    "ORDER BY timestamp DESC LIMIT ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setInt(1, days);
            ps.setInt(2, limit);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    analyses.add(mapResultSetToAnalysis(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding recent analyses: " + e.getMessage());
        }
        
        return analyses;
    }
    
    /**
     * Search analyses by product name
     */
    public List<Analysis> searchByProductName(String searchTerm, int limit) {
        List<Analysis> analyses = new ArrayList<>();
        String sql = "SELECT * FROM analyses WHERE product_name LIKE ? " +
                    "ORDER BY timestamp DESC LIMIT ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, "%" + searchTerm + "%");
            ps.setInt(2, limit);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    analyses.add(mapResultSetToAnalysis(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error searching analyses: " + e.getMessage());
        }
        
        return analyses;
    }
    
    /**
     * Get analyses by verdict
     */
    public List<Analysis> findByVerdict(Verdict verdict, int limit) {
        List<Analysis> analyses = new ArrayList<>();
        String sql = "SELECT * FROM analyses WHERE verdict = ? ORDER BY timestamp DESC LIMIT ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, verdict.getValue());
            ps.setInt(2, limit);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    analyses.add(mapResultSetToAnalysis(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding analyses by verdict: " + e.getMessage());
        }
        
        return analyses;
    }
    
    /**
     * Update analysis
     */
    public boolean update(Analysis analysis) {
        String sql = "UPDATE analyses SET product_name = ?, user_note = ? WHERE id = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, analysis.getProductName());
            ps.setString(2, analysis.getUserNote());
            ps.setLong(3, analysis.getId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error updating analysis: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Delete analysis
     */
    public boolean delete(Long id) {
        String sql = "DELETE FROM analyses WHERE id = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting analysis: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Get total count of analyses
     */
    public int getTotalCount() {
        String sql = "SELECT COUNT(*) FROM analyses";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error getting total count: " + e.getMessage());
        }
        
        return 0;
    }
    
    /**
     * Map ResultSet to Analysis object
     */
    private Analysis mapResultSetToAnalysis(ResultSet rs) throws SQLException {
        Analysis analysis = new Analysis();
        
        analysis.setId(rs.getLong("id"));
        
        Timestamp timestamp = rs.getTimestamp("timestamp");
        if (timestamp != null) {
            analysis.setTimestamp(timestamp.toLocalDateTime());
        }
        
        analysis.setInputType(InputType.fromString(rs.getString("input_type")));
        analysis.setProductName(rs.getString("product_name"));
        analysis.setRawInput(rs.getString("raw_input"));
        
        // Parse JSON fields
        String normalizedJson = rs.getString("normalized_ingredients");
        if (normalizedJson != null) {
            List<String> normalized = gson.fromJson(normalizedJson, 
                new TypeToken<List<String>>(){}.getType());
            analysis.setNormalizedIngredients(normalized);
        }
        
        String classifiedJson = rs.getString("classified_ingredients");
        if (classifiedJson != null) {
            List<IngredientClassification> classified = gson.fromJson(classifiedJson,
                new TypeToken<List<IngredientClassification>>(){}.getType());
            analysis.setClassifiedIngredients(classified);
        }
        
        analysis.setHarmfulCount(rs.getInt("harmful_count"));
        analysis.setModerateCount(rs.getInt("moderate_count"));
        analysis.setSafeCount(rs.getInt("safe_count"));
        analysis.setTotalCount(rs.getInt("total_count"));
        analysis.setHealthScore(rs.getBigDecimal("health_score"));
        analysis.setVerdict(Verdict.fromString(rs.getString("verdict")));
        analysis.setGeminiResponse(rs.getString("gemini_response"));
        analysis.setImagePath(rs.getString("image_path"));
        analysis.setUserNote(rs.getString("user_note"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        if (createdAt != null) {
            analysis.setCreatedAt(createdAt.toLocalDateTime());
        }
        
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) {
            analysis.setUpdatedAt(updatedAt.toLocalDateTime());
        }
        
        return analysis;
    }
}

