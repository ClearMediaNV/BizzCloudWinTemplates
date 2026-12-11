# Copy-Item -Path '.\WindowsUpdate.ps1' -Destination "$Env:Windir\WindowsUpdate.ps1" -Force
# schtasks.exe /CREATE /RU SYSTEM /SC Weekly /MO 1 /D MON /ST 04:00 /TN CMscripts\WindowsUpdate /TR "Powershell.exe -File '$Env:Windir\WindowsUpdate.ps1'"
# WindowsUpdateService Disabled By Default

# EnableStart WindowsUpdateService
Set-Service -Name 'wuauserv' -StartupType 'Manual' ; Start-Service -Name 'wuauserv'
# Create Objects Microsoft.Update.* to Search-Download-Install Windows Updates
# Default Service = 'Windows Server Update Service' - Cfr Local GPO
$WindowsUpdateServiceManager = New-Object -ComObject 'Microsoft.Update.ServiceManager'
$WindowsUpdateSearch = New-Object -ComObject 'Microsoft.Update.Searcher'
$WindowsUpdateDownload = New-Object -ComObject 'Microsoft.Update.Downloader'
$WindowsUpdateInstall = New-Object -ComObject 'Microsoft.Update.Installer'
# Search-Download-Install Windows Updates
$J = 0
Do	{
    $J++
    $Error.Clear()
	$WindowsUpdateList = $WindowsUpdateSearch.Search( "( IsInstalled = 0 ) and ( IsHidden = 0 ) and ( Type != 'Driver' )" ).Updates
    $Error[0].Exception.HResult | ForEach-object { [Convert]::ToString( $Psitem , 16 ) }
	}
    While ( $Error -and ( $J -le 10 ) )
If	( $Error ) {
    $WindowsUpdateServiceName = ( $WindowsUpdateServiceManager.Services | Where-Object -FilterScript { $PSItem.IsDefaultAUService -eq $true } ).Name
    Write-Output " $WindowsUpdateServiceName not Reachable"
    Stop-Service -Name 'wuauserv' ; Set-Service -Name 'wuauserv' -StartupType 'Disabled'
	Return
	}
If	( $WindowsUpdateList.Count -eq 0 )
	{
	Write-Output ' No Updates Available'
	Stop-Service -Name 'wuauserv' ; Set-Service -Name 'wuauserv' -StartupType 'Disabled'
    Return
	}
	Else
		{
		$WindowsUpdateDownload.Updates = $WindowsUpdateList
		$WindowsUpdateDownload.Download()
		$WindowsUpdateInstall.Updates = $WindowsUpdateList
		$WindowsUpdateInstall.Install()
		}
# Report Windows Updates to CSV File 'c:\windows\logs\WindowsUpdate.csv'
[PSCustomObject[]]$Table = $Null
Foreach	( $Update in $WindowsUpdateList ) 
		{ $Table += [PSCustomObject] @{
    		DateTime = (Get-Date).tostring('dd-MM-yyyy HH:mm:ss')
            Title = $Update.Title
            CategoriesName = $Update.Categories._NewEnum.Name
            BundledUpdatesTitle = $Update.BundledUpdates._NewEnum.Title
            BundledUpdatesLastDeploymentChangeTime = $Update.BundledUpdates._NewEnum.LastDeploymentChangeTime
            BundledUpdatesMinDownloadSize = $Update.BundledUpdates._NewEnum.MinDownloadSize
            KBArticleIDs = $Update.KBArticleIDs
			}
		}
$Table | Select-Object -Property DateTime,Title,CategoriesName,BundledUpdatesTitle,BundledUpdatesLastDeploymentChangeTime,BundledUpdatesMinDownloadSize,KBArticleIDs | Export-Csv -Path 'c:\windows\logs\WindowsUpdate.csv' -Append -Force -NoTypeInformation
# Disable WindowsUpdateService
Set-Service -Name 'wuauserv' -StartupType 'Disabled'
# Restart Computer for applying Windows Updates
Restart-Computer -Force
#
