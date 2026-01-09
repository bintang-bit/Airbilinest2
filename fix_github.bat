@echo off
echo ==========================================
echo      FIX GITHUB UPLOAD - AIRBILINEST
echo ==========================================
echo.
echo Error "src refspec main does not match any" usually means
echo there are no commits because Git doesn't know who you are yet.
echo.
echo Let's fix that!
echo.

:CONFIG_GIT
echo [1/4] Configuring Git Identity...
set /p GIT_NAME="Enter your Name (e.g. Bintang): "
set /p GIT_EMAIL="Enter your Email (e.g. bintang@email.com): "

git config --global user.name "%GIT_NAME%"
git config --global user.email "%GIT_EMAIL%"

echo.
echo [2/4] Re-adding and Committing files...
git init
git add .
git commit -m "Initial commit - AirBilinest v1.0.0"

echo.
echo [3/4] Setting up Main branch...
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/bintang-bit/Airbilinest.git

echo.
echo [4/4] Pushing to GitHub...
echo.
echo NOTE: If a browser window opens, sign in to GitHub to authorize.
echo.
git push -u origin main

echo.
if %errorlevel% neq 0 (
    echo [ERROR] Push failed. 
    echo Possible reasons:
    echo 1. Repository is not empty (did you check 'Add README' when creating it?)
    echo 2. Internet connection issue
    echo.
) else (
    echo ==========================================
    echo      SUCCESS! UPLOAD COMPLETE
    echo ==========================================
)
pause
