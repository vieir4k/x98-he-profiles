$ErrorActionPreference="Stop"
$OutputEncoding=[Text.UTF8Encoding]::new($false)
$setupExe = if ($args.Count -gt 0) { (Resolve-Path -LiteralPath $args[0]).Path }
$previousSetupExe = if ($args.Count -gt 1) { (Resolve-Path -LiteralPath $args[1]).Path }
$root=Join-Path ([IO.Path]::GetTempPath()) ('x98 fixture '+[guid]::NewGuid().ToString('N'))
$original=Join-Path $env:LOCALAPPDATA 'Programs\Attack Shark Driver v4\resources\app\perfil-x98he-original'
$dist=Join-Path $root 'dist'
$desktop=Join-Path $root 'dist-electron'
$assets=Join-Path $dist 'assets'
$js=Join-Path $dist 'js'
if (!(Test-Path -LiteralPath (Join-Path $original 'index.html'))) { throw 'Install the patch first to create the original backup.' }
"Test directory $root"
New-Item -ItemType Directory -Path $assets,$js,$desktop | Out-Null
Get-ChildItem -LiteralPath $original -Filter '*.js' -File |
 Where-Object Name -ne 'main.js' | Copy-Item -Destination $js
$mainSource=Join-Path $original 'main.js'
if(!(Test-Path -LiteralPath $mainSource)){
 $mainSource=Join-Path (Split-Path $original) 'dist-electron/main.js'
}
$main=Join-Path $desktop 'main.js'
Copy-Item -LiteralPath $mainSource -Destination $main
$mainOriginalHash=(Get-FileHash -LiteralPath $main).Hash
foreach($name in '671fea15','5d887ed4','68996278','e46f8f92'){
 if(!(Test-Path "$js/$name.js")){Copy-Item (Join-Path (Split-Path $original) "dist/js/$name.js") -Destination $js}
}
Copy-Item "$original/index.html" -Destination $dist
$origHashes=(Get-ChildItem $dist -File -Recurse | Get-FileHash).Hash
$installer=Join-Path (Split-Path $PSScriptRoot) 'Instalar-Perfis.ps1'

function Invoke-Patch([switch]$Remove, [int]$ExpectedExit = 0, [string]$Executable = $setupExe) {
 if ($Executable) {
  $action = if ($Remove) { '--restore' } else { '--install' }
  $process = Start-Process -FilePath $Executable -ArgumentList $action, ('"' + $root + '"') -WindowStyle Hidden -Wait -PassThru
  if ($process.ExitCode -ne $ExpectedExit) { throw "Setup returned $($process.ExitCode) for $action (expected $ExpectedExit)." }
 } else {
  & $installer -AppRoot $root -Remover:$Remove
 }
}

if ($setupExe) {
 $probe = Join-Path $js 'dbafaf46.js'
 $originalBytes = [IO.File]::ReadAllBytes($probe)
 [IO.File]::AppendAllText($probe, "`n// Unsupported driver fixture")
 $incompatibleHashes = (Get-ChildItem $dist -File -Recurse | Get-FileHash).Hash
 Invoke-Patch -ExpectedExit 1
 if (Compare-Object $incompatibleHashes (Get-ChildItem $dist -File -Recurse | Get-FileHash).Hash) { throw 'Incompatible files were changed.' }
 [IO.File]::WriteAllBytes($probe, $originalBytes)
}

if ($previousSetupExe) {
 Invoke-Patch -Executable $previousSetupExe
 Write-Output 'Previous release installed on the test fixture.'
}

Invoke-Patch
$mainPatchedHash=(Get-FileHash -LiteralPath $main).Hash
if ($mainPatchedHash -eq $mainOriginalHash) { throw 'Startup patch was not installed.' }
node --check $main
if ($LASTEXITCODE) { throw 'Invalid desktop entry point.' }
$files=Get-ChildItem $dist -File -Recurse
$hashes=($files|Get-FileHash).Hash
foreach($file in Get-ChildItem $js -File){
  Get-Content $file.FullName -Raw -Encoding UTF8 |node --input-type=module --check
  if($LASTEXITCODE){throw "Invalid module $file"}
}
Invoke-Patch
if(Compare-Object $hashes ($files|Get-FileHash).Hash){throw 'Reinstall mismatch'}
if ((Get-FileHash -LiteralPath $main).Hash -ne $mainPatchedHash) { throw 'Startup patch changed on reinstall.' }
Invoke-Patch -Remove
$before=$origHashes
$after=(Get-ChildItem $dist -File -Recurse|Get-FileHash).Hash
if(Compare-Object $before $after){throw 'Rollback mismatch'}
if ((Get-FileHash -LiteralPath $main).Hash -ne $mainOriginalHash) { throw 'Startup rollback mismatch.' }
"PASS - $($files.Count) files checked, $($after.Count) originals restored"
