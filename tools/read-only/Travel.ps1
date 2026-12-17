[CmdletBinding()]
param([switch]$ReadPhysical)

$ErrorActionPreference = 'Stop'
Add-Type -Path (Join-Path $PSScriptRoot 'Capture.cs')
$fixture = [X98ReadOnly.Capture]::TestTravel()
if (!$ReadPhysical) {
    ConvertTo-Json -InputObject $fixture -Depth 5 -Compress
    return
}

$send = [Action[int,int[],int[],int]]{
    param($slot,$actuation,$live,$elapsed)
    $frame = @{ schema=1; model=2964; firmware=0x0502; source='physical'; slot=$slot; actuation=$actuation; live=$live; ms=$elapsed }
    [Console]::Out.WriteLine((ConvertTo-Json -InputObject $frame -Depth 3 -Compress))
    [Console]::Out.Flush()
}
$ready = [Action]{ [Console]::Error.WriteLine('CURSO_ATIVO'); [Console]::Error.Flush() }
$requests = [X98ReadOnly.Capture]::CaptureTravel($send, $ready)
[Console]::Error.WriteLine("CURSO_ENCERRADO $requests")
