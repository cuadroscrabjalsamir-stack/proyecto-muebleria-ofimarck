<#
.SYNOPSIS
    Registra las tareas programadas de respaldo, salud y limpieza en Windows.
.DESCRIPTION
    Crea tres tareas en el Programador de tareas del usuario actual:
      - Ofimarck-Backup-Diario   (todos los dias a las 02:00)
      - Ofimarck-Healthcheck     (cada 15 minutos)
      - Ofimarck-Limpieza-Logs   (todos los domingos a las 03:00)
    La tarea de respaldo requiere que PGPASSWORD este definida en el entorno
    del usuario o en un archivo .env cargado por un script envoltorio.
.EXAMPLE
    .\register-scheduled-tasks.ps1
#>
[CmdletBinding()]
param(
    [string]$BackupDir = "",
    [string]$LogDir = "",
    [string]$PgBin = "C:\Program Files\PostgreSQL\18\bin"
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $PSCommandPath
$projectDir = Split-Path -Parent $scriptDir
if ([string]::IsNullOrWhiteSpace($BackupDir)) { $BackupDir = Join-Path $projectDir "backups" }
if ([string]::IsNullOrWhiteSpace($LogDir)) { $LogDir = Join-Path $projectDir "logs" }
$powershell = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"

$backupAction = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptDir\backup-db.ps1`" -BackupDir `"$BackupDir`" -PgBin `"$PgBin`""
$backupTrigger = New-ScheduledTaskTrigger -Daily -At "02:00"
Register-ScheduledTask -TaskName "Ofimarck-Backup-Diario" -Action $backupAction -Trigger $backupTrigger -Description "Respaldo diario PostgreSQL Ofimarck" -Force | Out-Null

$healthAction = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptDir\healthcheck.ps1`" -LogDir `"$LogDir\monitor`""
$healthTrigger = New-ScheduledTaskTrigger -Once -At (Get-Date).Date -RepetitionInterval (New-TimeSpan -Minutes 15) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "Ofimarck-Healthcheck" -Action $healthAction -Trigger $healthTrigger -Description "Monitoreo de salud cada 15 minutos" -Force | Out-Null

$cleanAction = New-ScheduledTaskAction -Execute $powershell -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptDir\cleanup-logs.ps1`" -LogDir `"$LogDir`" -RetentionDays 30"
$cleanTrigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At "03:00"
Register-ScheduledTask -TaskName "Ofimarck-Limpieza-Logs" -Action $cleanAction -Trigger $cleanTrigger -Description "Limpieza semanal de logs" -Force | Out-Null

Write-Output "Tareas registradas: Ofimarck-Backup-Diario, Ofimarck-Healthcheck, Ofimarck-Limpieza-Logs"
