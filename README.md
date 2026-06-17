# PowerShell Automation Toolkit

A collection of practical PowerShell scripts for everyday Windows administration and IT support tasks — the kind of repetitive work that's worth automating in a help desk or sysadmin role. Built to complement my [Active Directory Home Lab](https://github.com/KRB2075/Active-Directory-Home-Lab) and Google IT Support training.

Every script is commented, parameterized, and safe to read before you run it.

---

## Why this exists

In healthcare IT operations I spent years doing high-volume, repeatable tasks — onboarding staff, checking systems, pulling reports. PowerShell turns those from manual clicking into a single command. This repo is where I collect reusable tools and demonstrate scripting fundamentals: parameters, error handling, CSV input/output, and clear output formatting.

---

## Repository structure

| Folder | What's inside |
|--------|---------------|
| [`active-directory/`](./active-directory) | User onboarding/offboarding, group audits |
| [`system-health/`](./system-health) | Disk, service, and uptime health checks |
| [`reporting/`](./reporting) | Inventory and report exports to CSV |
| [`helpers/`](./helpers) | Small reusable utility functions |

---

## Scripts

### active-directory/
- **`Disable-OffboardedUser.ps1`** — disables an account, resets its password, removes group memberships, and moves it to a Disabled OU. The safe offboarding sequence.
- **`Get-StaleAccounts.ps1`** — finds accounts that haven't logged in for N days (default 90) — a common security/audit ask.

### system-health/
- **`Get-SystemHealth.ps1`** — one-shot health snapshot: OS uptime, free disk %, CPU/RAM load, and any stopped automatic services. Exits non-zero if a threshold is breached (CI/monitoring friendly).

### reporting/
- **`Export-InstalledSoftware.ps1`** — exports installed software (name, version, publisher) to a timestamped CSV. Useful for asset inventory and license audits.

---

## Usage

Scripts are written for **PowerShell 5.1+** (Windows). AD scripts require the `ActiveDirectory` module (RSAT). Example:

```powershell
# Preview what an offboarding would do (no changes)
.\active-directory\Disable-OffboardedUser.ps1 -SamAccountName jsmith -WhatIf

# Run a health check and export software inventory
.\system-health\Get-SystemHealth.ps1
.\reporting\Export-InstalledSoftware.ps1 -OutputPath .\inventory.csv
```

> Most scripts support `-WhatIf` / `-Verbose`. Read a script before running it, and test in a lab (like the AD Home Lab) before touching production.

---

## Skills demonstrated

- PowerShell scripting: parameters, pipelines, `[CmdletBinding()]`, `-WhatIf` support
- Active Directory administration via the AD module
- Error handling with `try/catch` and meaningful exit codes
- CSV import/export for data-driven automation
- Clear, documented, reusable code

---

## License

MIT — see [LICENSE](./LICENSE).
