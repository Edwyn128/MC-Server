<#
.SYNOPSIS
    Starts the Terraria Dedicated Server using config/terraria/serverconfig.txt.
    Run scripts\terraria-setup.ps1 first.

.NOTES
    The official terraria.org zip contains separate Windows/Linux/Mac
    folders, each with their own TerrariaServer.exe (the Linux one needs a
    Linux-native networking library and crashes immediately on Windows with
    a DllNotFoundException for GNS_Wrapper), so this specifically looks for
    the copy under a "Windows" folder rather than just the first match.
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

$candidates = Get-ChildItem -Path $serverDir -Filter "TerrariaServer.exe" -Recurse -ErrorAction SilentlyContinue
$exe = $candidates | Where-Object { $_.FullName -match '\\Windows\\' } | Select-Object -First 1
if (-not $exe) {
    $exe = $candidates | Select-Object -First 1
}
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
