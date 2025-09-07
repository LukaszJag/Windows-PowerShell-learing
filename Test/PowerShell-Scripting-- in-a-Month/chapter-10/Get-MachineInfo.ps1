function Get-MachineInfo{
	Param(
	[string[]]$ComputerName,
        [string]$LogFailuresToPath,
        [string]$Protocol = "Wsman",
        [switch]$ProtocolFallback
	)
        echo "Before loop"
        foreach($computer in $ComputerName){
                echo "in look computer name " $computer
                if ($Protocol -eq 'Dcom') {
                        $option = New-CimSessionOption -Protocol Dcom
                } else {
                        $option = New-CimSessionOption -Protocol Wsman
                }
                $session = New-CimSession -ComputerName $computer -SessionOption $option
                # Query data
                $os = Get-CimInstance -ClassName Win32_OperatingSystem -CimSession $session
                # Close session
                $session | Remove-CimSession
                echo "Session has been closed"

                # Output data
                $os | Select-Object -Property @{n='ComputerName';e={$computer}},Version,ServicePackMajorVersion

        }
}
Get-MachineInfo -ComputerName localhost
