<#
.SYNOPSIS
    Reports enabled AD accounts with no logon for N days.
.DESCRIPTION
    Finds enabled user accounts whose LastLogonTimestamp is older than the
    threshold (default 90 days). Stale accounts are a security and license
    liability — this is a common audit/cleanup task.
.PARAMETER Days
    Inactivity threshold in days. Default 90.
.PARAMETER CsvPath
    Optional path to export results to CSV.
.EXAMPLE
    .\Get-StaleAccounts.ps1 -Days 60
.EXAMPLE
    .\Get-StaleAccounts.ps1 -CsvPath .\stale.csv
#>
[CmdletBinding()]
param(
    [int]$Days = 90,
    [string]$CsvPath
)

Import-Module ActiveDirectory -ErrorAction Stop

$cutoff = (Get-Date).AddDays(-$Days)

$stale = Get-ADUser -Filter { Enabled -eq $true } -Properties LastLogonTimestamp, Department |
    Select-Object Name, SamAccountName, Department,
        @{ N = 'LastLogon'; E = { if ($_.LastLogonTimestamp) { [DateTime]::FromFileTime($_.LastLogonTimestamp) } } } |
    Where-Object { $_.LastLogon -and $_.LastLogon -lt $cutoff } |
    Sort-Object LastLogon

Write-Host "Enabled accounts with no logon since $($cutoff.ToString('yyyy-MM-dd')) ($Days days):" -ForegroundColor Cyan
$stale | Format-Table -AutoSize

if ($CsvPath) {
    $stale | Export-Csv -Path $CsvPath -NoTypeInformation
    Write-Host "Exported $($stale.Count) records to $CsvPath" -ForegroundColor Green
}
