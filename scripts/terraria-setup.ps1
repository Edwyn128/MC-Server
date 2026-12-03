<#
.SYNOPSIS
    Downloads and extracts the official Terraria Dedicated Server into
    .\server-terraria.

.PARAMETER DownloadUrl
    The current dedicated-server zip URL from https://terraria.org - scroll
    to the bottom of the page and copy the "Dedicated Server" link. This
    changes with every Terraria version, so it can't be hardcoded here -
    grab the current one yourself and pass it in.

.NOTES
    Unlike Project Zomboid, Terraria doesn't have a working anonymous
    SteamCMD download for the dedicated server - the officially documented
    route is this direct zip from terraria.org, and it works without owning
    the game on Steam at all (which is why it's the right fit for an Xbox
    friend who's on a completely different platform anyway).

    Safe to re-run with a newer -DownloadUrl any time you want to update -
    it re-extracts over the existing server-terraria\ folder. Your world
    save (server-terraria\worlds\) is untouched since it lives outside the
    zip's own folder structure.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$DownloadUrl
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$serverDir = Join-Path $root "server-terraria"
$zipPath = Join-Path $root "terraria-server.zip"

Write-Host "== Terraria server setup ==" -ForegroundColor Cyan
Write-Host "Downloading from: $DownloadUrl"

try {
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $zipPath -UserAgent "Mozilla/5.0"
} catch {
    Write-Host ""
    Write-Host "Could not download: $_" -ForegroundColor Yellow
    Write-Host "Double-check the URL - go to https://terraria.org, scroll to the"
    Write-Host "bottom of the page, and copy the current 'Dedicated Server' link."
    exit 1
}

New-Item -ItemType Directory -Force -Path $serverDir | Out-Null
Write-Host "Extracting..." -ForegroundColor Cyan
Expand-Archive -Path $zipPath -DestinationPath $serverDir -Force
Remove-Item $zipPath

Write-Host ""
Write-Host "Done. Next steps:" -ForegroundColor Cyan
Write-Host "  1. .\scripts\terraria-open-firewall.ps1 (once, as Administrator)"
Write-Host "  2. .\scripts\terraria-start.ps1"
