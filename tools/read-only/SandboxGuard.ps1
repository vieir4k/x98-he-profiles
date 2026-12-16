function Assert-X98SandboxRules([string]$RulesSha256, [string]$InterfaceList) {
    $root = Join-Path $env:ProgramFiles 'Sandboxie-Plus'
    $ini = Join-Path $root 'SbieIni.exe'
    $dll = Join-Path $root 'SbieDll.dll'
    foreach ($file in $ini,$dll) {
        $signature = Get-AuthenticodeSignature -LiteralPath $file
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'NOVASYNC LABS PTE\. LTD\.') {
            throw 'Assinatura do Sandboxie não reconhecida.'
        }
    }
    $box = 'X98UsbHomologation'
    $rules = @(& $ini query $box ClosedFilePath | Sort-Object)
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes(($rules -join "`n"))))
    if ($rules.Count -ne 20 -or $hash -ne $RulesSha256 -or @(& $ini query GlobalSettings DisableMitigationClearing) -notcontains 'y') {
        throw 'O bloqueio do Sandboxie não corresponde às regras validadas.'
    }
    foreach ($key in 'OpenFilePath','OpenPipePath','NormalFilePath','BreakoutProcess','BreakoutFolder','BreakoutDocument') {
        if (@(& $ini query $box $key).Count) { throw "Exceção inesperada na caixa: $key" }
    }
    $nodes = @(Get-CimInstance Win32_PnPEntity -Filter 'Present = TRUE' |
        Where-Object PNPDeviceID -match '(?i)VID_3151&PID_5029(?=&|\\|$)')
    $interfaces = @(foreach ($node in $nodes) {
        $lines = & pnputil /enum-devices /instanceid $node.PNPDeviceID /interfaces
        if ($LASTEXITCODE) { throw 'Falha ao enumerar interfaces do X98 HE.' }
        [regex]::Matches(($lines -join "`n"),'\\\\\?\\[^\s]+') | ForEach-Object Value
    })
    $interfaces = @($interfaces | Where-Object { $_ -match '(?i)vid_3151&pid_5029' } | Sort-Object -Unique)
    $knownPaths = @(Get-Content -LiteralPath $InterfaceList)
    if ($interfaces.Count -ne 12 -or $knownPaths.Count -ne 12 -or
        (Compare-Object $knownPaths $interfaces) -or
        ($interfaces | Where-Object { ('\??\' + $_.Substring(4)) -notin $rules })) {
        throw 'As interfaces presentes não coincidem com os caminhos bloqueados.'
    }
}

function New-X98SandboxGuard([string]$Copy, [string]$RulesSha256, [string]$InterfaceList) {
    Assert-X98SandboxRules -RulesSha256 $RulesSha256 -InterfaceList $InterfaceList
    $dll = Join-Path $env:ProgramFiles 'Sandboxie-Plus/SbieDll.dll'
    if (!('X98RefreshSandbox' -as [type])) {
        Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class X98RefreshSandbox {
    [DllImport(@"$dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    private static extern int SbieApi_QueryProcess(IntPtr pid, StringBuilder box, IntPtr image, IntPtr sid, IntPtr session);
    public static bool IsContained(int processId) {
        var box = new StringBuilder(34);
        return SbieApi_QueryProcess(new IntPtr(processId),box,IntPtr.Zero,IntPtr.Zero,IntPtr.Zero) == 0
            && box.ToString() == "X98UsbHomologation";
    }
}
"@
    }
    $expected = Join-Path (Resolve-Path -LiteralPath $Copy).Path 'Attack Shark Driver v4.exe'
    if ($expected -notmatch '[\\/]x98-read-only-physical[\\/]' -or !(Test-Path -LiteralPath $expected -PathType Leaf)) {
        throw 'Caminho da cópia física de teste inválido.'
    }
    $known = [Collections.Generic.HashSet[int]]::new()
    foreach ($process in Get-Process -Name 'Attack Shark Driver v4' -ErrorAction SilentlyContinue) {
        if ($process.Path -ne $expected -or ![X98RefreshSandbox]::IsContained($process.Id)) {
            throw 'A cópia esperada não é a única instância do desktop.'
        }
        [void]$known.Add($process.Id)
    }
    if (!$known.Count) { throw 'Abra a cópia de ensaio antes de capturar.' }
    [Func[int,bool]] {
        param($processId)
        $known.Contains($processId) -and [X98RefreshSandbox]::IsContained($processId)
    }.GetNewClosure()
}
