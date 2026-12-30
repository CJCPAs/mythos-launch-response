# Windows Workstation Hardening Reference

## Critical Checks (PowerShell)

**Version first (`winver`, as of Dec 29, 2026):** Windows 11 24H2 Home/Pro ended Oct 13, 2026; 25H2 Home/Pro runs to Oct 12, 2027. Windows 10 free support ended Oct 14, 2025: consumer ESU runs to Oct 12, 2027 (personal PCs, not work-joined), paid business ESU to Oct 10, 2028. IIS/ASP.NET servers need both CVE-2026-142748 and the Dec 10, 2026 out-of-band fix for CVE-2026-105519.

```powershell
# 1. Update status
(Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1).InstalledOn

# 2. BitLocker
Get-BitLockerVolume | Select-Object MountPoint, VolumeStatus, ProtectionStatus

# 3. Defender status
Get-MpComputerStatus | Select-Object RealTimeProtectionEnabled, IsTamperProtected

# 4. Firewall
Get-NetFirewallProfile | Select-Object Name, Enabled

# 5. SMBv1
(Get-SmbServerConfiguration).EnableSMB1Protocol  # Must be False

# 6. Secure Boot
Confirm-SecureBootUEFI  # Must be True
# 7. 2023 Secure Boot certificate (2011 ones expired in 2026). If False: Windows and firmware updates; do NOT turn Secure Boot off
[System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI -Name db).Bytes) -match "Windows UEFI CA 2023"
```

## Hardening Actions

1. Enable BitLocker on all drives (XTS-AES; the 128-bit default is fine). **Save the recovery key somewhere else first**
2. Enable Controlled Folder Access: start with `Set-MpPreference -EnableControlledFolderAccess AuditMode`, allow accounting and scanning software, then `Enabled`
3. Disable SMBv1: `Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force`
4. Disable default Administrator account (after confirming another admin account works): `Disable-LocalUser -Name "Administrator"`
5. Disable macros in Office (Group Policy or per-app Trust Center)
6. Enable PowerShell script block logging (Group Policy)
7. Enable ASR rules, in AuditMode first (block Office child processes, email executables, credential stealing)
8. Remove local admin rights from daily-use accounts
9. Set screen lock to 5 minutes

## Mythos Context
Microsoft was a Glasswing founding partner. Emergency patches outside Patch Tuesday do happen, so leave automatic updates on and restart promptly. Configuration is user responsibility.
