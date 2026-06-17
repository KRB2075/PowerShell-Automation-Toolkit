<#
.SYNOPSIS
    Safely offboards an Active Directory user account.
.DESCRIPTION
    Performs the standard secure-offboarding sequence:
      1. Disables the account
      2. Resets the password to a random value (kills any active sessions' validity)
      3. Records former group memberships in the description, then removes them
      4. Moves the object to a "Disabled Users" OU (created if missing)
    Supports -WhatIf so you can preview every action before committing.
.PARAMETER SamAccountName
    The sAMAccountName of the user to offboard.
.PARAMETER DisabledOU
    Distinguished name of the OU to move disabled accounts into.
    Defaults to OU=Disabled Users,<domain root>.
.EXAMPLE
    .\Disable-OffboardedUser.ps1 -SamAccountName jsmith -WhatIf
.EXAMPLE
    .\Disable-OffboardedUser.ps1 -SamAccountName jsmith -Verbose
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$SamAccountName,

    [string]$DisabledOU
)

Import-Module ActiveDirectory -ErrorAction Stop

$user = Get-ADUser -Identity $SamAccountName -Properties MemberOf -ErrorAction Stop
$domainDN = (Get-ADDomain).DistinguishedName
if (-not $DisabledOU) { $DisabledOU = "OU=Disabled Users,$domainDN" }

# Ensure the Disabled Users OU exists
if (-not (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$DisabledOU'" -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($DisabledOU, "Create OU")) {
        New-ADOrganizationalUnit -Name "Disabled Users" -Path $domainDN
    }
}

# 1. Disable
if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Disable account")) {
    Disable-ADAccount -Identity $user
    Write-Verbose "Disabled $($user.SamAccountName)"
}

# 2. Reset password to random
$random = ([System.Web.Security.Membership]::GeneratePassword(20, 4))
$secure = ConvertTo-SecureString $random -AsPlainText -Force
if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Reset password to random value")) {
    Set-ADAccountPassword -Identity $user -NewPassword $secure -Reset
    Write-Verbose "Password reset"
}

# 3. Record + remove group memberships
$groups = $user.MemberOf
if ($groups) {
    $names = ($groups | ForEach-Object { (Get-ADGroup $_).Name }) -join '; '
    if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Stamp former groups into description and remove memberships")) {
        Set-ADUser -Identity $user -Description "Offboarded $(Get-Date -Format yyyy-MM-dd). Former groups: $names"
        foreach ($g in $groups) { Remove-ADGroupMember -Identity $g -Members $user -Confirm:$false }
        Write-Verbose "Removed from: $names"
    }
}

# 4. Move to Disabled OU
if ($PSCmdlet.ShouldProcess($user.SamAccountName, "Move to $DisabledOU")) {
    Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOU
    Write-Verbose "Moved to $DisabledOU"
}

Write-Host "Offboarding complete for $($user.SamAccountName)." -ForegroundColor Green
