@echo off
cd /d "%~dp0"

nasm -f bin boot.asm -o boot.bin
if errorlevel 1 pause & exit /b 1
nasm -f bin game.asm -o game.bin
if errorlevel 1 pause & exit /b 1

copy /b boot.bin+game.bin os.img >nul
qemu-system-i386 -drive format=raw,file=os.img