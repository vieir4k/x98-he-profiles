param(
    [string]$DriverDirectory = (Join-Path $env:LOCALAPPDATA 'Programs/Attack Shark Driver v4'),
    [string]$OutputPath,
    [switch]$CheckVendorInterface
)
$ErrorActionPreference = 'Stop'

function Get-ConnectedX98Interfaces {
    $native = @(Get-CimInstance Win32_Process -Filter "Name = 'Attack Shark Driver v4.exe' OR Name LIKE 'iot[_]driver%.exe'")
    if ($native.Count) { throw 'Feche o Attack Shark Driver e o auxiliar antes de iniciar.' }
    @(Get-CimInstance Win32_PnPEntity -Filter 'Present = TRUE' |
        Where-Object PNPDeviceID -match '(?i)VID_3151&PID_5029(?=&|\\|$)')
}

$before = @(Get-ConnectedX98Interfaces)
if (!$before.Count) { throw 'O dispositivo 3151:5029 não está enumerado no Windows.' }
$runtime = Get-Item -LiteralPath (Join-Path $DriverDirectory 'Attack Shark Driver v4.exe')
if ($runtime.VersionInfo.ProductVersion -ne '3.1.12.0') { throw 'Runtime diferente do driver 3.1.12 homologado.' }

$temp = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd([IO.Path]::DirectorySeparatorChar)
$root = Join-Path $temp ('x98-protected-start-' + [guid]::NewGuid().ToString('N'))
$entry = Join-Path $root 'resources/app'
[void][IO.Directory]::CreateDirectory($entry)
# Copy the Chromium/Electron runtime only. Do not copy the vendor resources/app or any helper.
$binary = Join-Path $root 'X98 Protected Start.exe'
Copy-Item -LiteralPath $runtime.FullName -Destination $binary
foreach ($dependency in Get-ChildItem -LiteralPath $DriverDirectory -File) {
    if ($dependency.Extension -in @('.dll','.pak','.dat','.bin') -or $dependency.Name -eq 'vk_swiftshader_icd.json') {
        Copy-Item -LiteralPath $dependency.FullName -Destination $root
    }
}
Copy-Item -LiteralPath (Join-Path $DriverDirectory 'locales') -Destination $root -Recurse
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'main.cjs'),(Join-Path $PSScriptRoot 'guard.cjs'),(Join-Path $PSScriptRoot 'interface.cjs') -Destination $entry
Set-Content -LiteralPath (Join-Path $entry 'package.json') -Encoding UTF8 -Value '{"name":"x98-protected-start","version":"1.0.0","main":"main.cjs"}'
$entryNames = @(Get-ChildItem -LiteralPath $entry -Recurse -File | Sort-Object Name | ForEach-Object Name)
if (($entryNames -join ',') -ne 'guard.cjs,interface.cjs,main.cjs,package.json') { throw 'Conteúdo inesperado no pacote isolado.' }
if ($CheckVendorInterface) {
    $dist = Get-Item -LiteralPath (Join-Path $DriverDirectory 'resources/app/dist')
    $assets = @($dist) + @(Get-ChildItem -LiteralPath $dist.FullName -Recurse -Force)
    if ($assets | Where-Object {
        ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        (!$_.PSIsContainer -and $_.Extension -notin @('.html','.css','.js','.mjs','.png','.gif','.svg','.ttf','.otf'))
    }) { throw 'A interface contém links ou arquivos fora do conjunto permitido.' }
    Copy-Item -LiteralPath $dist.FullName -Destination (Join-Path $entry 'renderer') -Recurse
}

$process = Start-Process -FilePath $binary -WorkingDirectory $root -WindowStyle Hidden -PassThru
if (!$process.WaitForExit(20000)) {
    throw "A sessão protegida não concluiu. O processo isolado não contém o driver nem o auxiliar. Pasta: $root."
}
if ($process.ExitCode -ne 0) {
    $errorFile = Join-Path $root 'protected-start-error.txt'
    if (Test-Path -LiteralPath $errorFile) { throw (Get-Content $errorFile -Raw) }
    throw "O executável isolado retornou código $($process.ExitCode). Pasta: $root"
}
$result = Get-Content -LiteralPath (Join-Path $root 'protected-start-result.json') -Raw | ConvertFrom-Json
$after = @(Get-ConnectedX98Interfaces)
if ($after.Count -ne $before.Count -or (Compare-Object ($before.PNPDeviceID|Sort-Object) ($after.PNPDeviceID|Sort-Object))) {
    throw 'A enumeração do teclado mudou durante o teste.'
}
if (!$result.protectedWindowLoaded -or $result.normalDriverLoaded -or $result.hidQueries -ne 0 -or
    !$result.sandbox -or !$result.contextIsolation -or $result.nodeIntegration -or
    $result.devicePermission -ne 'deny' -or $result.deviceSelection -ne 'deny') {
    throw 'As garantias da janela protegida não foram observadas.'
}
if ($CheckVendorInterface -and (!$result.isolatedInterface.children -or $result.isolatedInterface.permittedDevices -ne 0 -or
    $result.isolatedInterface.domContentLoadedMs -le 0 -or $result.readyMs -le 0)) {
    throw 'A interface da candidata não satisfez o teste de isolamento.'
}
$result | Add-Member -NotePropertyName interfacesBefore -NotePropertyValue $before.Count
$result | Add-Member -NotePropertyName interfacesAfter -NotePropertyValue $after.Count
$result | Add-Member -NotePropertyName vendorStackObserved -NotePropertyValue $false
if ($OutputPath) {
    $result | ConvertTo-Json | Set-Content -LiteralPath $OutputPath -Encoding utf8
}
$temporaryDirectory = Get-Item -LiteralPath $root
if ($temporaryDirectory.Parent.FullName -eq $temp -and $temporaryDirectory.Name -match '^x98-protected-start-[0-9a-f]{32}$' -and
    !($temporaryDirectory.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    Remove-Item -LiteralPath $temporaryDirectory.FullName -Recurse -Force
}
$result | ConvertTo-Json
