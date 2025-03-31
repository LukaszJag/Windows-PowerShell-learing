<#
.SYNOPSIS
Get-PhysicalAdapters display physical network adapters and few information about them.

.DESCRIPTION
Get-PhysicalAdapters display physical network adapters and them MACAddress, AdapterType, DeviceID, Name, Speed

.PARAMETER computername
The computer name, or names, to query. q: Localhost.

.EXAMPLE
get-wmiobject win32_networkadapter -computername localhost | where { $_.PhysicalAdapter } | 
select MACAddress,AdapterType,DeviceID,Name,Speed
#>


param (
	[Parameter(Mandatory=$True)]
	[Alias('hostname')]
	[string]$computername
)

get-wmiobject win32_networkadapter -computername $computername | where { $_.PhysicalAdapter } | 
select MACAddress,AdapterType,DeviceID,Name,Speed