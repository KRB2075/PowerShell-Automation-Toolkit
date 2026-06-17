<#
.SYNOPSIS
    Simple timestamped logging helper.
.DESCRIPTION
    Dot-source this file (. .\helpers\Write-Log.ps1) to get a Write-Log function
    that writes leveled, timestamped lines to the console and optionally a file.
.EXAMPLE
    . .\helpers\Write-Log.ps1
    Write-Log "Starting job" -Level INFO
    Write-Log "Disk low"     -Level WARN -Path .\job.log
#>

function Write-Log {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$Message,

        [ValidateSet('INFO','WARN','ERROR','OK')]
        [string]$Level = 'INFO',

        [string]$Path
    )

    $line = "{0} [{1}] {2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message

    $color = switch ($Level) {
        'WARN'  { 'Yellow' }
        'ERROR' { 'Red' }
        'OK'    { 'Green' }
        default { 'Gray' }
    }
    Write-Host $line -ForegroundColor $color

    if ($Path) { Add-Content -Path $Path -Value $line }
}
