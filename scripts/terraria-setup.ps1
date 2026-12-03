<#
.SYNOPSIS
    Downloads SteamCMD (if needed) and uses it to install/update the Terraria
    Dedicated Server into .\server-terraria.

.NOTES
    Steam App ID for the Terraria Dedicated Server is 1281930 - this is
    widely documented for self-hosting, but if this script ever errors out
    saying the app isn't found, double-check that ID against Steam/SteamDB
    before assuming the script is wrong.

    The dedicated server is free to download via an anonymous SteamCMD login
    (no Steam account credentials needed).

    Safe to re-run any time to update the server - SteamCMD only downloads
    what changed. Keeping the PC and the Xbox players on matching game
    versions matters more here than for most servers: Terraria is cross-play
    since 1.4, but console updates roll out later than PC, so a freshly
    updated PC server can be ahead of what Xbox players have installed.
#>

param(
    [string]$SteamCmdUrl = "https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$steamCmdDir = Join-Path $root "steamcmd"
$serverDir = Join-Path $root "server-terraria"

Write-Host "== Terraria server setup ==" -ForegroundColor Cyan

if (-not (Test-Path (Join-Path $steamCmdDir "steamcmd.exe"))) {
    Write-Host "Downloading SteamCMD..."
    New-Item -ItemType Directory -Force -Path $steamCmdDir | Out-Null
    $zipPath = Join-Path $root "steamcmd.zip"
    try {
        Invoke-WebRequest -Uri $SteamCmdUrl -OutFile $zipPath -UserAgent "Mozilla/5.0"
    } catch {
        Write-Host ""
        Write-Host "Could not download SteamCMD automatically: $_" -ForegroundColor Yellow
        Write-Host "Download it yourself from https://developer.valvesoftware.com/wiki/SteamCMD"
        Write-Host "and unzip it into: $steamCmdDir"
        exit 1
    }
    Expand-Archive -Path $zipPath -DestinationPath $steamCmdDir -Force
    Remove-Item $zipPath
} else {
    Write-Host "SteamCMD already present." -ForegroundColor Green
}

New-Item -ItemType Directory -Force -Path $serverDir | Out-Null

Write-Host "Installing/updating Terraria Dedicated Server (this can take a while)..." -ForegroundColor Cyan
$steamCmdExe = Join-Path $steamCmdDir "steamcmd.exe"
& $steamCmdExe +force_install_dir $serverDir +login anonymous +app_update 1281930 validate +quit

if ($LASTEXITCODE -ne 0) {
    Write-Error "SteamCMD exited with code $LASTEXITCODE - check the output above for what failed."
    exit 1
}

Write-Host ""
Write-Host "Done. Next steps:" -ForegroundColor Cyan
Write-Host "  1. .\scripts\terraria-open-firewall.ps1 (once, as Administrator)"
Write-Host "  2. .\scripts\terraria-start.ps1"
