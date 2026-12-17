# Execute UMA vez, como Administrador (botão direito > Executar com PowerShell).
# Uso: .\configurar-pc.ps1 [-PastaExterna "D:\BackupPulso"]
param([string]$PastaExterna = "")
$ErrorActionPreference = "Stop"
$raiz = (Resolve-Path "$PSScriptRoot\..\..").Path

# 1) Node.js
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
  winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  Write-Host "Node instalado. Feche e abra o PowerShell como Administrador e rode este script de novo." -ForegroundColor Yellow
  exit 0
}
$ver = [version]((node -v).TrimStart("v"))
if ($ver -lt [version]"22.13") { throw "Node $ver é antigo. Precisa de 22.13 ou superior." }

# 2) Dependências e build
Set-Location $raiz
npm install
npm run build

# 3) Inicia com o Windows (tarefa agendada, reinicia sozinho se cair)
$acao = New-ScheduledTaskAction -Execute "$raiz\deploy\windows\iniciar-pulso.bat" -WorkingDirectory $raiz
$gatilho = New-ScheduledTaskTrigger -AtStartup
$cfg = New-ScheduledTaskSettingsSet -RestartCount 5 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit ([TimeSpan]::Zero) -StartWhenAvailable
Register-ScheduledTask -TaskName "Pulso" -Action $acao -Trigger $gatilho -Settings $cfg -User "SYSTEM" -RunLevel Highest -Force | Out-Null

# 4) Backup diário às 22:00
$node = (Get-Command node).Source
$args = "scripts\backup.mjs backups"
if ($PastaExterna) { $args += " `"$PastaExterna`"" }
$acaoB = New-ScheduledTaskAction -Execute $node -Argument $args -WorkingDirectory $raiz
Register-ScheduledTask -TaskName "Pulso Backup" -Action $acaoB -Trigger (New-ScheduledTaskTrigger -Daily -At 22:00) -Settings (New-ScheduledTaskSettingsSet -StartWhenAvailable) -User "SYSTEM" -RunLevel Highest -Force | Out-Null

# 5) Libera a porta 4320 só para a rede local (perfil Privado)
if (-not (Get-NetFirewallRule -DisplayName "Pulso" -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -DisplayName "Pulso" -Direction Inbound -Protocol TCP -LocalPort 4320 -Action Allow -Profile Private -RemoteAddress LocalSubnet | Out-Null
}

Start-ScheduledTask -TaskName "Pulso"
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" } | Select-Object -First 1).IPAddress
Write-Host "Pronto! Neste PC: http://localhost:4320 | Outros PCs: http://${ip}:4320" -ForegroundColor Green
