#Get-PhysicalAdapters-book-version.ps1
<#
.Synopsis
Get physical network adapters
.Description
Display all physical adapters from the Win32_NetworkAdapter class.
.Parameter Computername
The name of the computer to check.
.Example
PS C:\> c:\scripts\Get-PhysicalAdapters -computer SERVER01
#>
[cmdletbinding()]
Param (
	[Parameter(Mandatory=$True,HelpMessage="Enter a computername to query")]
	[alias('hostname')]
	[string]$Computername
)

Write-Verbose "Pobieranie informacji o kartach sieciowych z komputera $computername"
Get-Wmiobject -class win32_networkadapter -computername $computername |	where { $_.PhysicalAdapter } | select MACAddress,AdapterType,DeviceID,Name,Speed
Write-Verbose "Koniec działania skryptu."