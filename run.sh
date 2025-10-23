#!/bin/bash

# Food Label Analyzer - Quick Launch Script

echo "🍎 Starting Food Label Analyzer..."
echo ""

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "❌ Maven is not installed. Please install Maven first."
    exit 1
fi

# Check if Java is installed
if ! command -v java &> /dev/null; then
    echo "❌ Java is not installed. Please install Java 17 or higher."
    exit 1
fi

# Compile and run
echo "📦 Compiling application..."
mvn clean compile

if [ $? -eq 0 ]; then
    echo ""
    echo "🚀 Launching application..."
    echo ""
    mvn exec:java -Dexec.mainClass="com.foodanalyzer.app.Main"
else
    echo "❌ Compilation failed. Please check for errors."
    exit 1
fi

