param(
    [Parameter(Mandatory=$true)][string]$Copy,
    [Parameter(Mandatory=$true)][string]$BlockEvidence,
    [Parameter(Mandatory=$true)][string]$InterfaceList,
    [Parameter(Mandatory=$true)][string]$OutputPath
)
$ErrorActionPreference = 'Stop'
$proof = Get-Content -LiteralPath $BlockEvidence -Raw | ConvertFrom-Json
if ($proof.box -ne 'X98UsbHomologation' -or !$proof.observedInSandbox -or $proof.accessDenied -ne 48 -or
    $proof.openHandles -ne 0 -or $proof.restrictDevices -or $proof.explicitRules -ne 20) {
    throw 'A evidência do bloqueio não cobre a caixa de homologação.'
}
$capture = @{
    ReadPhysical = $true
    SandboxCopy = $Copy
    ValidatedRulesSha256 = $proof.rulesSha256
    ValidatedInterfaceList = $InterfaceList
    OutputPath = $OutputPath
}
& (Join-Path $PSScriptRoot 'Capture.ps1') @capture
node (Join-Path $PSScriptRoot 'publish.mjs') $Copy $OutputPath
if ($LASTEXITCODE) { throw 'A captura foi salva, mas a cópia ainda não recebeu a atualização.' }
