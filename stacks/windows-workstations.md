# Windows Workstation Security Hardening Guide

*Educational only, provided "as is." Not professional advice. See the [full disclaimer](../README.md).*

**For organizations managing Windows desktops and laptops in the post-Mythos era.**

This is the machine your employees sit at every day. It runs their email, their browser, their accounting software, and their files. If an attacker owns a workstation, they own everything that employee can access — and from there they move laterally across your network.

Mythos found privilege escalation exploits in the Linux kernel for under $2,000. Windows is a larger target with a larger attack surface. Assume similar exploits exist.

> **Check these first (as of 29 December 2026)**
>
> | Item | Status |
> |------|--------|
> | **Windows 11 24H2, Home or Pro** | Support ended October 13, 2026. Move to 25H2 or 26H2. (Enterprise/Education: October 12, 2027) |
> | **Windows 11 25H2, Home or Pro** | Supported to October 12, 2027 ([Microsoft](https://learn.microsoft.com/en-us/lifecycle/products/windows-11-home-and-pro)). For 26H2 dates see [release information](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information) |
> | **Windows 10** | Free support ended October 14, 2025. Extended Security Updates (ESU) are the only safe way to stay on it; see below |
> | **Secure Boot certificates** | The 2011 certificates expired during 2026. See [Physical Security](#9-physical-security) |
> | **Windows Server running IIS or ASP.NET** | Needs two fixes: CVE-2026-142748 (.NET Framework, used in ransomware) **and** CVE-2026-105519, fixed out of band on December 10, 2026, separately from Patch Tuesday ([Microsoft guidance](https://www.microsoft.com/en-us/msrc/blog/2026/12/customer-guidance-for-the-out-of-band-iis-security-update-cve-2026-105519)) |
> | **HTTP.sys CVE-2026-145705** | Exploited; in the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) since December 16, 2026. Install the current cumulative update |

---

## 1. Windows Update — The Non-Negotiable

### Verify Auto-Update Is Working (Not Just Enabled)

```powershell
# Recent updates
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10

# Check last update date
(Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1).InstalledOn

# Windows gets a security update at least monthly. More than 35 days old means one was missed.
```

- [ ] **Windows Update set to automatic** — Windows 11: Settings → Windows Update → Advanced options (Windows 10: Settings → Update & Security)
- [ ] **Active Hours configured** so updates install outside work hours
- [ ] **Verify updates are actually installing** — check the date of the last installed update on every machine
- [ ] **Windows version is supported** — run `winver` and compare with the table above. If you are still on Windows 10:
  - **Best:** upgrade to Windows 11, or replace the PC
  - **Personal PCs:** consumer ESU now runs to October 12, 2027 ([Microsoft](https://www.microsoft.com/en-us/windows/extended-security-updates)). It needs version 22H2 and is not for PCs joined to a work domain, Entra ID or device management
  - **Business PCs:** paid ESU runs to October 10, 2028. List price is reported as $61 per device for year 1, $122 for year 2 (the current year) and $244 for year 3. It is cumulative, so joining now costs $61 + $122 = $183 ([secondary source](https://tsplus.net/windows-10-esu/); get a quote)
  - ESU covers security fixes only. Plan the replacement now
- [ ] **Feature updates installed** within 60 days of release
- [ ] **Reboot pending updates applied** — machines that "need to restart" aren't protected

### Driver and Firmware Updates

- [ ] **BIOS/UEFI firmware current** — check manufacturer's support site (Dell, HP, Lenovo)
- [ ] **Intel/AMD microcode current** — delivered via Windows Update, but verify
- [ ] **GPU drivers current** — install security updates from NVIDIA, AMD or Intel promptly

---

## 2. Endpoint Protection

### Windows Security (Built-in)

Windows 11 includes Microsoft Defender, which is significantly better than its reputation suggests. At minimum:

- [ ] **Real-time protection ON**
  ```powershell
  Get-MpComputerStatus | Select-Object RealTimeProtectionEnabled
  # Must return True
  ```
- [ ] **Cloud-delivered protection ON** (sends suspicious files to Microsoft for analysis)
- [ ] **Automatic sample submission ON**
- [ ] **Defender platform up to date** — flaws in Defender itself were exploited in 2026 (CVE-2026-33825, CVE-2026-41091, CVE-2026-45498). It updates through Windows Update; check that nothing blocks it
- [ ] **Tamper Protection ON** (prevents malware from disabling Defender)
  ```powershell
  Get-MpComputerStatus | Select-Object IsTamperProtected
  ```
- [ ] **Controlled Folder Access ON** (ransomware protection — blocks unauthorized apps from writing to Documents, Desktop, etc.)
  - It can also block accounting, tax and scanning software from saving files. Run it in audit mode for a week or two, allow the programs you need, then enable it
  ```powershell
  # Step 1: log what would be blocked
  Set-MpPreference -EnableControlledFolderAccess AuditMode
  # Step 2: after allowing legitimate programs
  Set-MpPreference -EnableControlledFolderAccess Enabled
  ```
- [ ] **Attack Surface Reduction (ASR) rules enabled**
  ```powershell
  # Enable key ASR rules. Test first: use "AuditMode" in place of "Enabled", then review for blocked business apps
  # Block Office apps from creating child processes
  Add-MpPreference -AttackSurfaceReductionRules_Ids D4F940AB-401B-4EFC-AADC-AD5F3C50688A -AttackSurfaceReductionRules_Actions Enabled
  # Block executable content from email and webmail
  Add-MpPreference -AttackSurfaceReductionRules_Ids BE9BA2D9-53EA-4CDC-84E5-9B1EEEE46550 -AttackSurfaceReductionRules_Actions Enabled
  # Block credential stealing from Windows LSASS
  Add-MpPreference -AttackSurfaceReductionRules_Ids 9e6c4e1f-7d60-472f-ba1a-a39ef669e4b2 -AttackSurfaceReductionRules_Actions Enabled
  ```

### Or: Third-Party EDR

If you want more than Defender, replace (don't stack) with a proper EDR:

| EDR | Cost | Notes |
|-----|------|-------|
| Microsoft Defender for Business | $3/user/mo (up to 5 devices per user) | Includes EDR. Included in Microsoft 365 Business Premium |
| CrowdStrike Falcon Enterprise | $184.99/device/yr | The tier where CrowdStrike's EDR starts |
| CrowdStrike Falcon Go | $59.99/device/yr | **Antivirus only, not EDR** |
| Huntress | Get a quote | Managed: their staff watch alerts. Suits firms without security staff |
| SentinelOne | Get a quote | Focus on automated response |

Prices as of December 2026, from secondary sources; confirm with the vendor.

**Pick ONE. Running multiple endpoint agents causes conflicts and gaps.**

---

## 3. Disk Encryption

### BitLocker

If a laptop is stolen, BitLocker prevents the thief from reading the hard drive.

- [ ] **BitLocker enabled on ALL drives**
  ```powershell
  # Check BitLocker status
  Get-BitLockerVolume | Select-Object MountPoint, VolumeStatus, EncryptionPercentage, ProtectionStatus
  
  # Enable BitLocker on C: (Pro, Enterprise or Education; run as Administrator)
  # Step 1: create a recovery password and show it. SAVE IT SOMEWHERE ELSE before step 2.
  Add-BitLockerKeyProtector -MountPoint "C:" -RecoveryPasswordProtector
  (Get-BitLockerVolume -MountPoint "C:").KeyProtector | Where-Object KeyProtectorType -eq "RecoveryPassword"
  # Step 2: encrypt, unlocking automatically with the PC's TPM chip
  Enable-BitLocker -MountPoint "C:" -EncryptionMethod XtsAes256 -TpmProtector
  ```
  Windows Home has "Device encryption" instead: Settings → Privacy & security → Device encryption.
- [ ] **Recovery keys backed up** — without the key, a BitLocker recovery prompt means the data is gone. Save it to Entra ID, Active Directory, or printed and stored in a safe (NOT on the same machine)
- [ ] **Encryption method is XTS-AES** (128-bit, the Windows default, is fine; choose 256-bit for new setups if a contract requires it. No need to decrypt and start over)
- [ ] **All portable devices (laptops, USB drives) encrypted**

---

## 4. Local Account Security

### Local Admin

- [ ] **Default Administrator account disabled** (first confirm you can sign in with another admin account)
  ```powershell
  Get-LocalUser -Name "Administrator" | Select-Object Name, Enabled
  # If Enabled = True:
  Disable-LocalUser -Name "Administrator"
  ```
- [ ] **Local admin password is unique per machine** (not the same password on every workstation)
- [ ] **Windows LAPS** (Local Administrator Password Solution, built into current Windows) deployed if managing multiple machines — gives each machine a unique, rotating local admin password
- [ ] **Users do NOT have local admin rights** for daily work — they use standard accounts and elevate only when needed

### User Accounts

- [ ] **Each employee has their own account** (no shared logins)
- [ ] **Accounts of former employees disabled immediately upon departure**
- [ ] **Screen lock enabled** — 5 minutes of inactivity → lock screen
  ```powershell
  # Set via Group Policy or registry
  # Computer Configuration → Windows Settings → Security Settings → Local Policies → Security Options
  # Interactive logon: Machine inactivity limit = 300 seconds
  ```
- [ ] **Password/PIN required to unlock**

---

## 5. Windows Firewall

Yes, it matters, even behind a network firewall.

- [ ] **Windows Firewall ON for all profiles** (Domain, Private, Public)
  ```powershell
  Get-NetFirewallProfile | Select-Object Name, Enabled
  # All three must be True
  ```
- [ ] **Default inbound action: Block**
- [ ] **Review inbound allow rules** — remove any that aren't actively needed
  ```powershell
  # List all enabled inbound allow rules
  Get-NetFirewallRule -Direction Inbound -Enabled True -Action Allow | 
    Select-Object DisplayName, Profile | Format-Table -AutoSize
  ```
- [ ] **No rules allowing inbound RDP (port 3389) from any source**
  ```powershell
  # Check for RDP rules
  Get-NetFirewallRule -Direction Inbound -Enabled True | 
    Where-Object { $_.DisplayName -like "*Remote Desktop*" }
  ```
- [ ] **File and printer sharing disabled** on Public profile
- [ ] **Network discovery disabled** on Public profile

---

## 6. Application Security

### Browser Hardening

- [ ] **Chrome/Edge/Firefox auto-update verified, and browsers relaunched** — an update waits until the browser restarts. Chrome flaws entered KEV on June 9, September 4, September 9 and November 10, 2026
- [ ] **Browser extensions audited** — remove any you don't actively use
  - Chrome: chrome://extensions
  - Edge: edge://extensions
  - Each extension is a potential attack vector
- [ ] **Password saving in browsers disabled** if using a password manager (avoid duplicate credential stores)
- [ ] **Pop-up blocker enabled**
- [ ] **Safe Browsing / SmartScreen enabled**

### Office Security

- [ ] **Macro execution disabled by default** — macros are a long-standing way to deliver malware
  - Group Policy: User Configuration → Administrative Templates → Microsoft Office → Security Settings → VBA Macro Notification → Disable all macros except digitally signed
  - Or per-app: File → Options → Trust Center → Macro Settings → Disable all macros with notification
- [ ] **Protected View enabled** for files from the internet
- [ ] **Block macros from running in Office files from the internet** (current Microsoft 365 versions of Office do this by default)

### Software Inventory

- [ ] **Audit installed software** — remove anything that shouldn't be there
  ```powershell
  Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | 
    Select-Object DisplayName, DisplayVersion, Publisher, InstallDate | 
    Sort-Object DisplayName | Format-Table -AutoSize
  ```
- [ ] **Remove unused software** — every installed application is attack surface
- [ ] **No unauthorized remote access tools** (TeamViewer, AnyDesk, LogMeIn) unless IT-approved

---

## 7. Network Settings

- [ ] **Network profile set correctly** — office network should be Private, everything else Public
  ```powershell
  Get-NetConnectionProfile | Select-Object Name, NetworkCategory
  ```
- [ ] **SMBv1 disabled** (legacy protocol with known vulnerabilities — WannaCry used SMBv1)
  ```powershell
  # Check SMBv1 status
  Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol
  
  # Disable SMBv1 (an old copier that scans to a shared folder may need it; replace or reconfigure the copier)
  Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
  ```
- [ ] **DNS set to filtered provider** if not handled by network firewall (not on domain-joined PCs, which must use the domain's DNS)
  - Cloudflare for Families: 1.1.1.2 (malware blocking)
  - Quad9: 9.9.9.9 (malware blocking)
- [ ] **Wi-Fi set to "forget" networks automatically** — don't auto-connect to networks you've joined once

---

## 8. Logging and Monitoring

- [ ] **PowerShell script block logging enabled** (catches malicious PowerShell — the most common post-exploitation tool)
  ```powershell
  # Enable via Group Policy:
  # Computer Configuration → Administrative Templates → Windows Components → 
  # Windows PowerShell → Turn on PowerShell Script Block Logging → Enabled
  ```
- [ ] **Windows Event Forwarding** configured to send security logs to a central location (if you have multiple machines)
- [ ] **Audit logon events enabled**
  ```powershell
  # Enable via Local Security Policy or Group Policy:
  # Security Settings → Local Policies → Audit Policy → 
  # Audit logon events → Success, Failure
  ```
- [ ] **Check for unusual scheduled tasks**
  ```powershell
  Get-ScheduledTask | Where-Object {$_.State -ne "Disabled"} | 
    Select-Object TaskName, TaskPath, State | Format-Table -AutoSize
  ```

---

## 9. Physical Security

Often overlooked, always relevant:

- [ ] **BIOS/UEFI password set** (prevents boot device changes). Record it in your password manager; losing it can mean a trip to the manufacturer
- [ ] **Secure Boot enabled** (prevents bootkit malware)
  ```powershell
  Confirm-SecureBootUEFI
  # Must return True
  ```
- [ ] **2023 Secure Boot certificates installed** — "Secure Boot is on" is no longer enough. Microsoft's 2011 certificates expired between June and October 2026. A PC without the 2023 ones still starts and updates, but gets no new boot-level protections ([Microsoft](https://support.microsoft.com/en-us/servicing/os/secure-boot/2025/06/windows-secure-boot-certificate-expiration-and-ca-updates))
  ```powershell
  # Run as Administrator
  [System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI -Name db).Bytes) -match "Windows UEFI CA 2023"
  # Should return True
  ```
  If it returns False: install all Windows updates, then the PC maker's firmware update. **Do not turn Secure Boot off.** Have your BitLocker recovery key at hand before any firmware change.
- [ ] **USB boot disabled** in BIOS (prevents boot-from-USB attacks)
- [ ] **Laptop cable locks** for machines in shared/public spaces
- [ ] **Screen privacy filters** for machines handling sensitive data in open environments

---

## 10. Mythos-Specific Concerns

Microsoft was a Glasswing founding partner; the program was [folded into Anthropic's Cyber Verification Program on October 6, 2026](https://www.anthropic.com/news/cyber-verification-program). What 2026 showed:

- Emergency patches outside the monthly cycle do happen (December 10, 2026, for IIS), so leave automatic updates on
- Microsoft had the most new entries of any vendor in the [CISA KEV catalog](https://www.cisa.gov/known-exploited-vulnerabilities-catalog) between April 23 and December 28, 2026: 27
- Edge is built on Chromium, so Chrome fixes usually apply to it too

But:

- Windows patches fix the **code**. Your **configuration** is yours.
- A fully patched Windows machine with no BitLocker, no firewall, local admin for every user, and macros enabled is still trivially compromisable
- The patches protect you from the vulnerability. Your configuration determines whether you're exposed to exploitation.

---

## Quick Wins (Do Today)

1. Run `Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 1` — when was the last update?
2. Run `Get-BitLockerVolume` — is your drive encrypted?
3. Run `Get-MpComputerStatus` — is real-time protection on? Tamper protection on?
4. Run `Get-NetFirewallProfile` — is the firewall on for all profiles?
5. Disable macros in Office — one Group Policy or per-app setting

---

*This guide covers Windows 11. Windows 10 reached end of support on October 14, 2025; if you're still on it, enroll in ESU today and plan the upgrade.*
