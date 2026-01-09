@echo off
echo ==========================================
echo      AIRBILINEST GITHUB SETUP SCRIPT
echo ==========================================
echo.

:: Check if git is installed
where git >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Git is not installed or not in your PATH.
    echo Please download and install Git from: https://git-scm.com/downloads
    echo After installing, restart your computer and run this script again.
    pause
    exit /b
)

echo [1/5] Initializing Git repository...
if not exist .git (
    git init
    echo Repository initialized.
) else (
    echo Repository already exists.
)

echo.
echo [2/5] Adding files...
git add .

echo.
echo [3/5] Committing files...
git commit -m "Initial commit - AirBilinest v1.0.0"

echo.
echo [4/5] Adding remote...
:: Removing old origin if exists to avoid errors
git remote remove origin 2>nul
git remote add origin https://github.com/bintang-bit/Airbilinest.git
git branch -M main

echo.
echo [5/5] Pushing to GitHub...
git push -u origin main

echo.
echo ==========================================
echo                DONE!
echo ==========================================
pause
