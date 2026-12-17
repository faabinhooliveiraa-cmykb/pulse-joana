@echo off
rem Inicia o Pulso para uso na rede local da clinica.
cd /d "%~dp0\..\.."
set NODE_ENV=production
set HOST=0.0.0.0
set PORT=4320
if not exist logs mkdir logs
:loop
node server\index.mjs >> logs\pulso.log 2>&1
echo [%date% %time%] Pulso parou, reiniciando em 5s... >> logs\pulso.log
timeout /t 5 /nobreak >nul
goto loop
