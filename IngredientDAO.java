package com.foodanalyzer.db.dao;

import com.foodanalyzer.db.DBManager;
import com.foodanalyzer.model.Ingredient;
import com.foodanalyzer.model.RiskLevel;
import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for ingredients
 */
public class IngredientDAO {
    private final DBManager dbManager;
    private final Gson gson;
    
    public IngredientDAO() {
        this.dbManager = DBManager.getInstance();
        this.gson = new Gson();
    }
    
    /**
     * Find ingredient by canonical name
     */
    public Ingredient findByName(String name) {
        String sql = "SELECT * FROM ingredients WHERE canonical_name = ? AND is_active = TRUE LIMIT 1";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, name.toLowerCase().trim());
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToIngredient(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding ingredient by name: " + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * Find ingredient by synonym
     */
    public Ingredient findBySynonym(String synonym) {
        String sql = "SELECT * FROM ingredients WHERE is_active = TRUE";
        String normalizedSynonym = synonym.toLowerCase().trim();
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                String synonymsJson = rs.getString("synonyms");
                if (synonymsJson != null) {
                    List<String> synonyms = gson.fromJson(synonymsJson, 
                        new TypeToken<List<String>>(){}.getType());
                    
                    if (synonyms != null) {
                        for (String syn : synonyms) {
                            if (syn.equalsIgnoreCase(normalizedSynonym)) {
                                return mapResultSetToIngredient(rs);
                            }
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding ingredient by synonym: " + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * Get all active ingredients
     */
    public List<Ingredient> findAll() {
        List<Ingredient> ingredients = new ArrayList<>();
        String sql = "SELECT * FROM ingredients WHERE is_active = TRUE ORDER BY canonical_name";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                ingredients.add(mapResultSetToIngredient(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error finding all ingredients: " + e.getMessage());
        }
        
        return ingredients;
    }
    
    /**
     * Get ingredients by risk level
     */
    public List<Ingredient> findByRiskLevel(RiskLevel riskLevel) {
        List<Ingredient> ingredients = new ArrayList<>();
        String sql = "SELECT * FROM ingredients WHERE risk_level = ? AND is_active = TRUE ORDER BY canonical_name";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, riskLevel.getValue());
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ingredients.add(mapResultSetToIngredient(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error finding ingredients by risk level: " + e.getMessage());
        }
        
        return ingredients;
    }
    
    /**
     * Insert new ingredient
     */
    public Long insert(Ingredient ingredient) {
        String sql = "INSERT INTO ingredients (canonical_name, synonyms, risk_level, category, notes, " +
                    "scientific_name, common_uses, health_effects) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, ingredient.getCanonicalName());
            ps.setString(2, gson.toJson(ingredient.getSynonyms()));
            ps.setString(3, ingredient.getRiskLevel().getValue());
            ps.setString(4, ingredient.getCategory());
            ps.setString(5, ingredient.getNotes());
            ps.setString(6, ingredient.getScientificName());
            ps.setString(7, ingredient.getCommonUses());
            ps.setString(8, ingredient.getHealthEffects());
            
            int affectedRows = ps.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        return generatedKeys.getLong(1);
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Error inserting ingredient: " + e.getMessage());
        }
        
        return null;
    }
    
    /**
     * Update existing ingredient
     */
    public boolean update(Ingredient ingredient) {
        String sql = "UPDATE ingredients SET canonical_name = ?, synonyms = ?, risk_level = ?, " +
                    "category = ?, notes = ?, scientific_name = ?, common_uses = ?, health_effects = ? " +
                    "WHERE id = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setString(1, ingredient.getCanonicalName());
            ps.setString(2, gson.toJson(ingredient.getSynonyms()));
            ps.setString(3, ingredient.getRiskLevel().getValue());
            ps.setString(4, ingredient.getCategory());
            ps.setString(5, ingredient.getNotes());
            ps.setString(6, ingredient.getScientificName());
            ps.setString(7, ingredient.getCommonUses());
            ps.setString(8, ingredient.getHealthEffects());
            ps.setLong(9, ingredient.getId());
            
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error updating ingredient: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Deactivate ingredient (soft delete)
     */
    public boolean deactivate(Long id) {
        String sql = "UPDATE ingredients SET is_active = FALSE WHERE id = ?";
        
        try (Connection conn = dbManager.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            
            ps.setLong(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Error deactivating ingredient: " + e.getMessage());
        }
        
        return false;
    }
    
    /**
     * Map ResultSet to Ingredient object
     */
    private Ingredient mapResultSetToIngredient(ResultSet rs) throws SQLException {
        Ingredient ingredient = new Ingredient();
        
        ingredient.setId(rs.getLong("id"));
        ingredient.setCanonicalName(rs.getString("canonical_name"));
        
        String synonymsJson = rs.getString("synonyms");
        if (synonymsJson != null) {
            List<String> synonyms = gson.fromJson(synonymsJson, new TypeToken<List<String>>(){}.getType());
            ingredient.setSynonyms(synonyms);
        }
        
        ingredient.setRiskLevel(RiskLevel.fromString(rs.getString("risk_level")));
        ingredient.setCategory(rs.getString("category"));
        ingredient.setNotes(rs.getString("notes"));
        ingredient.setScientificName(rs.getString("scientific_name"));
        ingredient.setCommonUses(rs.getString("common_uses"));
        ingredient.setHealthEffects(rs.getString("health_effects"));
        ingredient.setActive(rs.getBoolean("is_active"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        if (createdAt != null) {
            ingredient.setCreatedAt(createdAt.toLocalDateTime());
        }
        
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) {
            ingredient.setUpdatedAt(updatedAt.toLocalDateTime());
        }
        
        return ingredient;
    }
}

