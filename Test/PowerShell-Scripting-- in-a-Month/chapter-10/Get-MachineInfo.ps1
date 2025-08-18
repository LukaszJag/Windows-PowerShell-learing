function Get-MachineInfo{
	Param(
	[string[]]$ComputerName,
        [string]$LogFailuresToPath,
        [string]$Protocol = "Wsman",
        [switch]$ProtocolFallback
	)
        foreach($computer in $ComputerName){
                if ($Protocol -eq 'Dcom') {
                        $option = New-CimSessionOption -Protocol Dcom
                } else {
                        $option = New-CimSessionOption -Protocol Wsman
                }
                $session = New-CimSession -ComputerName $computer -SessionOption $option
                $os = Get-CimInstance -ClassName Win32_OperatingSystem -CimSession $session

                $session | Remove-CimSession

                $os | Select-Object -Property @{n='ComputerName';e={$computer}},Version,ServicePackMajorVersion
                echo "script finish work"
        }
}