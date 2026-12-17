$ErrorActionPreference = 'Stop'
$source = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'Indicadores-Windows.cs'
Add-Type -LiteralPath $source -ReferencedAssemblies 'System.dll','System.Windows.Forms.dll'
[X98WindowsIndicators]::RunTravel()
