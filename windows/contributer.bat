
@echo off
setlocal

echo ========================================
echo       MAD FINAL PROJECT CONTRIBUTION
echo ========================================

cd /d "C:\Users\MOHSIN\StudioProjects\madfinalproject"

if errorlevel 1 (
    echo Project folder not found!
    pause
    exit /b 1
)

git config user.name "Ali Naseer"
git config user.email "45804-maker@users.noreply.github.com"

git fetch origin

git switch -c ali-contribution

if errorlevel 1 (
    echo Branch may already exist. Switching...
    git switch ali-contribution
)

git add .
git status

git commit -m "Update MAD final project files"

if errorlevel 1 (
    echo No new changes to commit or commit failed.
    pause
    exit /b 1
)

git push -u origin ali-contribution

echo.
echo ========================================
echo       PUSH PROCESS FINISHED
echo ========================================
pause
