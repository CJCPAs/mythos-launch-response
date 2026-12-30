# Mythos Readiness: Windows Workstation Security Audit
# Run as Administrator for full results
# Usage: powershell -ExecutionPolicy Bypass -File audit-windows.ps1
# Read-only: this script changes nothing.
# Keep this file plain ASCII. Windows PowerShell 5.1 misreads other characters.

$ErrorActionPreference = "SilentlyContinue"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " MYTHOS READINESS: WINDOWS AUDIT" -ForegroundColor Cyan
Write-Host " $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$pass = 0
$fail = 0
$warn = 0

function Report($status, $message) {
    switch ($status) {
        "PASS" { Write-Host "  [PASS] $message" -ForegroundColor Green; $script:pass++ }
        "FAIL" { Write-Host "  [FAIL] $message" -ForegroundColor Red; $script:fail++ }
        "WARN" { Write-Host "  [WARN] $message" -ForegroundColor Yellow; $script:warn++ }
        "INFO" { Write-Host "  [INFO] $message" -ForegroundColor Gray }
    }
}

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Report "WARN" "Not running as Administrator: BitLocker, SMBv1 and Secure Boot cannot be checked"
}

# --- 1. WINDOWS UPDATE ---
Write-Host "1. WINDOWS UPDATE" -ForegroundColor White
$lastHotfix = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn -Descending | Select-Object -First 1
if ($lastHotfix) {
    $daysSince = (New-TimeSpan -Start $lastHotfix.InstalledOn -End (Get-Date)).Days
    # Windows ships a cumulative security update monthly, so 35 days means one was missed.
    if ($daysSince -le 14) {
        Report "PASS" "Last update installed $daysSince days ago ($($lastHotfix.HotFixID) on $($lastHotfix.InstalledOn.ToString('yyyy-MM-dd')))"
    } elseif ($daysSince -le 35) {
        Report "WARN" "Last update $daysSince days ago - check Windows Update for anything newer"
    } else {
        Report "FAIL" "Last update $daysSince days ago - critically behind on patches"
    }
} else {
    Report "FAIL" "Could not determine last update date"
}

