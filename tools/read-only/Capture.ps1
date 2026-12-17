param(
    [Parameter(Mandatory=$true)][string]$OutputPath,
    [switch]$ReadPhysical,
    [string]$CompleteSnapCapture,
    [string]$SandboxCopy,
    [string]$ValidatedRulesSha256,
    [string]$ValidatedInterfaceList
)
$ErrorActionPreference = 'Stop'
if ($ReadPhysical -and (Test-Path -LiteralPath $OutputPath)) {
    throw 'A saída física já existe. Selecione outro arquivo antes da captura.'
}
Add-Type -Path (Join-Path $PSScriptRoot 'Capture.cs')
$snapshot = [X98ReadOnly.Capture]::Test()
if ($CompleteSnapCapture -and !$ReadPhysical) { throw 'O complemento Snap Tap exige uma captura física anterior.' }
$guard = $null
if ($SandboxCopy -or $ValidatedRulesSha256 -or $ValidatedInterfaceList) {
    if (!$ReadPhysical -or $CompleteSnapCapture -or !$SandboxCopy -or !$ValidatedInterfaceList -or
        $ValidatedRulesSha256 -notmatch '^[0-9A-Fa-f]{64}$') {
        throw 'A leitura com a janela aberta exige a cópia física e a assinatura das regras verificadas.'
    }
    . (Join-Path $PSScriptRoot 'SandboxGuard.ps1')
    $guard = New-X98SandboxGuard -Copy $SandboxCopy -RulesSha256 $ValidatedRulesSha256 -InterfaceList $ValidatedInterfaceList
}
if ($ReadPhysical) {
    if ($CompleteSnapCapture) {
        $prior = Get-Content -LiteralPath $CompleteSnapCapture -Raw | ConvertFrom-Json -AsHashtable
        if ($prior.schema -ne 1 -or $prior.source -ne 'physical' -or $prior.requests -ne 315 -or $prior.pages.Count -ne 157 -or
            $prior.pages.Contains('he:9:0') -or $prior.pages.Contains('he:9:1')) {
            throw 'A captura anterior não corresponde ao plano sem a coluna Snap Tap.'
        }
        foreach ($key in 'identity','active','he:7:0','he:7:1') {
            if ($prior.pages[$key] -notmatch '^[A-Fa-f0-9]{128}$') { throw 'A captura anterior perdeu uma página de controle.' }
        }
        $supplement = [X98ReadOnly.Capture]::ReadPhysical($true)
        foreach ($key in 'identity','active','he:7:0','he:7:1') {
            if ($prior.pages[$key] -cne $supplement.pages[$key]) { throw 'Identidade, slot ou modos mudaram desde a primeira captura.' }
        }
        $prior.pages['he:9:0'] = $supplement.pages['he:9:0']
        $prior.pages['he:9:1'] = $supplement.pages['he:9:1']
        $prior.requests += $supplement.requests
        $snapshot = $prior
    } else {
        $snapshot = [X98ReadOnly.Capture]::ReadPhysical($false, $guard)
    }
}
if ($guard) { Assert-X98SandboxRules -RulesSha256 $ValidatedRulesSha256 -InterfaceList $ValidatedInterfaceList }
$snapshot | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $OutputPath -Encoding utf8
