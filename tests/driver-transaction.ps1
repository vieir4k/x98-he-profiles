$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path $PSScriptRoot) 'Driver-Transaction.ps1')
$root = Join-Path ([IO.Path]::GetTempPath()) ('x98-transaction-test-'+[guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($root)
$pending = Join-Path $root 'pending'
$a = Join-Path $root 'original.txt'
$b = Join-Path $root 'new.txt'
[IO.File]::WriteAllText($a,'previous')
$oldHash = Get-X98Hash $a
$targets = [ordered]@{'original.txt'=$a;'new.txt'=$b}
$desired = [ordered]@{'original.txt'=[Text.Encoding]::UTF8.GetBytes('changed');'new.txt'=[Text.Encoding]::UTF8.GetBytes('new')}
$realSet = (Get-Command Set-X98File).ScriptBlock
$script:failOnce = $true
function Set-X98File([string]$Path,[byte[]]$Bytes) {
    if ($Path -eq $b -and $Bytes -and $script:failOnce) {
        $script:failOnce=$false
        throw 'Falha simulada entre arquivos'
    }
    & $realSet $Path $Bytes
}
$failed = $false
try { Invoke-X98PatchTransaction $targets $pending $desired }
catch { $failed = $_.Exception.Message -match 'simulada' }
if (!$failed -or (Get-X98Hash $a) -ne $oldHash -or (Test-Path $b) -or (Test-Path $pending)) { throw 'Rollback automático inválido' }

# Recreate the on-disk state immediately after a process dies mid-write.
[void][IO.Directory]::CreateDirectory($pending)
Copy-Item -LiteralPath $a -Destination (Join-Path $pending '0.backup')
$ledger = @{Schema=1;Files=@(
    @{Path='original.txt';Ordinal=0;Hash=$oldHash},
    @{Path='new.txt';Ordinal=1;Hash=$null}
)}
$ledger | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $pending 'before.json') -Encoding utf8
Set-X98File $a $desired['original.txt']
Set-X98File $b $desired['new.txt']
Restore-X98PatchTransaction $targets $pending
Restore-X98PatchTransaction $targets $pending
if ((Get-X98Hash $a) -ne $oldHash -or (Test-Path $b)) { throw 'Recuperação após reinício inválida' }

# Windows PowerShell 5.1 could write an empty object for a file that did not exist.
[void][IO.Directory]::CreateDirectory($pending)
Copy-Item -LiteralPath $a -Destination (Join-Path $pending '0.backup')
$ledger.Files[1].Hash = @{}
$ledger | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $pending 'before.json') -Encoding utf8
Set-X98File $b $desired['new.txt']
Restore-X98PatchTransaction $targets $pending
if ((Get-X98Hash $a) -ne $oldHash -or (Test-Path $b) -or (Test-Path $pending)) { throw 'Recuperação do registro legado inválida' }

Invoke-X98PatchTransaction $targets $pending $desired
if ([IO.File]::ReadAllText($a) -ne 'changed' -or [IO.File]::ReadAllText($b) -ne 'new') { throw 'Confirmação inválida' }
'PASS - installation failure rollback, interrupted process recovery, retry, committed hashes'
