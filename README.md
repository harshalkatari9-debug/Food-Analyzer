# 🍎 Food Label Analyzer

A premium Java Swing desktop application for analyzing packaged food ingredients using AI-powered classification.

![Java](https://img.shields.io/badge/Java-17+-orange.svg)
![Build](https://img.shields.io/badge/build-passing-brightgreen.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

---

## 📸 Screenshots

### Landing Page
Beautiful, modern landing interface with gradient logo and feature cards.

### Analysis Panel
Multiple input options: Upload image, type ingredients, or paste text.

### Results View
- Premium circular health score gauge
- Color-coded ingredient table with confidence levels
- Detailed explanations for each ingredient

### History Panel
View and manage all past analyses with sortable table.

### Settings
Configure database, Gemini API, and health score calculation parameters.

---

## ✨ Features

- **🤖 AI-Powered Analysis** - Leverages Google Gemini API for intelligent ingredient classification
- **📊 Health Score Calculator** - Configurable algorithm with customizable weights
- **📸 Image Upload** - Analyze food labels from photos (OCR ready)
- **⌨️ Manual Input** - Type or paste ingredient lists directly
- **💾 History Tracking** - Save and review all analyses in MySQL database
- **⚙️ Customizable Settings** - Configure thresholds, weights, and API keys
- **🎨 Premium UI** - Modern gradient-based design with smooth animations
- **📤 Export功能** - Export results as CSV or JSON

---

## 🚀 Getting Started

### Prerequisites

- **Java 17 or higher**
- **Maven 3.6+**
- **MySQL 8.0+** (for Phase 2 - database integration)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd FoodAnalyzer
   ```

2. **Compile the project**
   ```bash
   mvn clean compile
   ```

3. **Run the application**
   ```bash
   mvn exec:java -Dexec.mainClass="com.foodanalyzer.app.Main"
   ```

   Or package and run:
   ```bash
   mvn clean package
   java -jar target/food-analyzer-1.0-SNAPSHOT.jar
   ```

---

## 🎨 UI Design Highlights

### Premium Color Scheme

- **Primary**: Indigo gradient (#6366F1 → #A855F7)
- **Success**: Green (#22C55E) for safe ingredients
- **Warning**: Amber (#FBBF24) for moderate ingredients
- **Danger**: Red (#EF4444) for harmful ingredients
- **Modern neutrals**: Slate color palette

### Typography

- **Display fonts**: Bold, large headers (24-48px)
- **Body text**: Clean, readable (14-16px)
- **System fonts**: SF Pro (macOS), Segoe UI (Windows), Ubuntu (Linux)

### Components

- **Custom rounded buttons** with hover effects
- **Gradient backgrounds** for premium feel
- **Shadow effects** on cards for depth
- **Smooth animations** and transitions
- **Custom table renderers** with color-coding
- **Circular progress gauge** for health scores

---

## 📁 Project Structure

```
FoodAnalyzer/
├── src/main/java/com/foodanalyzer/
│   ├── app/
│   │   └── Main.java                    # Application entry point
│   ├── ui/
│   │   ├── MainFrame.java               # Main window with navigation
│   │   ├── components/
│   │   │   ├── HealthScoreGauge.java   # Circular score display
│   │   │   └── IngredientTable.java    # Custom table component
│   │   ├── panels/
│   │   │   ├── LandingPanel.java       # Home screen
│   │   │   ├── AnalyzePanel.java       # Analysis input
│   │   │   ├── ResultsPanel.java       # Results display
│   │   │   ├── HistoryPanel.java       # Past analyses
│   │   │   └── SettingsPanel.java      # Configuration
│   │   └── util/
│   │       ├── AppColors.java          # Color palette
│   │       ├── AppFonts.java           # Typography
│   │       └── ComponentFactory.java   # UI component factory
│   ├── services/                       # (Phase 2)
│   ├── db/                             # (Phase 2)
│   └── model/                          # (Phase 2)
├── pom.xml                             # Maven configuration
├── CONTEXT.md                          # Full technical specification
└── README.md                           # This file
```

---

## 🔧 Phase 1 Implementation (Current)

✅ **Completed:**

1. **Project Setup**
   - Maven build configuration
   - Dependency management
   - Package structure

2. **Premium UI Theme**
   - Modern color scheme (gradient-based)
   - Typography system
   - Component factory with custom widgets

3. **Main Application Frame**
   - Navigation system with CardLayout
   - Panel switching
   - Window management

4. **Landing Panel**
   - Gradient logo
   - Feature cards
   - Primary action buttons
   - Settings/About links

5. **Analyze Panel**
   - Three input methods (upload, type, paste)
   - Image preview
   - Text input with character count
   - Progress dialog

6. **Results Panel**
   - Circular health score gauge
   - Summary statistics cards
   - Ingredient table with custom renderers
   - Export and save actions

7. **History Panel**
   - Sortable table view
   - Search functionality
   - View/delete actions
   - Record statistics

8. **Settings Panel**
   - Database configuration
   - Gemini API settings
   - Score calculation parameters
   - Save/reset functionality

9. **Custom Components**
   - HealthScoreGauge (circular progress)
   - IngredientTable (color-coded)
   - Premium buttons and cards

---

## 🎯 Next Steps (Phase 2 & Beyond)

### Phase 2: Backend Integration
- [ ] MySQL database setup and schema
- [ ] JDBC DAO layer implementation
- [ ] HikariCP connection pooling
- [ ] Data persistence

### Phase 3: AI Integration
- [ ] Gemini API client implementation
- [ ] OCR integration (Tesseract or Cloud Vision)
- [ ] Ingredient parsing and normalization
- [ ] Local ingredient mapping database

### Phase 4: Core Logic
- [ ] Health score calculator
- [ ] Ingredient analyzer with fallback
- [ ] Export functionality (CSV/JSON)
- [ ] Configuration management

### Phase 5: Polish & Testing
- [ ] Unit tests
- [ ] Integration tests
- [ ] Error handling improvements
- [ ] Performance optimization
- [ ] Native installer (jpackage)

---

## 🎨 Design Philosophy

This application follows modern UI/UX principles:

1. **Visual Hierarchy** - Clear distinction between primary and secondary actions
2. **Consistency** - Unified color scheme and component styling
3. **Feedback** - Immediate visual response to user actions
4. **Accessibility** - Readable fonts, clear labels, keyboard navigation
5. **Premium Feel** - Gradients, shadows, smooth animations
6. **Intuitive Navigation** - Clear paths between screens
7. **Progressive Disclosure** - Show complexity only when needed

---

## 🛠️ Technology Stack

| Component | Technology |
|-----------|-----------|
| **Language** | Java 17+ |
| **UI Framework** | Java Swing |
| **Build Tool** | Maven |
| **Database** | MySQL 8.0+ |
| **AI/NLP** | Google Gemini API |
| **JSON** | Gson |
| **HTTP** | OkHttp |
| **Logging** | SLF4J + Logback |
| **Connection Pool** | HikariCP |

---

## 📝 Configuration

### Database Settings (Phase 2)
```properties
db.host=localhost
db.port=3306
db.name=food_analyzer
db.username=your_username
db.password=your_password
```

### API Settings (Phase 3)
```properties
gemini.api.key=your_api_key_here
gemini.model=gemini-pro
```

### Score Calculation (Configurable)
```properties
score.harmful.weight=1.5
score.moderate.weight=0.75
score.safe.threshold=80
score.moderate.threshold=50
```

---

## 📊 Health Score Algorithm

```
health_score = 100 × (1 - (W_h × harmful_count + W_m × moderate_count) / total_count)
```

**Example:**
- Total ingredients: 10
- Harmful: 2, Moderate: 3, Safe: 5
- Score = 100 × (1 - (1.5×2 + 0.75×3) / 10) = 47.5 → **Harmful**

---

## 🎥 How to Use

1. **Launch Application**
   - Run `Main.java` or execute the JAR file
   - Landing page appears with options

2. **Start Analysis**
   - Click "Start Analysis"
   - Choose input method:
     - Upload image of food label
     - Type ingredient list manually
     - Paste from clipboard
   - Click "Start Analysis"

3. **View Results**
   - See health score gauge (0-100)
   - Review ingredient details in table
   - Export results if needed
   - Save to history

4. **View History**
   - Click "View History"
   - Browse past analyses
   - Search/filter records
   - View details or delete

5. **Configure Settings**
   - Access via Settings icon
   - Configure database connection
   - Enter Gemini API key
   - Adjust score calculation weights

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 👥 Authors

- **Food Analyzer Team** - Initial work and design

---

## 🙏 Acknowledgments

- Google Gemini API for AI-powered ingredient analysis
- Java Swing community for UI component inspiration
- Modern web design principles adapted for desktop

---

## 📞 Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Contact the development team
- Check the CONTEXT.md file for detailed technical documentation

---

**Built with ❤️ using Java Swing**

