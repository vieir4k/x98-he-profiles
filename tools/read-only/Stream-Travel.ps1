[CmdletBinding()]
param(
    [switch]$ObservePhysical,
    [ValidateRange(5,120)][int]$Seconds=60
)

$ErrorActionPreference = 'Stop'
Add-Type -Path (Join-Path $PSScriptRoot 'Capture.cs')
if (!$ObservePhysical) {
    if ([X98ReadOnly.Capture]::TestProfileStream()) { 'PASS: perfil ativo, consultas fixas e desligamento nas falhas simuladas.' }
    return
}

$profile = [Action[int,int[]]]{
    param($slot,$actuation)
    $data = @{ kind='profile'; model=2964; firmware=0x0502; source='physical'; slot=$slot; actuation=$actuation }
    [Console]::Out.WriteLine((ConvertTo-Json -InputObject $data -Depth 3 -Compress))
    [Console]::Out.Flush()
}
$ready = [Action]{ [Console]::Out.WriteLine('{"kind":"active"}'); [Console]::Out.Flush() }
$disabled = [Action]{ [Console]::Out.WriteLine('{"kind":"disabled"}'); [Console]::Out.Flush() }
$reads = [X98ReadOnly.Capture]::ObserveStream($profile,$ready,$disabled,$Seconds)
ConvertTo-Json -InputObject @{kind='closed'; reads=$reads} -Compress
