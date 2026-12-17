@echo off
rem Uso: restaurar.bat backups\pulso-AAAA-MM-DD-HH-MM-SS.sqlite
if "%~1"=="" (echo Informe o arquivo de backup. & exit /b 1)
cd /d "%~dp0\..\.."
schtasks /End /TN "Pulso" >nul 2>&1
taskkill /F /IM node.exe >nul 2>&1
if exist data\pulso.sqlite copy /y data\pulso.sqlite data\pulso-antes-da-restauracao.sqlite >nul
del /q data\pulso.sqlite-wal data\pulso.sqlite-shm 2>nul
copy /y "%~1" data\pulso.sqlite
schtasks /Run /TN "Pulso"
echo Restaurado.
pause
