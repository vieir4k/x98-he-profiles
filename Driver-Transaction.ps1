# Dot-sourced by the patch. Target paths come exclusively from the driver contract.
function Get-X98Hash([string]$Path) {
    if ([IO.File]::Exists($Path)) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
    return $null
}

function Assert-X98NoLink([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "O caminho do driver aponta para um link: $Path"
    }
}

function Set-X98File([string]$Path, [byte[]]$Bytes) {
    if ($null -eq $Bytes) {
        if ([IO.File]::Exists($Path)) { [IO.File]::Delete($Path) }
        return
    }
    $directory = [IO.Path]::GetDirectoryName($Path)
    [void][IO.Directory]::CreateDirectory($directory)
    $temp = Join-Path $directory ('.x98-tmp-' + [guid]::NewGuid().ToString('N'))
    try {
        $stream = [IO.File]::Open($temp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($Bytes,0,$Bytes.Length); $stream.Flush($true) }
        finally { $stream.Dispose() }
        if ([IO.File]::Exists($Path)) {
            $stream = [IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
            $stream.Dispose()
            [IO.File]::Replace($temp,$Path,[NullString]::Value)
        } else { [IO.File]::Move($temp,$Path) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}

function Restore-X98PatchTransaction($Targets,$Pending) {
    if (![IO.Directory]::Exists($Pending)) { return }
    Assert-X98NoLink $Pending
    # The atomic directory rename publishes the intent. Removing its name commits the operation.
    $ledgerPath = Join-Path $Pending 'before.json'
    Assert-X98NoLink $ledgerPath
    $ledger = Get-Content -LiteralPath $ledgerPath -Encoding UTF8 -Raw | ConvertFrom-Json
    if (($ledger.Schema -ne 1) -or @($ledger.Files).Count -ne $Targets.Count) {
        throw 'O registro de recuperação do instalador está inválido.'
    }
    $before = @{}
    foreach ($item in $ledger.Files) {
        if (!$Targets.Contains($item.Path) -or $before.ContainsKey($item.Path)) { throw 'Caminho inesperado na recuperação.' }
        $file = Join-Path $Pending ([string]$item.Ordinal + '.backup')
        if ([string]$item.Ordinal -notmatch '^\d{1,2}$') { throw 'Índice inválido na recuperação.' }
        Assert-X98NoLink $file
        # Windows PowerShell 5.1 serialized a missing hash as an empty JSON object.
        if ($item.Hash -is [pscustomobject] -and !$item.Hash.PSObject.Properties.Name -and ![IO.File]::Exists($file)) {
            $item.Hash = $null
        }
        if ($null -ne $item.Hash -and ($item.Hash -isnot [string] -or $item.Hash -notmatch '^[0-9a-f]{64}$' -or (Get-X98Hash $file) -ne $item.Hash)) {
            throw 'Uma cópia para recuperação está incompleta.'
        }
        $before[$item.Path] = $file
    }
    foreach ($item in $ledger.Files) {
        $target = $Targets[$item.Path]
        $bytes = if ($item.Hash) { [IO.File]::ReadAllBytes($before[$item.Path]) } else { $null }
        Set-X98File $target $bytes
        if ((Get-X98Hash $target) -ne $item.Hash) { throw "Não foi possível conferir a recuperação de $($item.Path)." }
    }
    [IO.Directory]::Move($Pending,($Pending+'.reverted-'+[guid]::NewGuid().ToString('N')))
    Write-Output 'Uma instalação interrompida foi revertida e verificada.'
}

function Invoke-X98PatchTransaction($Targets,$Pending,$Desired) {
    $staging = $Pending+'.stage-'+[guid]::NewGuid().ToString('N')
    [void][IO.Directory]::CreateDirectory($staging)
    $index = 0
    $files = foreach ($rel in $Targets.Keys) {
        $hash = Get-X98Hash $Targets[$rel]
        if ($hash) {
            $previous = Join-Path $staging ($index.ToString()+'.backup')
            Set-X98File $previous ([IO.File]::ReadAllBytes($Targets[$rel]))
            if ((Get-X98Hash $previous) -ne $hash) { throw "A origem de $rel mudou antes de iniciar a instalação." }
        }
        [pscustomobject]@{Path=$rel;Ordinal=$index;Hash=$hash}
        $index++
    }
    $json = @{Schema=1;Files=@($files)} | ConvertTo-Json -Depth 4
    Set-X98File (Join-Path $staging 'before.json') ([Text.Encoding]::UTF8.GetBytes($json))
    [IO.Directory]::Move($staging,$Pending)
    try {
        foreach ($rel in $Targets.Keys) {
            $bytes = $Desired[$rel]
            $expected = if ($null -ne $bytes) {
                $sha = [Security.Cryptography.SHA256]::Create()
                try { [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','') }
                finally { $sha.Dispose() }
            }
            Set-X98File $Targets[$rel] $bytes
            if ((Get-X98Hash $Targets[$rel]) -ne $expected) { throw "Falha ao conferir a gravação de $rel." }
        }
        [IO.Directory]::Move($Pending,($Pending+'.completed-'+[guid]::NewGuid().ToString('N')))
    } catch {
        Restore-X98PatchTransaction $Targets $Pending
        throw
    }
}
