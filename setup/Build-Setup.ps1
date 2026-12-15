param(
    [string]$Version = '1.1.1',
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\dist\X98-HE-Profiles-Setup.exe')
)

$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw 'Use a three-part version, for example 1.1.0.' }

$framework = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319'
$compiler = Join-Path $framework 'csc.exe'
if (!(Test-Path -LiteralPath $compiler)) { throw 'The Windows .NET Framework C# compiler was not found.' }

$source = Split-Path $PSScriptRoot -Parent
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($output))
$staging = Join-Path ([IO.Path]::GetTempPath()) ('x98-build-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($staging)
try {
    $versionFile = Join-Path $staging 'Version.cs'
    [IO.File]::WriteAllText($versionFile, @"
[assembly: System.Reflection.AssemblyFileVersion("$Version.0")]
[assembly: System.Reflection.AssemblyVersion("$Version.0")]
[assembly: System.Reflection.AssemblyInformationalVersion("$Version")]
"@)
    $arguments = @(
        '/nologo', '/target:winexe', '/platform:anycpu', '/optimize+', '/codepage:65001'
        '/reference:System.Windows.Forms.dll', '/reference:System.Drawing.dll'
        "/win32manifest:$PSScriptRoot\Setup.manifest", "/out:$output"
        "$PSScriptRoot\Setup.cs", $versionFile
    )
    foreach ($file in 'Instalar-Perfis.ps1', 'perfis.mjs', 'interface.css') {
        $arguments += "/resource:$(Join-Path $source $file),$file"
    }
    & $compiler @arguments
    if ($LASTEXITCODE -ne 0) { throw 'Failed to build the setup executable.' }
    $output
} finally {
    Remove-Item -LiteralPath $versionFile -Force -ErrorAction SilentlyContinue
    [IO.Directory]::Delete($staging)
}
