@echo off
rem Обёртка запуска dev.nims (Windows). Пример: scripts\dev.bat build
cd /d "%~dp0.."
nim e --hints:off scripts\dev.nims %*
