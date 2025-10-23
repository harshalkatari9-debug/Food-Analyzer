@echo off
REM Food Label Analyzer - Quick Launch Script for Windows

echo.
echo 🍎 Starting Food Label Analyzer...
echo.

REM Check if Maven is installed
where mvn >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Maven is not installed. Please install Maven first.
    pause
    exit /b 1
)

REM Check if Java is installed
where java >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Java is not installed. Please install Java 17 or higher.
    pause
    exit /b 1
)

REM Compile and run
echo 📦 Compiling application...
call mvn clean compile

if %ERRORLEVEL% EQU 0 (
    echo.
    echo 🚀 Launching application...
    echo.
    call mvn exec:java -Dexec.mainClass="com.foodanalyzer.app.Main"
) else (
    echo ❌ Compilation failed. Please check for errors.
    pause
    exit /b 1
)

pause

