@echo off
chcp 65001 >nul
cd /d "%~dp0"
javac -encoding UTF-8 Main.java || exit /b 1
java Main
pause