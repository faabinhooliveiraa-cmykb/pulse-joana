@echo off
rem Atualizacao segura: backup antes, depois atualiza codigo e reconstroi.
cd /d "%~dp0\..\.."
node scripts\backup.mjs backups || (echo Backup falhou, abortando. & pause & exit /b 1)
schtasks /End /TN "Pulso" >nul 2>&1
taskkill /F /IM node.exe >nul 2>&1
git pull --ff-only || (echo Falha ao atualizar. & pause & exit /b 1)
call npm install
call npm run build
schtasks /Run /TN "Pulso"
echo Atualizado. Se algo der errado, restaure o backup (docs\IMPLANTACAO-PC-CLINICA.md).
pause
