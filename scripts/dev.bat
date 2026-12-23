@echo off
rem Обёртка запуска dev.nim (Windows). Пример: scripts\dev.bat build
cd /d "%~dp0.."
nim r scripts\dev.nim %*
