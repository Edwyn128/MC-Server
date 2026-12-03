<#
.SYNOPSIS
    Opens inbound TCP 7777 for the Terraria server in Windows Defender
    Firewall, matching the port set in config\terraria\serverconfig.txt.
    Run once, as Administrator.
#>

$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "Re-run this script from an elevated (Administrator) PowerShell prompt."
    exit 1
}

$ruleName = "Terraria Server (TCP 7777)"
$existing = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
if ($existing) {
    Write-Host "Rule already exists: $ruleName" -ForegroundColor Yellow
} else {
    New-NetFirewallRule -DisplayName $ruleName -Direction Inbound -Protocol TCP -LocalPort 7777 -Action Allow | Out-Null
    Write-Host "Created inbound allow rule: $ruleName" -ForegroundColor Green
}

Write-Host ""
Write-Host "Windows Firewall is configured. For players outside your home network," -ForegroundColor Cyan
Write-Host "you still need to forward TCP 7777 on your router, or add a new tunnel"
Write-Host "to your existing playit.gg agent (type ""Terraria"", local port 7777) if"
Write-Host "your ISP has you behind CGNAT - see NETWORKING.md."
