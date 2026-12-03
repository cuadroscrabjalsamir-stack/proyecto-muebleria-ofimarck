<#
.SYNOPSIS
    Respaldo logico de la base de datos PostgreSQL del sistema Ofimarck.
.DESCRIPTION
    Genera un archivo en formato custom (-Fc), calcula su hash SHA-256 y aplica
    retencion por dias. Requiere la variable de entorno PGPASSWORD para evitar
    el ingreso interactivo de credenciales en tareas programadas.
.EXAMPLE
    $env:PGPASSWORD="***"; .\backup-db.ps1 -BackupDir "D:\backups\ofimarck"
#>
[CmdletBinding()]
param(
    [string]$Database = "muebles_ofimarck",
    [string]$DbUser = "postgres",
    [string]$DbHost = "localhost",
    [int]$Port = 5432,
    [string]$BackupDir = "",
    [int]$RetentionDays = 30,
    [string]$PgBin = "C:\Program Files\PostgreSQL\18\bin"
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($BackupDir)) {
    $projectDir = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
    $BackupDir = Join-Path $projectDir "backups"
}
$pgDump = Join-Path $PgBin "pg_dump.exe"
if (-not (Test-Path -LiteralPath $pgDump)) {
    throw "No se encontro pg_dump.exe en '$PgBin'. Ajuste el parametro -PgBin."
}
if ([string]::IsNullOrWhiteSpace($env:PGPASSWORD)) {
    throw "Defina la variable de entorno PGPASSWORD antes de ejecutar el respaldo."
}

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$dumpFile = Join-Path $BackupDir "ofimarck_$stamp.dump"
$logFile = Join-Path $BackupDir "backup.log"

& $pgDump -h $DbHost -p $Port -U $DbUser -d $Database -Fc -f $dumpFile
if ($LASTEXITCODE -ne 0) {
    Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format s) ERROR pg_dump codigo=$LASTEXITCODE archivo=$dumpFile"
    throw "pg_dump fallo con codigo $LASTEXITCODE."
}

$info = Get-Item -LiteralPath $dumpFile
if ($info.Length -le 0) {
    throw "El archivo de respaldo quedo vacio: $dumpFile"
}

$hash = (Get-FileHash -LiteralPath $dumpFile -Algorithm SHA256).Hash
"$hash  $($info.Name)" | Set-Content -LiteralPath "$dumpFile.sha256" -Encoding ASCII

Get-ChildItem -LiteralPath $BackupDir -Filter "ofimarck_*.dump" |
    Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$RetentionDays) } |
    ForEach-Object {
        Remove-Item -LiteralPath $_.FullName -Force
        Remove-Item -LiteralPath "$($_.FullName).sha256" -Force -ErrorAction SilentlyContinue
        Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format s) RETENCION eliminado=$($_.Name)"
    }

Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format s) OK archivo=$($info.Name) bytes=$($info.Length) sha256=$hash"
Write-Output "Respaldo generado: $dumpFile"
Write-Output "SHA-256: $hash"
