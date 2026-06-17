<#
.SYNOPSIS
    One-shot Windows health snapshot.
.DESCRIPTION
    Reports OS uptime, free disk percentage per fixed drive, memory load, and
    any automatic-start services that are currently stopped. Returns exit code 1
    if any threshold is breached, so it can be used in monitoring / scheduled tasks.
.PARAMETER MinFreeDiskPercent
    Warn if a drive's free space falls below this percent. Default 15.
.PARAMETER MaxMemoryPercent
    Warn if used memory exceeds this percent. Default 90.
.EXAMPLE
    .\Get-SystemHealth.ps1
.EXAMPLE
    .\Get-SystemHealth.ps1 -MinFreeDiskPercent 20
#>
[CmdletBinding()]
param(
    [int]$MinFreeDiskPercent = 15,
    [int]$MaxMemoryPercent = 90
)

$issues = @()

Write-Host "=== System Health: $env:COMPUTERNAME @ $(Get-Date -Format 'yyyy-MM-dd HH:mm') ===" -ForegroundColor Cyan

# Uptime
$os = Get-CimInstance Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
Write-Host ("Uptime        : {0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes)

# Memory
$memUsedPct = [math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 1)
Write-Host ("Memory used   : {0}%" -f $memUsedPct)
if ($memUsedPct -gt $MaxMemoryPercent) { $issues += "Memory at $memUsedPct% (> $MaxMemoryPercent%)" }

# Disk
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $freePct = [math]::Round(($_.FreeSpace / $_.Size) * 100, 1)
    Write-Host ("Disk {0}       : {1}% free ({2} GB)" -f $_.DeviceID, $freePct, [math]::Round($_.FreeSpace/1GB,1))
    if ($freePct -lt $MinFreeDiskPercent) { $issues += "Drive $($_.DeviceID) only $freePct% free (< $MinFreeDiskPercent%)" }
}

# Stopped automatic services
$stopped = Get-Service | Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' }
if ($stopped) {
    Write-Host "Stopped auto services:" -ForegroundColor Yellow
    $stopped | Select-Object Name, DisplayName | Format-Table -AutoSize
    $issues += "$($stopped.Count) automatic service(s) stopped"
} else {
    Write-Host "Services      : all automatic services running"
}

if ($issues.Count -gt 0) {
    Write-Host "`nISSUES:" -ForegroundColor Red
    $issues | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
} else {
    Write-Host "`nAll checks passed." -ForegroundColor Green
    exit 0
}