$pendingReboot = (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired") -or
    (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending")
if ($pendingReboot) {
    Report "FAIL" "Restart required - installed updates are not active until you restart"
} else {
    Report "PASS" "No restart pending"
}

$os = Get-CimInstance Win32_OperatingSystem
$osVersion = $os.Caption
Report "INFO" "OS: $osVersion"

# Support dates as of December 2026. Recheck at:
# https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information
$buildNumber = [int]$os.BuildNumber
$isServer = $os.ProductType -ne 1
$isLongLife = $osVersion -match "Enterprise|Education"
if ($isServer) {
    Report "INFO" "Windows Server (build $buildNumber) - check its end-of-support date with Microsoft"
} elseif ($osVersion -match "LTSC|LTSB") {
    Report "INFO" "Long-term servicing edition (build $buildNumber) - check its own end-of-support date with Microsoft"
} elseif ($buildNumber -ge 26200) {
    Report "PASS" "Windows 11 version 25H2 or later (build $buildNumber)"
} elseif ($buildNumber -ge 26100 -and $isLongLife) {
    Report "WARN" "Windows 11 24H2 (build $buildNumber) - Enterprise/Education support ends October 12, 2027"
} elseif ($buildNumber -ge 26100) {
    Report "FAIL" "Windows 11 24H2 (build $buildNumber) - Home/Pro support ended October 13, 2026. Install the latest feature update"
} elseif ($buildNumber -ge 22000) {
    Report "FAIL" "Out-of-support Windows 11 version (build $buildNumber) - install the latest feature update"
} elseif ($buildNumber -eq 19045) {
    $esu = Get-CimInstance SoftwareLicensingProduct -Filter "LicenseStatus=1 AND Name LIKE '%ESU%'"
    if ($esu) {
        Report "WARN" "Windows 10 22H2 with an active Extended Security Updates license - plan the move to Windows 11"
    } else {
        Report "FAIL" "Windows 10 - free support ended October 14, 2025. Upgrade, or confirm ESU enrollment under Settings > Update & Security > Windows Update"
    }
} else {
    Report "FAIL" "Running unsupported Windows version (build $buildNumber)"
}

# --- 2. BITLOCKER ENCRYPTION ---
Write-Host "`n2. DISK ENCRYPTION (BitLocker)" -ForegroundColor White
$bitlocker = Get-BitLockerVolume -ErrorAction SilentlyContinue
if (-not $isAdmin) {
    Report "WARN" "Skipped - needs Administrator"
} elseif ($bitlocker) {
    foreach ($vol in $bitlocker) {
        if ($vol.ProtectionStatus -eq "On" -and $vol.VolumeStatus -eq "FullyEncrypted") {
            Report "PASS" "Drive $($vol.MountPoint) encrypted ($($vol.EncryptionMethod))"
        } elseif ($vol.VolumeStatus -eq "EncryptionInProgress") {
            Report "WARN" "Drive $($vol.MountPoint) encryption in progress ($($vol.EncryptionPercentage)%)"
        } else {
            Report "FAIL" "Drive $($vol.MountPoint) NOT encrypted (Status: $($vol.ProtectionStatus))"
        }
    }
} else {
    Report "FAIL" "BitLocker not available or not enabled (on Home edition, check Settings > Privacy & security > Device encryption)"
}

# --- 3. WINDOWS DEFENDER ---
Write-Host "`n3. ENDPOINT PROTECTION (Windows Defender)" -ForegroundColor White
$defender = Get-MpComputerStatus -ErrorAction SilentlyContinue
if ($defender) {
    if ($defender.RealTimeProtectionEnabled) {
        Report "PASS" "Real-time protection enabled"
    } else {
        Report "FAIL" "Real-time protection DISABLED"
    }

    if ($defender.IsTamperProtected) {
        Report "PASS" "Tamper protection enabled"
    } else {
        Report "FAIL" "Tamper protection DISABLED - malware can disable Defender"
    }

    if ($defender.AntivirusSignatureAge -le 3) {
        Report "PASS" "Antivirus signatures $($defender.AntivirusSignatureAge) days old"
    } else {
        Report "WARN" "Antivirus signatures $($defender.AntivirusSignatureAge) days old - should be within 3 days"
    }

    $amService = Get-Service -Name WinDefend -ErrorAction SilentlyContinue
    if ($amService -and $amService.Status -eq "Running") {
        Report "PASS" "Defender service running"
    } else {
        Report "FAIL" "Defender service not running"
    }
} else {
    Report "WARN" "Could not query Defender status - may have third-party AV"
}

# Check Controlled Folder Access
$cfa = (Get-MpPreference).EnableControlledFolderAccess
if ($cfa -eq 1) {
    Report "PASS" "Controlled Folder Access enabled (ransomware protection)"
} else {
    Report "WARN" "Controlled Folder Access NOT enabled - try audit mode first; it can block accounting and other older software"
}

# --- 4. WINDOWS FIREWALL ---
Write-Host "`n4. WINDOWS FIREWALL" -ForegroundColor White
$profiles = Get-NetFirewallProfile
foreach ($p in $profiles) {
    if ($p.Enabled) {
        Report "PASS" "$($p.Name) profile: Firewall ON"
    } else {
        Report "FAIL" "$($p.Name) profile: Firewall OFF"
    }
}

# Check for inbound RDP rules
$rdpRules = Get-NetFirewallRule -Direction Inbound -Enabled True -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like "*Remote Desktop*" -or $_.DisplayName -like "*RDP*" }
if ($rdpRules) {
    Report "WARN" "Inbound RDP rules found ($(@($rdpRules).Count) rules) - verify these are intentional and VPN-restricted"
} else {
    Report "PASS" "No inbound RDP rules enabled"
}

# --- 5. SMBv1 ---
Write-Host "`n5. LEGACY PROTOCOLS" -ForegroundColor White
$smbConfig = Get-SmbServerConfiguration
if (-not $smbConfig) {
    Report "WARN" "Could not read SMB settings (needs Administrator)"
} elseif ($smbConfig.EnableSMB1Protocol) {
    Report "FAIL" "SMBv1 ENABLED - disable immediately (WannaCry attack vector)"
} else {
    Report "PASS" "SMBv1 server disabled"
}

# --- 6. LOCAL ACCOUNTS ---
Write-Host "`n6. LOCAL ACCOUNTS" -ForegroundColor White
$adminAccount = Get-LocalUser -Name "Administrator" -ErrorAction SilentlyContinue
if ($adminAccount) {
    if ($adminAccount.Enabled) {
        Report "WARN" "Default Administrator account is ENABLED - consider disabling, once another admin account works"
    } else {
        Report "PASS" "Default Administrator account disabled"
    }
}

$guestAccount = Get-LocalUser -Name "Guest" -ErrorAction SilentlyContinue
if ($guestAccount -and $guestAccount.Enabled) {
    Report "FAIL" "Guest account ENABLED - disable it"
} else {
    Report "PASS" "Guest account disabled"
}

$localAdmins = Get-LocalGroupMember -Group "Administrators" -ErrorAction SilentlyContinue
if ($localAdmins) {
    Report "INFO" "Local admin accounts: $(@($localAdmins).Count)"
    foreach ($admin in $localAdmins) {
        Report "INFO" "  - $($admin.Name) ($($admin.ObjectClass))"
    }
}

# --- 7. SECURE BOOT ---
Write-Host "`n7. FIRMWARE SECURITY" -ForegroundColor White
try {
    $secureBoot = Confirm-SecureBootUEFI
    if ($secureBoot) {
        Report "PASS" "Secure Boot enabled"
        # The 2011 Secure Boot certificates expired during 2026. A PC without the 2023
        # certificates still starts and updates but gets no new boot-level protections.
        $db = [System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI -Name db).Bytes)
        if ($db -match "Windows UEFI CA 2023") {
            Report "PASS" "2023 Secure Boot certificate installed"
        } else {
            Report "WARN" "2023 Secure Boot certificate not found - install Windows and firmware updates. Do NOT turn Secure Boot off"
        }
    } else {
        Report "FAIL" "Secure Boot NOT enabled"
    }
} catch {
    Report "WARN" "Could not determine Secure Boot status (needs Administrator and UEFI firmware)"
}

