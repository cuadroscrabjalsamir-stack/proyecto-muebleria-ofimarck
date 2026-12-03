<#
.SYNOPSIS
    Elimina archivos de log y respaldos antiguos segun la politica de retencion.
.EXAMPLE
    .\cleanup-logs.ps1 -RetentionDays 30
#>
[CmdletBinding()]
param(
    [string]$LogDir = "",
    [int]$RetentionDays = 30
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($LogDir)) {
    $projectDir = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
    $LogDir = Join-Path $projectDir "logs"
}
if (-not (Test-Path -LiteralPath $LogDir)) {
    Write-Output "No existe el directorio de logs: $LogDir"
    return
}

$limit = (Get-Date).AddDays(-$RetentionDays)
$removed = 0
Get-ChildItem -LiteralPath $LogDir -Recurse -File |
    Where-Object { $_.LastWriteTime -lt $limit -and ($_.Extension -in ".log", ".gz", ".zip") } |
    ForEach-Object {
        Remove-Item -LiteralPath $_.FullName -Force
        $removed++
    }
Write-Output "Archivos de log eliminados: $removed (retencion $RetentionDays dias)"
