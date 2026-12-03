<#
.SYNOPSIS
    Starts the Terraria Dedicated Server using config/terraria/serverconfig.txt.
    Run scripts\terraria-setup.ps1 first.

.NOTES
    The exact folder SteamCMD puts TerrariaServer.exe in has varied across
    depot layouts (sometimes server-terraria\, sometimes a vanilla\windows\
    subfolder), so this searches for it instead of hardcoding a path.
#>

param(
    [string]$ServerName = "terraria"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$serverDir = Join-Path $root "server-terraria"
$configPath = Join-Path $root "config\terraria\serverconfig.txt"

if (-not (Test-Path $serverDir)) {
    Write-Error "server-terraria not found - run .\scripts\terraria-setup.ps1 first."
    exit 1
}

$exe = Get-ChildItem -Path $serverDir -Filter "TerrariaServer.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $exe) {
    Write-Error "Could not find TerrariaServer.exe under $serverDir - run .\scripts\terraria-setup.ps1 first, or check the install finished."
    exit 1
}

Push-Location $exe.DirectoryName
try {
    Write-Host "Starting Terraria server '$ServerName' (Ctrl+C to stop)..." -ForegroundColor Cyan
    & $exe.FullName -config $configPath
} finally {
    Pop-Location
}