# --- 8. SCREEN LOCK ---
Write-Host "`n8. SCREEN LOCK" -ForegroundColor White
$screenSaver = Get-ItemProperty "HKCU:\Control Panel\Desktop" -Name ScreenSaverIsSecure -ErrorAction SilentlyContinue
if ($screenSaver -and $screenSaver.ScreenSaverIsSecure -eq "1") {
    Report "PASS" "Screen saver requires password"
} else {
    Report "WARN" "Screen saver password protection not confirmed - verify manual lock policy"
}

# --- 9. POWERSHELL LOGGING ---
Write-Host "`n9. SECURITY LOGGING" -ForegroundColor White
$psLogging = Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" -Name EnableScriptBlockLogging -ErrorAction SilentlyContinue
if ($psLogging -and $psLogging.EnableScriptBlockLogging -eq 1) {
    Report "PASS" "PowerShell script block logging enabled"
} else {
    Report "WARN" "PowerShell script block logging NOT enabled - attackers use PowerShell extensively"
}

# --- 10. NETWORK ---
Write-Host "`n10. NETWORK CONFIGURATION" -ForegroundColor White
$netProfiles = Get-NetConnectionProfile
foreach ($np in $netProfiles) {
    if ($np.NetworkCategory -eq "Public") {
        Report "INFO" "Network '$($np.Name)' set to Public (most restrictive)"
    } elseif ($np.NetworkCategory -eq "Private") {
        Report "INFO" "Network '$($np.Name)' set to Private"
    } elseif ($np.NetworkCategory -eq "DomainAuthenticated") {
        Report "INFO" "Network '$($np.Name)' set to Domain"
    }
}

# --- 11. INSTALLED SOFTWARE ---
Write-Host "`n11. SOFTWARE INVENTORY" -ForegroundColor White
$software = @(Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* |
    Where-Object { $_.DisplayName } |
    Select-Object DisplayName, DisplayVersion, Publisher |
    Sort-Object DisplayName)
Report "INFO" "Installed applications: $($software.Count)"
Report "INFO" "Review the full list for unauthorized software:"
$software | Select-Object -First 20 | ForEach-Object {
    Report "INFO" "  - $($_.DisplayName) ($($_.DisplayVersion))"
}
if ($software.Count -gt 20) {
    Report "INFO" "  ... and $($software.Count - 20) more (run Get-ItemProperty for full list)"
}

# --- SUMMARY ---
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " AUDIT SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PASS: $pass" -ForegroundColor Green
Write-Host "  FAIL: $fail" -ForegroundColor Red
Write-Host "  WARN: $warn" -ForegroundColor Yellow
Write-Host ""

if ($fail -eq 0 -and $warn -eq 0) {
    Write-Host "  STATUS: These checks passed. They cover basics only, not every risk." -ForegroundColor Green
} elseif ($fail -eq 0) {
    Write-Host "  STATUS: GOOD - No failures, $warn warnings to review" -ForegroundColor Yellow
} elseif ($fail -le 2) {
    Write-Host "  STATUS: NEEDS ATTENTION - $fail failures to fix" -ForegroundColor Yellow
} else {
    Write-Host "  STATUS: CRITICAL - $fail failures require immediate action" -ForegroundColor Red
}

Write-Host "`n  Full guide: https://github.com/CJCPAs/mythos-launch-response/blob/master/stacks/windows-workstations.md" -ForegroundColor Gray
Write-Host ""
