param(
    [string]$OutputPath,
    [string]$CompilerPackage
)
$ErrorActionPreference = 'Stop'
$source = Split-Path $PSScriptRoot -Parent
$release = Import-PowerShellDataFile -LiteralPath (Join-Path $source 'Release.psd1')
if ($release.Version -notmatch '^\d+\.\d+\.\d+$' -or $release.Channel -notmatch '^(stable|rc\.\d+)$') {
    throw 'Versão ou canal inválido em Release.psd1.'
}
$label = if ($release.Channel -eq 'stable') { $release.Version } else { "$($release.Version)-$($release.Channel)" }
if (!$OutputPath) { $OutputPath = Join-Path $source "dist/X98-HE-Setup-$label.exe" }
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($output))
$staging = Join-Path ([IO.Path]::GetTempPath()) ('x98-build-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($staging)
try {
    if (!$CompilerPackage) {
        $package = 'microsoft.net.compilers.toolset'
        $version = $release.CompilerVersion
        $CompilerPackage = Join-Path $staging 'compiler.nupkg'
        Invoke-WebRequest -UseBasicParsing -Uri "https://api.nuget.org/v3-flatcontainer/$package/$version/$package.$version.nupkg" -OutFile $CompilerPackage -TimeoutSec 60
    }
    if ((Get-FileHash -LiteralPath $CompilerPackage -Algorithm SHA256).Hash -ne $release.CompilerPackageSha256) {
        throw 'O pacote do compilador diverge do SHA-256 fixado em Release.psd1.'
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($CompilerPackage,(Join-Path $staging 'toolset'))
    $compiler = Join-Path $staging 'toolset/tasks/net472/csc.exe'
    $framework = Join-Path $env:WINDIR 'Microsoft.NET/Framework/v4.0.30319'
    $references = 'mscorlib.dll','System.dll','System.Core.dll','System.Windows.Forms.dll','System.Drawing.dll'
    foreach ($reference in $references) {
        if (!(Test-Path -LiteralPath (Join-Path $framework $reference))) { throw 'Instale o .NET Framework 4.8 para compilar.' }
    }

    $payload = 'Instalar-Perfis.ps1','Driver-Transaction.ps1','Release.psd1','perfis.mjs','interface.css','X98-Visuals.zip','Attack-Shark.svg','Indicadores-Windows.cs'
    $versionFile = Join-Path $staging 'Version.cs'
    $manifest = Join-Path $staging 'Patch-SHA256.psd1'
    $utf8 = New-Object Text.UTF8Encoding($true)
    [IO.File]::WriteAllText($versionFile,@"
[assembly: System.Reflection.AssemblyFileVersion("$($release.Version).0")]
[assembly: System.Reflection.AssemblyVersion("$($release.Version).0")]
[assembly: System.Reflection.AssemblyInformationalVersion("$label")]
"@,$utf8)
    $manifestLines = @(foreach ($file in $payload) {
        $target=Join-Path $staging $file
        Copy-Item -LiteralPath (Join-Path $source $file) -Destination $target
        if (!$file.EndsWith('.zip')) {
            $content=[IO.File]::ReadAllText($target).Replace([string][char]13+[char]10,[string][char]10).Replace([string][char]10,[string][char]13+[char]10)
            $payloadEncoding=New-Object Text.UTF8Encoding(($file.EndsWith('.ps1') -or $file.EndsWith('.psd1')))
            [IO.File]::WriteAllText($target,$content,$payloadEncoding)
        }
        "    '$file' = '$((Get-FileHash -LiteralPath $target).Hash)'"
    })
    [IO.File]::WriteAllText($manifest,("@{"+[char]10+($manifestLines -join [char]10)+[char]10+"}"+[char]10),$utf8)

    $compiled = Join-Path $staging 'X98-HE-Setup.exe'
    $arguments = @('/nologo','/noconfig','/nostdlib+','/deterministic+','/debug-','/optimize+','/target:winexe','/platform:anycpu','/codepage:65001',
        "/pathmap:$staging=/_build,$source=/_source","/win32manifest:$PSScriptRoot\Setup.manifest","/out:$compiled",
        "$PSScriptRoot\Setup.cs",$versionFile)
    foreach($reference in $references) { $arguments += "/reference:$(Join-Path $framework $reference)" }
    foreach($file in @($payload)+@('Patch-SHA256.psd1')) {
        $arguments += "/resource:$(Join-Path $staging $file),$file"
    }
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0) { throw 'A compilação do instalador falhou.' }
    Copy-Item -LiteralPath $compiled -Destination $output -Force
    [IO.File]::WriteAllText($output+'.sha256',((Get-FileHash -LiteralPath $output).Hash+"  "+[IO.Path]::GetFileName($output)+[char]10))
    $output
} finally {
    [IO.Directory]::Delete($staging,$true)
}
