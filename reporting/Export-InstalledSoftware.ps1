<#
.SYNOPSIS
    Exports installed software to a CSV inventory.
.DESCRIPTION
    Reads installed programs from the registry uninstall keys (more reliable and
    faster than Win32_Product) and exports name, version, publisher, and install
    date to a timestamped CSV. Useful for asset inventory and license audits.
.PARAMETER OutputPath
    CSV output path. Defaults to .\software-inventory-<computer>-<date>.csv
.EXAMPLE
    .\Export-InstalledSoftware.ps1
.EXAMPLE
    .\Export-InstalledSoftware.ps1 -OutputPath C:\Reports\sw.csv
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (".\software-inventory-{0}-{1}.csv" -f $env:COMPUTERNAME, (Get-Date -Format 'yyyyMMdd'))
)

$paths = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
)

$software = Get-ItemProperty $paths -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName } |
    Select-Object @{N='Name';E={$_.DisplayName}},
                  @{N='Version';E={$_.DisplayVersion}},
                  @{N='Publisher';E={$_.Publisher}},
                  @{N='InstallDate';E={$_.InstallDate}} |
    Sort-Object Name -Unique

$software | Export-Csv -Path $OutputPath -NoTypeInformation
Write-Host "Exported $($software.Count) entries to $OutputPath" -ForegroundColor Green
$software | Select-Object -First 15 | Format-Table -AutoSize
