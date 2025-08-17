function Get-MachineInfo{
	Param(
	   	[string[]]$ComputerName,
        [string]$LogFailuresToPath,
        [string]$Protocol = "Wsman",
        [switch]$ProtocolFallback
	)
}