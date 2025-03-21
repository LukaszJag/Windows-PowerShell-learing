<#
.SYNOPSIS
exercise1.1 get disks on chosen computer filter by procent of free space
.DESCRIPTION

exercise1.1 get disks uses WMI to retrieve the Win32_LogicalDisk instances from computer.
It displays filter by procent of free space each disk's drive letter, free space, total size, and percentage of free space.

.PARAMETER computername
The computer name to query. Default: Localhost.

.PARAMETER preferdrivetype
The drive type to query. See Win32_LogicalDisk documentation for values. 3 is a fixed disk, and is the default.

.PARAMETER percentoffreespace
The percentoffreespace define maximal percent of free space on logical disk. Deafault: 10.
.EXAMPLE
Get-WmiObject Win32_LogicalDisk -comp $env:COMPUTERNAME -filter "drivetype=3" | Where { ($_.FreeSpace / $_.Size) -lt .1 } | Select -Property DeviceID,FreeSpace,Size
#>

param (
$computername = 'localhost',
$preferdrivetype = 3,
$percentoffreespace = 10
)

# Convert minimum percent free
$minpercent = $MinimumPercentFree/100

Get-WmiObject Win32_LogicalDisk -comp $computername -filter "drivetype=$preferdrivetype" |
 Where { ($_.FreeSpace / $_.Size -lt $percentoffreespace) } |
  Select -Property DeviceID,FreeSpace,Size
