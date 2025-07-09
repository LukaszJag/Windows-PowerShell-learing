Get-WmiObject Win32_LogicalDisk -comp $env:COMPUTERNAME -filter "drivetype=3" | Where { ($_.FreeSpace / $_.Size) -lt .1 } | Select -Property DeviceID,FreeSpace,Size

Read-Host -Prompt "Press Enter to exit"
Read-Host -Prompt "Press Enter to exit"