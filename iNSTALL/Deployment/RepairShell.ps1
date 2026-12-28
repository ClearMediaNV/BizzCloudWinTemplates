# Issue with Windows Server 2025 and Bizzcloud GuestCustomization AKA Sysprep in Computer/System Context #
# RunOnce - RepairShell
# REG.exe ADD "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce" /v "RepairShell" /t REG_SZ /d "powershell.exe -ExecutionPolicy Bypass -File C:\Install\Deployment\RepairShell.ps1" /f
# Please Run in User Context
$ProgressPreference = 'SilentContinue' 
$SystemAppList = @(
    'MicrosoftWindows.Client.CBS_cw5n1h2txyewy'
    'Microsoft.UI.Xaml.CBS_8wekyb3d8bbwe'
    'MicrosoftWindows.Client.Core_cw5n1h2txyewy'
    )
$SystemAppList | ForEach-Object { Add-AppxPackage -Register -Path "C:\Windows\SystemApps\$Psitem\appxmanifest.xml"  -DisableDevelopmentMode }
Stop-Process -Name 'sihost'
Start-Process -FilePath 'C:\Windows\explorer.exe'
#
