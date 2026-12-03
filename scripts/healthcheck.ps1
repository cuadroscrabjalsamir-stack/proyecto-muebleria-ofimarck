<#
.SYNOPSIS
    Verifica el estado de salud del sistema y registra el resultado.
.DESCRIPTION
    Consulta /actuator/health, mide la latencia y escribe una linea en el log
    operativo. Devuelve codigo 0 si el estado es UP y 1 en caso contrario.
    Puede programarse cada 5 o 15 minutos con el Programador de tareas.
.EXAMPLE
    .\healthcheck.ps1 -Url "http://localhost:8080/actuator/health"
#>
[CmdletBinding()]
param(
    [string]$Url = "http://localhost:8080/actuator/health",
    [string]$LogDir = "",
    [int]$TimeoutSec = 10
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($LogDir)) {
    $projectDir = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
    $LogDir = Join-Path $projectDir "logs\monitor"
}
New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$logFile = Join-Path $LogDir "healthcheck.log"
$stamp = Get-Date
$watch = [System.Diagnostics.Stopwatch]::StartNew()

try {
    $response = Invoke-RestMethod -Uri $Url -TimeoutSec $TimeoutSec -UseBasicParsing
    $watch.Stop()
    $status = $response.status
    $line = "{0:o} status={1} latencia_ms={2} url={3}" -f $stamp, $status, $watch.ElapsedMilliseconds, $Url
    Add-Content -LiteralPath $logFile -Value $line
    if ($status -eq "UP") {
        Write-Output $line
        exit 0
    }
    Write-Error "Estado no saludable: $status"
    exit 1
}
catch {
    $watch.Stop()
    $line = "{0:o} status=DOWN latencia_ms={1} url={2} error={3}" -f $stamp, $watch.ElapsedMilliseconds, $Url, $_.Exception.Message
    Add-Content -LiteralPath $logFile -Value $line
    Write-Error $line
    exit 1
}
