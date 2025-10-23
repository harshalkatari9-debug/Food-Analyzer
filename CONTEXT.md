# Food Label Analyzer — Technical Specification

> **A Java Swing desktop application for analyzing food ingredients using AI-powered classification**

[![Java](https://img.shields.io/badge/Java-17+-orange.svg)](https://www.oracle.com/java/)
[![Database](https://img.shields.io/badge/Database-MySQL-blue.svg)](https://www.mysql.com/)
[![AI](https://img.shields.io/badge/AI-Gemini%20API-green.svg)](https://ai.google.dev/)

---

## 📋 Table of Contents

- [Executive Summary](#executive-summary)
- [Goals & Scope](#goals--scope)
- [Technology Stack](#technology-stack)
- [Architecture Overview](#architecture-overview)
- [User Flows](#user-flows)
- [Database Schema](#database-schema)
- [API Integration](#api-integration)
- [Health Score Algorithm](#health-score-algorithm)
- [UI/UX Guidelines](#uiux-guidelines)
- [Security & Privacy](#security--privacy)
- [Implementation Plan](#implementation-plan)
- [Package Structure](#package-structure)
- [Configuration & Deployment](#configuration--deployment)

---

## Executive Summary

The **Food Label Analyzer** is a desktop application that empowers users to make informed dietary choices by analyzing packaged food ingredients. The app classifies ingredients as **harmful**, **moderately harmful**, or **safe**, and computes an overall **health score** for each product.

### Key Features

- 📸 **Image-based analysis** — Upload photos of food labels for automatic OCR extraction
- ⌨️ **Manual input** — Type or paste ingredient lists directly
- 🤖 **AI-powered classification** — Leverages Gemini API for intelligent ingredient analysis
- 💾 **Persistent history** — MySQL database stores all analyses for future reference
- 📊 **Health scoring** — Configurable algorithm produces actionable health scores
- 🔧 **Customizable mappings** — Maintain and improve ingredient risk classifications

---

## Goals & Scope

### ✅ Goals (v1.0)

| Goal | Description |
|------|-------------|
| **Simple UI** | Clean Swing interface with intuitive Analyze/History workflow |
| **Robust Parsing** | Handle image OCR and manual text input with high accuracy |
| **AI Classification** | Use Gemini API for ingredient risk assessment with explanations |
| **Data Persistence** | Store analyses in MySQL with full audit trail |
| **Editable Mappings** | Allow users to refine ingredient risk database over time |

### ❌ Non-Goals (Out of Scope)

- Multi-user authentication or cloud accounts
- Regulatory compliance automation beyond basic risk labeling
- Machine learning model training (we rely on Gemini + curated lists)
- Mobile applications (desktop-only for v1)

---

## Technology Stack

### Core Technologies

```yaml
Language: Java 17+
UI Framework: Java Swing
Database: MySQL 8.0+
AI/NLP: Google Gemini API
```

### Dependencies

| Library | Purpose | Required |
|---------|---------|----------|
| **MySQL Connector/J** | JDBC driver | ✅ Yes |
| **Gson** / **Jackson** | JSON parsing | ✅ Yes |
| **HttpClient** | HTTP communication (`java.net.http` or OkHttp) | ✅ Yes |
| **HikariCP** | Connection pooling | ⭐ Recommended |
| **Tesseract (Tess4J)** | OCR processing | ⭐ Recommended |
| **SLF4J + Logback** | Logging | ⭐ Recommended |

### Build Tool

Use **Maven** or **Gradle** for dependency management.

<details>
<summary>Example Maven Dependencies</summary>

```xml
<dependencies>
    <!-- MySQL JDBC Driver -->
    <dependency>
        <groupId>mysql</groupId>
        <artifactId>mysql-connector-java</artifactId>
        <version>8.0.33</version>
    </dependency>
    
    <!-- JSON Processing -->
    <dependency>
        <groupId>com.google.code.gson</groupId>
        <artifactId>gson</artifactId>
        <version>2.10.1</version>
    </dependency>
    
    <!-- Connection Pooling -->
    <dependency>
        <groupId>com.zaxxer</groupId>
        <artifactId>HikariCP</artifactId>
        <version>5.0.1</version>
    </dependency>
    
    <!-- OCR (Optional) -->
    <dependency>
        <groupId>net.sourceforge.tess4j</groupId>
        <artifactId>tess4j</artifactId>
        <version>5.7.0</version>
    </dependency>
</dependencies>
```

</details>

---

## Architecture Overview

### Component Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                        Swing UI Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ LandingPanel │  │ AnalyzePanel │  │ HistoryPanel │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└────────────┬────────────────┬────────────────┬──────────────┘
             │                │                │
┌────────────▼────────────────▼────────────────▼──────────────┐
│                     Service Layer                            │
│  ┌──────────────┐  ┌─────────────┐  ┌──────────────┐       │
│  │ImageProcessor│  │GeminiClient │  │IngredientAna-│       │
│  │   (OCR)      │  │  (AI API)   │  │    lyzer     │       │
│  └──────────────┘  └─────────────┘  └──────────────┘       │
│  ┌──────────────┐                                            │
│  │ScoreCalcula- │                                            │
│  │    tor       │                                            │
│  └──────────────┘                                            │
└────────────┬─────────────────────────────────────────────────┘
             │
┌────────────▼─────────────────────────────────────────────────┐
│                  Data Access Layer (DAO)                      │
│  ┌──────────────┐  ┌─────────────┐  ┌──────────────┐       │
│  │  DBManager   │  │ AnalysisDAO │  │IngredientDAO │       │
│  └──────────────┘  └─────────────┘  └──────────────┘       │
└────────────┬─────────────────────────────────────────────────┘
             │
┌────────────▼─────────────────────────────────────────────────┐
│                     MySQL Database                            │
│    analyses  |  ingredients  |  app_config                   │
└───────────────────────────────────────────────────────────────┘
```

### Threading Model

- **Main Thread**: Swing UI rendering and event handling
- **SwingWorker Threads**: Background processing for:
  - OCR image processing
  - Gemini API calls
  - Database operations (heavy queries)
  - Health score calculations

> ⚠️ **Important**: All heavy operations must run on background threads to maintain UI responsiveness.

---

## User Flows

### 1️⃣ Landing Screen

**Components**: App title, description, primary actions

```
┌─────────────────────────────────────────┐
│      🍎 Food Label Analyzer             │
│                                         │
│  Make informed choices about your food  │
│                                         │
│     ┌──────────┐    ┌──────────┐       │
│     │ ANALYZE  │    │ HISTORY  │       │
│     └──────────┘    └──────────┘       │
│                                         │
│     ⚙️ Settings    ℹ️ About            │
└─────────────────────────────────────────┘
```

**Actions**:
- **Analyze** → Navigate to analysis workflow
- **History** → View past analyses
- **Settings** → Configure DB, API keys, score thresholds
- **About** → App information and version

---

### 2️⃣ Analyze Workflow

#### Step 1: Input Selection

User chooses one of three input methods:

| Method | Description | UI Component |
|--------|-------------|--------------|
| 📸 **Upload Image** | Select JPEG/PNG from filesystem | `JFileChooser` |
| ⌨️ **Type Ingredients** | Manual text entry | `JTextArea` |
| 📋 **Paste Text** | Copy-paste from clipboard | `JTextArea` with paste button |

#### Step 2: Analysis Process

```mermaid
graph TD
    A[User clicks 'Start Analysis'] --> B{Input Type?}
    B -->|Image| C[Run OCR via ImageProcessor]
    B -->|Text| D[Use text directly]
    C --> E[Normalize & clean text]
    D --> E
    E --> F[Extract ingredients list]
    F --> G[Send to Gemini API]
    G --> H[Parse JSON response]
    H --> I[Cross-check with local DB]
    I --> J[Calculate health score]
    J --> K[Save to MySQL]
    K --> L[Display results]
```

#### Step 3: Results Display

```
┌─────────────────────────────────────────────────────────┐
│  Product: Organic Fruit Snack          Score: 62/100   │
│  Verdict: MODERATELY HARMFUL          [■■■■□□□□□□]     │
├─────────────────────────────────────────────────────────┤
│  Ingredients Analysis (12 total)                        │
│  ┌───────────────┬──────────┬────────┬──────────────┐  │
│  │ Name          │ Category │ Conf.  │ Source       │  │
│  ├───────────────┼──────────┼────────┼──────────────┤  │
│  │ Water         │ Safe     │ 95%    │ Local        │  │
│  │ Sugar         │ Moderate │ 88%    │ Gemini       │  │
│  │ Sodium Nitrite│ Harmful  │ 97%    │ Gemini       │  │
│  │ ...           │ ...      │ ...    │ ...          │  │
│  └───────────────┴──────────┴────────┴──────────────┘  │
│                                                         │
│  [Export CSV] [Export JSON] [Analyze Another] [Back]   │
└─────────────────────────────────────────────────────────┘
```

**Features**:
- Sortable/filterable ingredient table
- Hover tooltips showing detailed explanations
- Visual health score gauge
- Export functionality

---

### 3️⃣ History View

Display past analyses in a sortable table:

| Date/Time | Product Name | Score | Verdict | Actions |
|-----------|--------------|-------|---------|---------|
| 2025-10-08 14:30 | Organic Snack | 62 | Moderate | 👁️ 🗑️ |
| 2025-10-07 09:15 | Protein Bar | 45 | Harmful | 👁️ 🗑️ |
| 2025-10-06 18:45 | Fruit Juice | 78 | Safe | 👁️ 🗑️ |

**Features**:
- Click row to view full analysis details
- Delete old records
- Export selected records
- Search and date-range filtering

---

## Database Schema

### Table: `analyses`

Primary table storing each analysis event.

```sql
CREATE TABLE analyses (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  input_type ENUM('image','text','name') NOT NULL,
  product_name VARCHAR(255) COMMENT 'Parsed or user-provided product name',
  raw_input TEXT COMMENT 'Raw OCR text or typed input',
  normalized_ingredients JSON COMMENT 'Array of cleaned ingredient strings',
  classified_ingredients JSON COMMENT 'Array of {name,category,explanation,confidence}',
  harmful_count INT NOT NULL DEFAULT 0,
  moderate_count INT NOT NULL DEFAULT 0,
  total_count INT NOT NULL DEFAULT 0,
  health_score DECIMAL(5,2) NOT NULL,
  verdict ENUM('harmful','moderately_harmful','safe') NOT NULL,
  gemini_response LONGTEXT COMMENT 'Raw API response for audit',
  image_path VARCHAR(1024) COMMENT 'Path to saved image file',
  user_note VARCHAR(1024),
  
  INDEX idx_timestamp (timestamp),
  INDEX idx_verdict (verdict),
  INDEX idx_health_score (health_score)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Table: `ingredients`

Canonical ingredient mapping maintained by app/admin.

```sql
CREATE TABLE ingredients (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  canonical_name VARCHAR(255) NOT NULL UNIQUE,
  synonyms JSON COMMENT 'Array of alternative names: ["sugar","sucrose","glucose"]',
  risk_level ENUM('harmful','moderate','safe','unknown') DEFAULT 'unknown',
  notes TEXT COMMENT 'Admin notes and references',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  INDEX idx_risk_level (risk_level),
  FULLTEXT idx_canonical_name (canonical_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

### Table: `app_config`

Application configuration storage.

```sql
CREATE TABLE app_config (
  id INT AUTO_INCREMENT PRIMARY KEY,
  config_key VARCHAR(100) NOT NULL UNIQUE,
  config_value TEXT NOT NULL,
  description VARCHAR(255),
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  INDEX idx_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Example config entries
INSERT INTO app_config (config_key, config_value, description) VALUES
  ('harmful_weight', '1.5', 'Weight multiplier for harmful ingredients in score calculation'),
  ('moderate_weight', '0.75', 'Weight multiplier for moderate ingredients'),
  ('safe_threshold', '80', 'Minimum score for safe verdict'),
  ('moderate_threshold', '50', 'Minimum score for moderately harmful verdict');
```

### JDBC Connection Example

```java
// Using HikariCP (recommended)
HikariConfig config = new HikariConfig();
config.setJdbcUrl("jdbc:mysql://localhost:3306/food_analyzer?useSSL=false&serverTimezone=UTC");
config.setUsername(dbUser);
config.setPassword(dbPassword);
config.setMaximumPoolSize(10);
config.setConnectionTimeout(30000);
config.setIdleTimeout(600000);
config.setMaxLifetime(1800000);

HikariDataSource dataSource = new HikariDataSource(config);

// Use in DAO
public void saveAnalysis(Analysis analysis) {
    String sql = """
        INSERT INTO analyses 
        (input_type, raw_input, normalized_ingredients, classified_ingredients, 
         harmful_count, moderate_count, total_count, health_score, verdict, gemini_response) 
        VALUES (?,?,?,?,?,?,?,?,?,?)
        """;
    
    try (Connection conn = dataSource.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
        
        ps.setString(1, analysis.getInputType().name().toLowerCase());
        ps.setString(2, analysis.getRawInput());
        ps.setString(3, new Gson().toJson(analysis.getNormalizedIngredients()));
        ps.setString(4, new Gson().toJson(analysis.getClassifiedIngredients()));
        ps.setInt(5, analysis.getHarmfulCount());
        ps.setInt(6, analysis.getModerateCount());
        ps.setInt(7, analysis.getTotalCount());
        ps.setBigDecimal(8, analysis.getHealthScore());
        ps.setString(9, analysis.getVerdict().name().toLowerCase());
        ps.setString(10, analysis.getGeminiResponse());
        
        ps.executeUpdate();
        
        try (ResultSet rs = ps.getGeneratedKeys()) {
            if (rs.next()) {
                analysis.setId(rs.getLong(1));
            }
        }
    } catch (SQLException e) {
        logger.error("Failed to save analysis", e);
        throw new DataAccessException("Could not save analysis", e);
    }
}
```

---

## API Integration

### Gemini API Strategy

#### Approach A: Text-Based (Recommended)

```
[Image] → [OCR/Tesseract] → [Text] → [Gemini API] → [JSON Response]
```

**Advantages**:
- Greater control over input preprocessing
- Can fallback to local processing if API fails
- Lower API costs (text-only vs. multimodal)

#### Approach B: Multimodal

```
[Image] → [Gemini Vision API] → [JSON Response]
```

**Advantages**:
- Single-step processing
- May have better accuracy on complex labels

---

### Gemini Prompt Template

```java
public class GeminiPromptBuilder {
    private static final String SYSTEM_INSTRUCTION = """
        You are an expert food safety assistant that analyzes ingredient lists.
        Your task is to classify each ingredient by health risk and provide evidence-based explanations.
        """;
    
    public static String buildAnalysisPrompt(String ingredientText) {
        return """
            Parse the following ingredient list and return ONLY valid JSON (no markdown, no explanations).
            
            Requirements:
            - Return a JSON array of objects
            - Each object must have: "name", "normalized", "category", "confidence", "reason"
            - "category" must be one of: "harmful", "moderate", "safe", "unknown"
            - "confidence" is a float between 0.0 and 1.0
            - "reason" is a brief explanation (max 100 chars)
            
            Ingredient text: "%s"
            
            Return only the JSON array.
            """.formatted(ingredientText);
    }
}
```

### Expected JSON Response

```json
[
  {
    "name": "Sodium Nitrite",
    "normalized": "sodium nitrite",
    "category": "harmful",
    "confidence": 0.97,
    "reason": "Preservative linked to increased cancer risk in processed meats"
  },
  {
    "name": "Sugar",
    "normalized": "sugar",
    "category": "moderate",
    "confidence": 0.88,
    "reason": "High intake linked to obesity, diabetes, and dental issues"
  },
  {
    "name": "Water",
    "normalized": "water",
    "category": "safe",
    "confidence": 0.95,
    "reason": "Inert and essential for hydration"
  },
  {
    "name": "Natural Flavors",
    "normalized": "natural flavors",
    "category": "unknown",
    "confidence": 0.65,
    "reason": "Vague term; specific compounds not disclosed"
  }
]
```

### Java Implementation

```java
public class GeminiClient {
    private static final String API_ENDPOINT = "https://generativelanguage.googleapis.com/v1/models/gemini-pro:generateContent";
    private final String apiKey;
    private final HttpClient httpClient;
    private final Gson gson;
    
    public List<IngredientClassification> analyzeIngredients(String ingredientText) 
            throws IOException, InterruptedException {
        
        String prompt = GeminiPromptBuilder.buildAnalysisPrompt(ingredientText);
        
        // Build request body
        Map<String, Object> requestBody = Map.of(
            "contents", List.of(
                Map.of("parts", List.of(
                    Map.of("text", prompt)
                ))
            )
        );
        
        HttpRequest request = HttpRequest.newBuilder()
            .uri(URI.create(API_ENDPOINT + "?key=" + apiKey))
            .header("Content-Type", "application/json")
            .POST(HttpRequest.BodyPublishers.ofString(gson.toJson(requestBody)))
            .build();
        
        HttpResponse<String> response = httpClient.send(request, 
            HttpResponse.BodyHandlers.ofString());
        
        if (response.statusCode() != 200) {
            throw new IOException("Gemini API error: " + response.statusCode());
        }
        
        return parseGeminiResponse(response.body());
    }
    
    private List<IngredientClassification> parseGeminiResponse(String jsonResponse) {
        // Extract JSON array from Gemini response structure
        JsonObject responseObj = gson.fromJson(jsonResponse, JsonObject.class);
        String content = responseObj.getAsJsonArray("candidates")
            .get(0).getAsJsonObject()
            .getAsJsonObject("content")
            .getAsJsonArray("parts")
            .get(0).getAsJsonObject()
            .get("text").getAsString();
        
        // Parse the actual ingredient classifications
        Type listType = new TypeToken<List<IngredientClassification>>(){}.getType();
        return gson.fromJson(content, listType);
    }
}
```

### Fallback Strategy

```java
public class IngredientAnalyzer {
    private final GeminiClient geminiClient;
    private final IngredientDAO ingredientDAO;
    
    public List<IngredientClassification> analyze(String ingredientText) {
        try {
            // Try Gemini first
            List<IngredientClassification> classifications = 
                geminiClient.analyzeIngredients(ingredientText);
            
            // Cross-reference with local database
            return enrichWithLocalData(classifications);
            
        } catch (Exception e) {
            logger.warn("Gemini API failed, falling back to local analysis", e);
            return fallbackLocalAnalysis(ingredientText);
        }
    }
    
    private List<IngredientClassification> fallbackLocalAnalysis(String text) {
        // Parse ingredients using regex
        List<String> ingredients = parseIngredients(text);
        
        // Match against local database
        return ingredients.stream()
            .map(this::classifyLocally)
            .collect(Collectors.toList());
    }
    
    private IngredientClassification classifyLocally(String ingredient) {
        Optional<Ingredient> dbMatch = ingredientDAO.findByName(ingredient);
        
        return dbMatch.map(ing -> new IngredientClassification(
            ingredient,
            ing.getCanonicalName(),
            ing.getRiskLevel(),
            0.80, // Local confidence
            ing.getNotes(),
            "local"
        )).orElse(new IngredientClassification(
            ingredient,
            ingredient.toLowerCase().trim(),
            RiskLevel.UNKNOWN,
            0.50,
            "Not found in database",
            "local"
        ));
    }
}
```

---

## Health Score Algorithm

### Configurable Formula

The health score is calculated using a weighted penalty system:

```
health_score = 100 × (1 - (W_h × harmful_count + W_m × moderate_count) / total_count)
```

**Parameters**:
- `W_h` = Harmful weight (default: **1.5**)
- `W_m` = Moderate weight (default: **0.75**)
- `total_count` = Total number of classified ingredients (minimum 1)

**Output**: Clamped to range `[0, 100]`

### Verdict Thresholds

| Score Range | Verdict | Color Indicator |
|-------------|---------|-----------------|
| 80 - 100 | ✅ **Safe** | 🟢 Green |
| 50 - 79 | ⚠️ **Moderately Harmful** | 🟡 Yellow |
| 0 - 49 | 🛑 **Harmful** | 🔴 Red |

### Example Calculation

**Input**:
- Total ingredients: 10
- Harmful ingredients: 2
- Moderate ingredients: 3
- Safe ingredients: 5

**Calculation**:
```
health_score = 100 × (1 - (1.5 × 2 + 0.75 × 3) / 10)
             = 100 × (1 - (3.0 + 2.25) / 10)
             = 100 × (1 - 5.25 / 10)
             = 100 × (1 - 0.525)
             = 100 × 0.475
             = 47.5
```

**Verdict**: 🛑 **Harmful** (score < 50)

### Java Implementation

```java
public class ScoreCalculator {
    private final double harmfulWeight;
    private final double moderateWeight;
    private final double safeThreshold;
    private final double moderateThreshold;
    
    public ScoreCalculator(ConfigService config) {
        this.harmfulWeight = config.getDouble("harmful_weight", 1.5);
        this.moderateWeight = config.getDouble("moderate_weight", 0.75);
        this.safeThreshold = config.getDouble("safe_threshold", 80.0);
        this.moderateThreshold = config.getDouble("moderate_threshold", 50.0);
    }
    
    public AnalysisResult calculate(List<IngredientClassification> ingredients) {
        if (ingredients == null || ingredients.isEmpty()) {
            return new AnalysisResult(0.0, Verdict.UNKNOWN, 0, 0, 0);
        }
        
        long harmfulCount = ingredients.stream()
            .filter(i -> i.getCategory() == RiskLevel.HARMFUL)
            .count();
        
        long moderateCount = ingredients.stream()
            .filter(i -> i.getCategory() == RiskLevel.MODERATE)
            .count();
        
        int totalCount = ingredients.size();
        
        double penalty = (harmfulWeight * harmfulCount + moderateWeight * moderateCount) / totalCount;
        double score = Math.max(0, Math.min(100, 100 * (1 - penalty)));
        
        Verdict verdict = determineVerdict(score);
        
        return new AnalysisResult(score, verdict, 
            (int) harmfulCount, (int) moderateCount, totalCount);
    }
    
    private Verdict determineVerdict(double score) {
        if (score >= safeThreshold) {
            return Verdict.SAFE;
        } else if (score >= moderateThreshold) {
            return Verdict.MODERATELY_HARMFUL;
        } else {
            return Verdict.HARMFUL;
        }
    }
}
```

---

## UI/UX Guidelines

### Visual Design Principles

1. **Clarity**: Use clear, readable fonts (14pt minimum for body text)
2. **Feedback**: Provide immediate visual feedback for all actions
3. **Consistency**: Maintain consistent spacing, colors, and component styles
4. **Accessibility**: Support keyboard navigation and screen readers

### Color Scheme

```java
public class AppColors {
    // Primary palette
    public static final Color PRIMARY = new Color(52, 152, 219);      // Blue
    public static final Color SUCCESS = new Color(46, 204, 113);      // Green
    public static final Color WARNING = new Color(241, 196, 15);      // Yellow
    public static final Color DANGER = new Color(231, 76, 60);        // Red
    
    // Neutrals
    public static final Color BACKGROUND = new Color(250, 250, 250);
    public static final Color TEXT_PRIMARY = new Color(33, 33, 33);
    public static final Color TEXT_SECONDARY = new Color(117, 117, 117);
    public static final Color BORDER = new Color(220, 220, 220);
}
```

### Component Standards

#### Buttons

```java
public static JButton createPrimaryButton(String text) {
    JButton button = new JButton(text);
    button.setFont(new Font("San Francisco", Font.BOLD, 14));
    button.setBackground(AppColors.PRIMARY);
    button.setForeground(Color.WHITE);
    button.setFocusPainted(false);
    button.setBorder(BorderFactory.createEmptyBorder(12, 24, 12, 24));
    button.setCursor(new Cursor(Cursor.HAND_CURSOR));
    
    // Hover effect
    button.addMouseListener(new MouseAdapter() {
        public void mouseEntered(MouseEvent e) {
            button.setBackground(AppColors.PRIMARY.darker());
        }
        public void mouseExited(MouseEvent e) {
            button.setBackground(AppColors.PRIMARY);
        }
    });
    
    return button;
}
```

#### Progress Indication

```java
public class AnalysisWorker extends SwingWorker<AnalysisResult, String> {
    private final JProgressBar progressBar;
    private final JLabel statusLabel;
    
    @Override
    protected AnalysisResult doInBackground() throws Exception {
        publish("Extracting text from image...");
        setProgress(20);
        String text = imageProcessor.extractText(image);
        
        publish("Analyzing ingredients with AI...");
        setProgress(50);
        List<IngredientClassification> results = geminiClient.analyze(text);
        
        publish("Computing health score...");
        setProgress(80);
        AnalysisResult analysis = scoreCalculator.calculate(results);
        
        publish("Saving to database...");
        setProgress(95);
        analysisDAO.save(analysis);
        
        setProgress(100);
        return analysis;
    }
    
    @Override
    protected void process(List<String> messages) {
        statusLabel.setText(messages.get(messages.size() - 1));
    }
}
```

### Keyboard Shortcuts

| Action | Shortcut | Context |
|--------|----------|---------|
| New Analysis | `Ctrl+N` | Global |
| Open History | `Ctrl+H` | Global |
| Save Analysis | `Ctrl+S` | Results view |
| Export | `Ctrl+E` | Results/History |
| Settings | `Ctrl+,` | Global |
| Quit | `Ctrl+Q` | Global |

---

## Security & Privacy

### 🔐 API Key Management

**DO NOT** hardcode API keys in source code.

```java
public class SecureConfigManager {
    private static final String CONFIG_FILE = ".food-analyzer.enc";
    
    public String getApiKey() {
        // Option 1: Environment variable
        String apiKey = System.getenv("GEMINI_API_KEY");
        if (apiKey != null) return apiKey;
        
        // Option 2: Encrypted config file
        return decryptConfig(CONFIG_FILE, "gemini_api_key");
    }
    
    private String decryptConfig(String file, String key) {
        // Use javax.crypto to decrypt stored credentials
        // Implementation details omitted for brevity
    }
}
```

### 🛡️ Data Protection

| Data Type | Protection Strategy |
|-----------|---------------------|
| **API Keys** | Environment variables or encrypted keystore |
| **DB Credentials** | Encrypted config file, never in source control |
| **Images** | Optional: Store encrypted or as thumbnails only |
| **User Data** | Allow complete deletion of analysis history |

### Privacy Considerations

1. **Minimize Data Sent to APIs**: Only send ingredient text, never personal info
2. **Local Processing Option**: Allow offline mode with local classification only
3. **Data Retention**: Provide UI to delete old analyses
4. **Audit Trail**: Log what data is sent externally (for transparency)

---

## Implementation Plan

### Phase 1: Foundation (Week 1)

- [ ] Set up Maven/Gradle project with dependencies
- [ ] Create MySQL database and schema
- [ ] Implement `DBManager` with HikariCP
- [ ] Create DAO classes (`AnalysisDAO`, `IngredientDAO`)
- [ ] Build basic Swing frame with `LandingPanel`

### Phase 2: Core Analysis (Week 2)

- [ ] Implement `AnalyzePanel` with input options
- [ ] Create `ImageProcessor` with Tesseract integration
- [ ] Build `GeminiClient` with prompt engineering
- [ ] Implement JSON parsing and error handling
- [ ] Create `IngredientAnalyzer` with local fallback

### Phase 3: Scoring & Results (Week 3)

- [ ] Implement `ScoreCalculator` with configurable formula
- [ ] Design and build results view UI
- [ ] Create ingredient table with sorting/filtering
- [ ] Add export functionality (CSV/JSON)
- [ ] Implement analysis persistence

### Phase 4: History & Polish (Week 4)

- [ ] Build `HistoryPanel` with table view
- [ ] Implement detail view for past analyses
- [ ] Add search and filtering
- [ ] Create settings panel for configuration
- [ ] Add keyboard shortcuts

### Phase 5: Testing & Deployment (Week 5)

- [ ] Unit tests for core logic
- [ ] Integration tests with mock APIs
- [ ] Manual testing with sample images
- [ ] Create deployment package (fat JAR)
- [ ] Write user documentation

---

## Package Structure

```
com.foodanalyzer/
├── app/
│   ├── Main.java                          # Application entry point
│   └── AppContext.java                    # Dependency injection container
│
├── ui/
│   ├── MainFrame.java                     # Top-level JFrame
│   ├── panels/
│   │   ├── LandingPanel.java
│   │   ├── AnalyzePanel.java
│   │   ├── ResultsPanel.java
│   │   ├── HistoryPanel.java
│   │   └── SettingsPanel.java
│   ├── components/
│   │   ├── HealthScoreGauge.java
│   │   ├── IngredientTable.java
│   │   └── ProgressDialog.java
│   └── util/
│       ├── AppColors.java
│       ├── AppFonts.java
│       └── ComponentFactory.java
│
├── services/
│   ├── GeminiClient.java                  # Gemini API integration
│   ├── ImageProcessor.java                # OCR and image preprocessing
│   ├── IngredientAnalyzer.java            # Core analysis logic
│   ├── ScoreCalculator.java               # Health score computation
│   └── ConfigService.java                 # Configuration management
│
├── db/
│   ├── DBManager.java                     # Connection pool & transactions
│   ├── dao/
│   │   ├── AnalysisDAO.java
│   │   ├── IngredientDAO.java
│   │   └── ConfigDAO.java
│   └── ConnectionPool.java                # HikariCP wrapper
│
├── model/
│   ├── Analysis.java                      # Main analysis entity
│   ├── IngredientClassification.java      # Individual ingredient result
│   ├── Ingredient.java                    # Local DB ingredient mapping
│   ├── AnalysisResult.java                # Computed score & verdict
│   └── enums/
│       ├── InputType.java
│       ├── RiskLevel.java
│       └── Verdict.java
│
├── util/
│   ├── Config.java                        # Configuration loader
│   ├── Logger.java                        # Logging utility
│   ├── TextNormalizer.java                # Text preprocessing
│   └── JsonUtil.java                      # JSON helper methods
│
└── exceptions/
    ├── DataAccessException.java
    ├── APIException.java
    └── ImageProcessingException.java
```

---

## Configuration & Deployment

### Configuration File Format

Create `config.properties` in the application directory:

```properties
# Database Configuration
db.host=localhost
db.port=3306
db.name=food_analyzer
db.username=foodapp_user
db.password=ENCRYPTED_OR_ENV_VAR

# Gemini API
gemini.api.key=ENCRYPTED_OR_ENV_VAR
gemini.model=gemini-pro
gemini.timeout=30000

# Score Calculation
score.harmful.weight=1.5
score.moderate.weight=0.75
score.safe.threshold=80
score.moderate.threshold=50

# UI Settings
ui.theme=light
ui.language=en

# OCR Settings
ocr.engine=tesseract
ocr.language=eng
tesseract.data.path=/usr/share/tesseract-ocr/4.00/tessdata
```

### Building the Application

#### Maven Build

```xml
<build>
    <plugins>
        <!-- Fat JAR with dependencies -->
        <plugin>
            <groupId>org.apache.maven.plugins</groupId>
            <artifactId>maven-shade-plugin</artifactId>
            <version>3.5.0</version>
            <executions>
                <execution>
                    <phase>package</phase>
                    <goals>
                        <goal>shade</goal>
                    </goals>
                    <configuration>
                        <transformers>
                            <transformer implementation="org.apache.maven.plugins.shade.resource.ManifestResourceTransformer">
                                <mainClass>com.foodanalyzer.app.Main</mainClass>
                            </transformer>
                        </transformers>
                    </configuration>
                </execution>
            </executions>
        </plugin>
    </plugins>
</build>
```

Build command:
```bash
mvn clean package
java -jar target/food-analyzer-1.0-SNAPSHOT.jar
```

#### Native Packaging (jpackage)

```bash
jpackage \
  --input target/ \
  --name "Food Label Analyzer" \
  --main-jar food-analyzer-1.0-SNAPSHOT.jar \
  --main-class com.foodanalyzer.app.Main \
  --type dmg \
  --icon resources/app-icon.icns \
  --app-version 1.0.0 \
  --vendor "Your Organization"
```

### Database Setup Script

```sql
-- Create database
CREATE DATABASE IF NOT EXISTS food_analyzer CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Create user
CREATE USER IF NOT EXISTS 'foodapp_user'@'localhost' IDENTIFIED BY 'secure_password_here';
GRANT ALL PRIVILEGES ON food_analyzer.* TO 'foodapp_user'@'localhost';
FLUSH PRIVILEGES;

-- Use database
USE food_analyzer;

-- Run schema creation (from section 6)
SOURCE schema.sql;

-- Populate initial ingredient mappings
SOURCE seed_ingredients.sql;
```

---

## Appendix

### A. Sample Gemini Response Handling

```java
public class GeminiResponseParser {
    private final Gson gson = new GsonBuilder()
        .setFieldNamingPolicy(FieldNamingPolicy.LOWER_CASE_WITH_UNDERSCORES)
        .create();
    
    public List<IngredientClassification> parse(String rawResponse) 
            throws JsonParseException {
        try {
            // Validate JSON structure
            JsonElement element = JsonParser.parseString(rawResponse);
            if (!element.isJsonArray()) {
                throw new JsonParseException("Expected JSON array");
            }
            
            JsonArray array = element.getAsJsonArray();
            List<IngredientClassification> results = new ArrayList<>();
            
            for (JsonElement item : array) {
                results.add(parseIngredient(item.getAsJsonObject()));
            }
            
            return results;
            
        } catch (Exception e) {
            logger.error("Failed to parse Gemini response: {}", rawResponse, e);
            throw new JsonParseException("Invalid response format", e);
        }
    }
    
    private IngredientClassification parseIngredient(JsonObject obj) {
        String name = obj.get("name").getAsString();
        String normalized = obj.get("normalized").getAsString();
        String category = obj.get("category").getAsString();
        double confidence = obj.get("confidence").getAsDouble();
        String reason = obj.get("reason").getAsString();
        
        return new IngredientClassification(
            name,
            normalized,
            RiskLevel.fromString(category),
            confidence,
            reason,
            "gemini"
        );
    }
}
```

### B. Text Normalization Utilities

```java
public class TextNormalizer {
    private static final Pattern INGREDIENTS_PATTERN = 
        Pattern.compile("ingredients?\\s*:(.+?)(?=\\n\\n|$)", Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
    
    public static String extractIngredientsList(String rawText) {
        Matcher matcher = INGREDIENTS_PATTERN.matcher(rawText);
        if (matcher.find()) {
            return matcher.group(1).trim();
        }
        return rawText; // Fallback to full text
    }
    
    public static List<String> splitIngredients(String ingredientText) {
        return Arrays.stream(ingredientText.split("[,;\\n]"))
            .map(TextNormalizer::cleanIngredient)
            .filter(s -> !s.isEmpty())
            .collect(Collectors.toList());
    }
    
    private static String cleanIngredient(String raw) {
        return raw.toLowerCase()
            .replaceAll("\\(.*?\\)", "")        // Remove parentheses
            .replaceAll("[®™©]", "")            // Remove trademarks
            .replaceAll("\\d+%?", "")           // Remove percentages
            .replaceAll("[^a-z\\s-]", "")       // Keep only letters, spaces, hyphens
            .trim();
    }
}
```

### C. Export Functionality

```java
public class ExportService {
    public void exportToCSV(Analysis analysis, File outputFile) throws IOException {
        try (PrintWriter writer = new PrintWriter(outputFile)) {
            writer.println("Ingredient,Category,Confidence,Source,Explanation");
            
            for (IngredientClassification ing : analysis.getClassifiedIngredients()) {
                writer.printf("\"%s\",\"%s\",%.2f,\"%s\",\"%s\"%n",
                    escapeCSV(ing.getName()),
                    ing.getCategory(),
                    ing.getConfidence(),
                    ing.getSource(),
                    escapeCSV(ing.getReason())
                );
            }
        }
    }
    
    public void exportToJSON(Analysis analysis, File outputFile) throws IOException {
        Gson gson = new GsonBuilder()
            .setPrettyPrinting()
            .setDateFormat("yyyy-MM-dd HH:mm:ss")
            .create();
        
        try (FileWriter writer = new FileWriter(outputFile)) {
            gson.toJson(analysis, writer);
        }
    }
    
    private String escapeCSV(String value) {
        return value.replace("\"", "\"\"");
    }
}
```

---

## Decision Points & Next Steps

Before starting implementation, clarify these design decisions:

### 1. OCR Strategy
- [ ] **Tesseract (offline)** — Free, works offline, requires installation
- [ ] **Google Cloud Vision** — Higher accuracy, costs money, requires network
- [ ] **Gemini Vision API** — Single-step processing, newest option

### 2. Data Storage
- [ ] **Store full images** — Allows re-analysis, requires disk space
- [ ] **Store thumbnails only** — Saves space, limited re-analysis
- [ ] **No image storage** — Minimal storage, analysis only

### 3. Ingredient Mapping Priority
- [ ] **Gemini overrides local** — Trust AI classifications
- [ ] **Local overrides Gemini** — Trust curated database
- [ ] **Hybrid (confidence-based)** — Use Gemini if confidence > threshold

### 4. Offline Mode
- [ ] **Support offline analysis** — Fallback to local DB only
- [ ] **Require network** — Simpler implementation, better accuracy

### 5. Multi-language Support
- [ ] **English only (v1)** — Faster development
- [ ] **Multi-language** — Broader audience, more complex

---

## Quick Start Checklist

Ready to start coding? Follow this checklist:

- [ ] Install JDK 17+ and verify with `java --version`
- [ ] Install MySQL 8.0+ and create database
- [ ] Choose Maven or Gradle and initialize project
- [ ] Add dependencies (MySQL Connector, Gson, HikariCP)
- [ ] Create database schema from section 6
- [ ] Set up `config.properties` with DB credentials
- [ ] Obtain Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
- [ ] Create package structure from section 16
- [ ] Implement `Main.java` and `MainFrame.java`
- [ ] Start with `LandingPanel` to test Swing setup

---

## Resources & References

- [Java Swing Tutorial](https://docs.oracle.com/javase/tutorial/uiswing/)
- [MySQL Connector/J Documentation](https://dev.mysql.com/doc/connector-j/en/)
- [Google Gemini API Docs](https://ai.google.dev/docs)
- [HikariCP GitHub](https://github.com/brettwooldridge/HikariCP)
- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract)
- [Tess4J (Java wrapper)](https://github.com/nguyenq/tess4j)

---

**Document Version**: 1.0  
**Last Updated**: October 8, 2025  
**Status**: ✅ Ready for Implementation

