<#
.SYNOPSIS
    Restaura un respaldo generado por backup-db.ps1.
.DESCRIPTION
    Ejecuta pg_restore con --clean --if-exists y --no-owner. Solicita confirmacion
    salvo que se use -Force. Requiere PGPASSWORD en el entorno.
.EXAMPLE
    $env:PGPASSWORD="***"; .\restore-db.ps1 -BackupFile "..\backups\ofimarck_20261202_020000.dump" -Force
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupFile,
    [string]$Database = "muebles_ofimarck",
    [string]$DbUser = "postgres",
    [string]$DbHost = "localhost",
    [int]$Port = 5432,
    [string]$PgBin = "C:\Program Files\PostgreSQL\18\bin",
    [switch]$Force
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path -LiteralPath $BackupFile)) {
    throw "No existe el archivo de respaldo: $BackupFile"
}
if ([string]::IsNullOrWhiteSpace($env:PGPASSWORD)) {
    throw "Defina la variable de entorno PGPASSWORD antes de restaurar."
}
$pgRestore = Join-Path $PgBin "pg_restore.exe"
if (-not (Test-Path -LiteralPath $pgRestore)) {
    throw "No se encontro pg_restore.exe en '$PgBin'."
}
if (-not $Force) {
    $answer = Read-Host "Se reemplazaran los objetos de '$Database'. Escriba SI para continuar"
    if ($answer -ne "SI") {
        Write-Output "Restauracion cancelada."
        return
    }
}

& $pgRestore -h $DbHost -p $Port -U $DbUser -d $Database --clean --if-exists --no-owner --verbose $BackupFile
if ($LASTEXITCODE -ne 0) {
    throw "pg_restore fallo con codigo $LASTEXITCODE."
}
Write-Output "Restauracion completada desde $BackupFile"
