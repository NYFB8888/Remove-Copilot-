# ================================
# Windows 11 Pro 25H2
# Nuke Copilot as hard as Windows allows
# Run in elevated PowerShell
# ================================

Write-Host "=== Disabling and removing Copilot (system-wide) ==="

# 1) Turn off Windows Copilot via policy (machine + user)
$wcLM = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"
$wcCU = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot"

New-Item -Path $wcLM -Force | Out-Null
New-Item -Path $wcCU -Force | Out-Null

Set-ItemProperty -Path $wcLM -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord
Set-ItemProperty -Path $wcCU -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord

# 2) Use new RemoveMicrosoftCopilotApp policy (25H2+)
# This tells Windows to uninstall the consumer Copilot app when conditions are met
$sysPolicies = "HKLM:\SOFTWARE\Policies\Microsoft\Windows"
New-Item -Path $sysPolicies -Name "RemoveMicrosoftCopilotApp" -Force | Out-Null
Set-ItemProperty -Path "$sysPolicies\RemoveMicrosoftCopilotApp" -Name "Enabled" -Value 1 -Type DWord

# 3) Uninstall Copilot Appx for all users (consumer app)
Write-Host "Removing Copilot Appx packages for all users..."
Get-AppxPackage -AllUsers -Name "*Copilot*" | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue

# 4) Remove provisioned Copilot so it won't install for new users
Write-Host "Removing provisioned Copilot packages..."
Get-AppxProvisionedPackage -Online |
    Where-Object { $_.DisplayName -like "*Copilot*" } |
    Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

# 5) Hide Copilot button on taskbar (current user)
Write-Host "Hiding Copilot taskbar button..."
New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force | Out-Null
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowCopilotButton" -Value 0 -Type DWord

# 6) Disable Copilot in Microsoft Edge via policy
Write-Host "Disabling Copilot in Microsoft Edge..."
$edgePol = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
New-Item -Path $edgePol -Force | Out-Null

# Sidebar off
Set-ItemProperty -Path $edgePol -Name "HubsSidebarEnabled" -Value 0 -Type DWord

# Copilot-specific switches (names used in current policy sets)
Set-ItemProperty -Path $edgePol -Name "CopilotEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $edgePol -Name "ShowCopilotButton" -Value 0 -Type DWord -ErrorAction SilentlyContinue

Write-Host "=== Done. Reboot Windows and restart Edge to apply everything. ==="
