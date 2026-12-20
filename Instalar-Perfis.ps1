param(
    [string]$AppRoot = (Join-Path $env:LOCALAPPDATA 'Programs\Attack Shark Driver v4\resources\app'),
    [switch]$Remover,
    [switch]$Recuperar
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = New-Object Text.UTF8Encoding($false)
Import-Module -Name (Join-Path $PSHOME 'Modules/Microsoft.PowerShell.Utility/Microsoft.PowerShell.Utility.psd1') -ErrorAction Stop
Import-Module -Name (Join-Path $PSHOME 'Modules/Microsoft.PowerShell.Management/Microsoft.PowerShell.Management.psd1') -ErrorAction Stop
$AppRoot = [IO.Path]::GetFullPath($AppRoot)
$release = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'Release.psd1')
$releaseDisplay = if ($release.Channel -eq 'stable') { $release.Version } else { "$($release.Version)-$($release.Channel)" }
$encode = New-Object System.Text.UTF8Encoding($false)
. (Join-Path $PSScriptRoot 'Driver-Transaction.ps1')
$packageManifest = Join-Path $PSScriptRoot 'Patch-SHA256.psd1'
if (Test-Path -LiteralPath $packageManifest) {
    $expectedPackage = Import-PowerShellDataFile -LiteralPath $packageManifest
    foreach ($file in 'Instalar-Perfis.ps1','Driver-Transaction.ps1','Release.psd1','perfis.mjs','interface.css','X98-Visuals.zip','Attack-Shark.svg','Indicadores-Windows.cs') {
        if (!$expectedPackage.ContainsKey($file) -or (Get-X98Hash (Join-Path $PSScriptRoot $file)) -ne $expectedPackage[$file]) {
            throw "O pacote de instalação está incompleto ou foi alterado: $file."
        }
    }
}
if ($Remover -and $Recuperar) { throw 'Escolha remover ou recuperar a instalação interrompida.' }

$indexPath = Join-Path $AppRoot 'dist\index.html'
$bundlePath = Join-Path $AppRoot 'dist\js\index.b078bf5f.js'
$fnPath = Join-Path $AppRoot 'dist\js\67e4ec02.js'
$keyboardPath = Join-Path $AppRoot 'dist\js\dbafaf46.js'
$lightingPath = Join-Path $AppRoot 'dist\js\9a7b8830.js'
$communityPath = Join-Path $AppRoot 'dist\js\d55224a4.js'
$geometryPath = Join-Path $AppRoot 'dist\js\3ce44458.js'
$keyboardRtPath = Join-Path $AppRoot 'dist\js\4bd6fab6.js'
$featurePath = Join-Path $AppRoot 'dist\js\perfis-x98he.mjs'
$stylePath = Join-Path $AppRoot 'dist\assets\perfis-x98he.css'
$desktopRelative = 'dist-electron/main.js'
$desktopPath = Join-Path $AppRoot $desktopRelative
$backupPath = Join-Path $AppRoot 'perfil-x98he-original'
$originalDesktop = Join-Path $backupPath 'main.js'
$originalIndex = Join-Path $backupPath 'index.html'
$originalBundle = Join-Path $backupPath 'index.b078bf5f.js'
$originalFn = Join-Path $backupPath '67e4ec02.js'
$originalKeyboard = Join-Path $backupPath 'dbafaf46.js'
$originalLighting = Join-Path $backupPath '9a7b8830.js'
$originalCommunity = Join-Path $backupPath 'd55224a4.js'
$originalGeometry = Join-Path $backupPath '3ce44458.js'
$originalKeyboardRt = Join-Path $backupPath '4bd6fab6.js'
$indexHash = 'C7F378F64B8476D0B42BC821945F13891C497318FFABD3662DCDEB7DEBE848A1'
$bundleHash = '5A0A28C49E629E8DC6E517C7C99008C88120F5CBBE9676E54074B4EB1CE3C476'
$fnHash = 'E342DEE1ED6552D7E7399BDAC2AC189CB24636F078B79AC39DF6384A9247C853'
$keyboardHash = 'CC411DF13C5F4FCFEBC4859FCC956101F59C80D224FC119DF0CCB276CB03EDDB'
$lightingHash = '113EC88DE72D9AA54C09A3E7A08379366CC0DFD1D9F8348FDA6A6A15A70482E1'
$communityHash = '8E13ADBCF900A65F102CFFAB2E7418C80C0A671574A5B6E36642F646B8F9992C'
$geometryHash = '9781FA1D064A30BD35DA8030E8EE7BBBE4F4B2561988C84083BD92903F70736B'
$keyboardRtHash = '5022CC2E70FB0C4AF00A386C569286BE8F52CB573FC44AD94CDB61BC912AAA65'
$desktopHash = '91ED0FA9098719504306C27036A14C6D52DC029AD8E72ECB1C57519AE344C0AE'
$encoding = New-Object System.Text.UTF8Encoding($false)

function Assert-Hash([string]$Path, [string]$Hash) {
    $actual = $null
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        $reader = [IO.File]::OpenRead($Path)
        $sha = [Security.Cryptography.SHA256]::Create()
        try { $actual = [BitConverter]::ToString($sha.ComputeHash($reader)).Replace('-', '') }
        finally { $sha.Dispose(); $reader.Dispose() }
    }
    if ($actual -ne $Hash) {
        throw "Arquivo original inesperado: $Path. Driver esperado: $($release.DriverVersion)."
    }
}

function Replace-Once([string]$Content, [string]$Pattern, [string]$Replacement) {
    $first = $Content.IndexOf($Pattern, [StringComparison]::Ordinal)
    if ($first -lt 0 -or $Content.IndexOf($Pattern, $first + $Pattern.Length, [StringComparison]::Ordinal) -ge 0) {
        throw 'A estrutura da interface nao corresponde a versao esperada.'
    }
    return $Content.Substring(0, $first) + $Replacement + $Content.Substring($first + $Pattern.Length)
}

function Restore-DesktopLoginCommand([string]$Executable) {
    $installed = Join-Path $env:LOCALAPPDATA 'Programs\Attack Shark Driver v4\Attack Shark Driver v4.exe'
    if ($Executable -ne $installed) { return }
    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $name = 'electron.app.Attack Shark Driver v4'
    $command = (Get-ItemProperty -LiteralPath $key -Name $name -ErrorAction SilentlyContinue).$name
    $quoted = '"' + $Executable + '"'
    if ($command -in @("$quoted --x98-start-in-tray","$Executable --x98-start-in-tray")) {
        Set-ItemProperty -LiteralPath $key -Name $name -Value $Executable
    }
}

$pages = @(
    @{Key='account';File='671fea15.js';Hash='0572F1363A2090CFD4CE0A5DC5D6D77E88BEDBE0FE022311BFD0173A576DFE15'},
    @{Key='settings';File='5d887ed4.js';Hash='3481BE636E66628B7FCA10AFCD569532AA7901BFAD42CD0BE70700C03F557034'},
    @{Key='macro';File='68996278.js';Hash='7584C604A8D4C83D1F1B146C81B40AF4165800C20FCA370DD8C7E81B2A5EB433'},
    @{Key='table';File='e46f8f92.js';Hash='730DB52B0656E7984579B2B5FEB2A159683D13C760962757D72497E6606F73D8'}
)
$base = [ordered]@{
    'index.html' = $indexHash
    'js/index.b078bf5f.js' = $bundleHash
    'js/67e4ec02.js' = $fnHash
    'js/dbafaf46.js' = $keyboardHash
    'js/9a7b8830.js' = $lightingHash
    'js/d55224a4.js' = $communityHash
    'js/3ce44458.js' = $geometryHash
    'js/4bd6fab6.js' = $keyboardRtHash
}
foreach ($page in $pages) {
    $page.Path = Join-Path $AppRoot ('dist/js/' + $page.File)
    $page.Original = Join-Path $backupPath $page.File
    $base.Add(('js/' + $page.File),$page.Hash)
}
$targets = [ordered]@{}
foreach ($relative in $base.Keys) { $targets.Add($relative,(Join-Path $AppRoot ('dist/' + $relative))) }
$targets.Add('js/perfis-x98he.mjs',$featurePath)
$targets.Add('assets/perfis-x98he.css',$stylePath)
$desktopTargets = [ordered]@{}
foreach ($relative in $targets.Keys) { $desktopTargets.Add($relative,$targets[$relative]) }
$desktopTargets.Add($desktopRelative,$desktopPath)
foreach ($path in @($AppRoot,(Join-Path $AppRoot 'dist'),(Join-Path $AppRoot 'dist/js'),(Join-Path $AppRoot 'dist/assets'),(Split-Path -Parent $desktopPath),$backupPath) + @($desktopTargets.Values)) {
    Assert-X98NoLink $path
}
$parent = Split-Path -Parent (Split-Path -Parent $AppRoot)
$driverExe = Join-Path $parent 'Attack Shark Driver v4.exe'
$hasDriverExe = Test-Path -LiteralPath $driverExe -PathType Leaf
if ($hasDriverExe -and (Get-Process -Name 'Attack Shark Driver v4' -ErrorAction SilentlyContinue)) {
    throw 'Feche o Attack Shark Driver pela bandeja antes de alterar a instalação.'
}

$mutexSha = [Security.Cryptography.SHA256]::Create()
try { $lockName = [Convert]::ToBase64String($mutexSha.ComputeHash([Text.Encoding]::UTF8.GetBytes($AppRoot.TrimEnd([char]92).ToUpperInvariant()))).Replace('/','_') }
finally { $mutexSha.Dispose() }
$guard = New-Object Threading.Mutex($false,('Local\X98Patch-'+$lockName))
$ownsGuard = $false
try {
try { $ownsGuard = $guard.WaitOne(0) } catch [Threading.AbandonedMutexException] { $ownsGuard = $true }
if (!$ownsGuard) { throw 'Outra instalação deste driver está em andamento.' }
$metaPath = Join-Path $AppRoot 'APPVersion.json'
if (Test-Path -LiteralPath $metaPath) {
    Assert-X98NoLink $metaPath
    $metadata = Get-Content -LiteralPath $metaPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($metadata.APPVersion -ne $release.DriverVersion) { throw "Driver esperado: $($release.DriverVersion)." }
}
$pending = Join-Path $AppRoot 'x98-patch-pending'
Restore-X98PatchTransaction $targets $pending
$desktopPending = Join-Path $AppRoot 'x98-patch-desktop-pending'
Restore-X98PatchTransaction $desktopTargets $desktopPending
if ($Recuperar) { return }

$views = @{}
foreach ($page in $pages) {
    $source = if (Test-Path -LiteralPath $page.Original) { $page.Original } else { $page.Path }
    Assert-Hash $source $page.Hash
    $views[$page.Key] = [IO.File]::ReadAllText($source)
}
$featureSource = Join-Path $PSScriptRoot 'perfis.mjs'
$styleSource = Join-Path $PSScriptRoot 'interface.css'
$visualSource = Join-Path $PSScriptRoot 'X98-Visuals.zip'
$logoSource = Join-Path $PSScriptRoot 'Attack-Shark.svg'
$fnSource = if (Test-Path -LiteralPath $originalFn) { $originalFn } else { $fnPath }
Assert-Hash $fnSource $fnHash
$fn = [IO.File]::ReadAllText($fnSource)
$fn = 'import{ProfileX98FnControls}from"./index.b078bf5f.js";' + $fn
$fn = Replace-Once $fn 'triggerRef:f,onClickOutside:()=>h(!1)})]})]})]}),e.jsx(i,{style:{flex:"1 1 20px"}})' 'triggerRef:f,onClickOutside:()=>h(!1)})]}),e.jsx(ProfileX98FnControls,{})]})]}),e.jsx(i,{style:{flex:"1 1 20px"}})'
$keyboardSource = if (Test-Path -LiteralPath $originalKeyboard) { $originalKeyboard } else { $keyboardPath }
Assert-Hash $keyboardSource $keyboardHash
$keyboardView = [IO.File]::ReadAllText($keyboardSource)
$keyboardView = Replace-Once $keyboardView 'const v=g.show(ve(e));we(v,e)' 'const v=g.show(ve(e));const cap=v?.id?.g_baseRect_and_keyCodeText;if(cap&&Number(t.getCurrentDevice()?.deviceType?.id)===2964&&/^(Escape|Space|Enter|NumpadEnter|ArrowUp|ArrowDown|ArrowLeft|ArrowRight)$/.test(y))cap.toggleAttribute("data-x98-stock-accent",!e.isInvalidKey&&!e.isDisabled&&!e.isChanged&&!e.isSystemKey&&!e.isForceSystemKey);we(v,e)'
$keyboardView = Replace-Once $keyboardView 'querySelector("path"),y??"none")' 'querySelector("path"),y&&Number(t.getCurrentDevice()?.deviceType?.id)===2964?"#efe1aa":y??"none")'
$keyboardView = $keyboardView.Replace('#74EBD5', '#ffd634')
$lightingSource = if (Test-Path -LiteralPath $originalLighting) { $originalLighting } else { $lightingPath }
Assert-Hash $lightingSource $lightingHash
$lightingView = 'import{ProfileX98LightHeader,ProfileX98LightingTabs,ProfileX98EffectButton,ProfileX98Action,ProfileX98SaveEffect,ProfileX98LightParameters,X98LightStudio,ProfileX98RgbBrush,ProfileX98LayerControls,ProfileX98PerKeyPreview,useX98StudioIntensity,applyX98LightEffect,x98LightingText,X98Picker}from"./index.b078bf5f.js";' + [IO.File]::ReadAllText($lightingSource)
$lightingView = Replace-Once $lightingView 'children:l})]})}),e.jsx(s,{w:70}),e.jsxs(s,{type:"左右",w:"full",h:"full",style:{padding:"20px",overflow:"auto"},children:[e.jsxs(s,{type:"上下",w:"full",h:"full",style:{flex:2}' 'children:l})]})}),e.jsxs(s,{className:"x98-light-controls",type:"左右",w:"full",h:"full",children:[e.jsxs(s,{className:"x98-light-effects",type:"上下",w:"full",h:"full",style:{flex:2}'
$lightingView = Replace-Once $lightingView 'borderRight:"1px solid rgba(0,0,0,0.4)",overflow:"auto"},children:[e.jsx(Z,{children:j.map((x,P)' 'overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list",children:j.map((x,P)'
$lightingView = Replace-Once $lightingView 'j.map((x,P)=>e.jsx(ee,{disabled:a,text:o[x],isCurrent:D===x,onClick:' 'j.map(x=>e.jsx(ProfileX98EffectButton,{disabled:a,text:o[x],isCurrent:D===x,onClick:'
$lightingView = Replace-Once $lightingView ',w:120,h:40,style:{display:"inline-flex",alignItems:"center",justifyContent:"center",padding:"2px",gap:"5px",margin:"10px"}},x))' '},x))'
$lightingView = Replace-Once $lightingView 'children:e.jsx(k,{type:"小标题",text:o.灯效})}),e.jsx(s,{w:"full",h:10}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list"' 'children:e.jsx("h2",{className:"x98-light-section-title",children:o.灯效})}),e.jsx(s,{w:"full",h:10}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list"'
$lightingView = Replace-Once $lightingView 'e.jsx(k,{type:"小标题",text:o.灯光编辑})}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{gap:"10px",padding:"10px 20px",overflow:"auto"}' 'e.jsx("h2",{className:"x98-light-section-title",children:h.languageCode==="pt"?"Ajustes do efeito":o.灯光编辑})}),e.jsxs(s,{className:"x98-light-parameters",type:"上下",w:"full",h:"full",style:{gap:"10px",overflow:"auto"}'
$lightingView = Replace-Once $lightingView 'const a=()=>{switch(h.current灯光设置页SubpageIndex){case w.灯光:return e.jsx(Q,{})' 'const[chosenTab,chooseTab]=i.useState(null),activeTab=chosenTab??h.current灯光设置页SubpageIndex;const a=()=>{switch(activeTab){case w.灯光:return e.jsx(Q,{})'
$lightingView = Replace-Once $lightingView 'return i.useEffect(()=>()=>{h.current灯光设置页SubpageIndex=w.灯光},[]),e.jsx(e.Fragment,{children:e.jsx(xe,{tabs:n,currentTab:h.current灯光设置页SubpageIndex,onTabChange:d,children:a()})})' 'const isX98=Number(h.getCurrentDevice()?.deviceType?.id)===2964;return i.useEffect(()=>()=>{h.current灯光设置页SubpageIndex=w.灯光;t.state_lightCustomizationPage?.stopPreviewLightEffectAnimation?.()},[]),e.jsxs("section",{className:"x98-light-page","data-x98-rgb":isX98||void 0,children:[e.jsx(ProfileX98LightHeader,{title:o.灯光}),e.jsx(isX98?ProfileX98LightingTabs:xe,{tabs:n.map(tab=>h.languageCode==="pt"?{...tab,title:tab.key===w.灯光?"Efeitos":tab.key===w.灯光编辑?"Editar RGB":tab.title}:isX98&&tab.key===w.灯光编辑?{...tab,title:"RGB Studio"}:tab),currentTab:activeTab,onTabChange:key=>{if(key===activeTab)return;d(key);chooseTab(key);t.state_lightCustomizationPage?.stopPreviewLightEffectAnimation?.()},children:a()})]})'
$lightingView = Replace-Once $lightingView 'style:{padding:"0 20px",backgroundColor:"#FFFFFF",gap:"10px",borderRadius:"0 0 12px 12px",justifyContent:"space-around"},children:[e.jsxs(s,{type:"上下",h:"full",style:{gap:"10px"},children:[e.jsx(s,{type:"左右___主轴居中",h:400,style:{borderRadius:"12px"},children:f})' 'className:"x98-rgb-editor",children:[e.jsxs(s,{className:"x98-rgb-workbench",type:"上下",children:[e.jsxs("section",{className:"x98-rgb-canvas","aria-labelledby":"x98-rgb-canvas-title",children:[e.jsx(ProfileX98PerKeyPreview,{intensity,brush:e.jsx(Ce,{divRef:L}),children:e.jsx(s,{className:"x98-rgb-board",type:"左右___主轴居中",children:f})})]})'
$lightingView = Replace-Once $lightingView 'e.jsx(Ce,{divRef:L})]}),e.jsxs(s,{type:"上下",h:"full",style:{alignItems:"center"},children:[e.jsx(oe,{hideShadow:!0,text:n.写入设备,isCurrent:!0,onClick:()=>{}}),e.jsx(s,{type:"上下",w:"full",h:608,style:{backgroundColor:"#F9F9F9",borderRadius:"12px",padding:"20px"},children:e.jsx(we,{})})]})' ']}),e.jsxs("section",{className:"x98-rgb-device","aria-labelledby":"x98-rgb-device-title",children:[e.jsx("h2",{id:"x98-rgb-device-title",children:h.languageCode==="pt"?"Camadas e trabalhos":x98LightingText(h.languageCode).memory}),e.jsx(we,{intensity})]})'
$lightingView = Replace-Once $lightingView 'e.jsx(s,{divRef:o.divRef,type:"上下",w:"full",h:"full",style:{gap:"10px"},children:e.jsxs(s,{type:"左右___主轴居中",w:"95%",style:{backgroundColor:"#F9F9F9",borderRadius:"12px",gap:"10px",padding:"1vh 2vw 1.5vh 2vw",flexWrap:"wrap"}' 'e.jsx(s,{divRef:o.divRef,className:"x98-rgb-palette",type:"上下",w:"full",children:e.jsxs(s,{className:"x98-rgb-colors",type:"左右___主轴居中"'
$lightingView = Replace-Once $lightingView 'w:"full",h:"full",style:{gap:"25px",position:"relative"},children:[t.supportDynamicLightEffects' 'className:"x98-rgb-device-actions",w:"full",style:{position:"relative"},children:[t.supportDynamicLightEffects'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{style:{width:"100%",padding:"10px"},text:S.写入自定义层,' 'e.jsx(ProfileX98Action,{variant:"default",children:S.写入自定义层,'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{style:{width:"100%",padding:"10px"},text:S.读取自定义层,' 'e.jsx(ProfileX98Action,{children:S.读取自定义层,'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{text:S.保存静态灯效,style:{width:"100%",padding:"10px"},' 'e.jsx(ProfileX98Action,{children:S.保存静态灯效,'
$lightingView = Replace-Once $lightingView 'd&&l.keyboardState.keys[l.当前选中按键_单键]' 'd&&Number(h.getCurrentDevice()?.deviceType?.id)!==2964&&l.keyboardState.keys[l.当前选中按键_单键]'
$lightingView = Replace-Once $lightingView 'x(F),g.current=F}},p=async' 'x(F),g.current=F,Number(h.getCurrentDevice()?.deviceType?.id)===2964&&await a.syncKeyboardColorsToCurrentFrame()}},p=async'
$lightingView = Replace-Once $lightingView 'brush:e.jsx(Ce,{divRef:L})' 'brush:zones=>e.jsx(Ce,{divRef:L,zones})'
$brushStart = $lightingView.IndexOf('e.jsxs(s,{type:"左右___主轴居中",style:{gap:"1.5vw"},children:[e.jsxs(s,{style:{gap:"0.5vw"},children:[e.jsx(k,{type:"正文内容",text:n.画笔颜色})')
$brushEnd = $lightingView.IndexOf(',e.jsxs(s,{type:"左右",style:{gap:"10px",padding:"10px",justifyContent:"flex-start"},children:[e.jsx(M,{page:B.灯光设置页',$brushStart)
if($brushStart -lt 0 -or $brushEnd -le $brushStart){throw 'Controles de pintura desconhecidos.'}
$oldBrush = $lightingView.Substring($brushStart,$brushEnd-$brushStart)
$lightingView = Replace-Once $lightingView $oldBrush ('Number(h.getCurrentDevice()?.deviceType?.id)===2964?e.jsx(ProfileX98RgbBrush,{editor:a,labels:n,zones:o.zones}):'+$oldBrush)
$lightingView = Replace-Once $lightingView 'children:[e.jsx(M,{page:B.灯光设置页,backgroundColor:"#FFFFFF",type:"清空当前帧"' 'children:[Number(h.getCurrentDevice()?.deviceType?.id)!==2964&&e.jsx(M,{page:B.灯光设置页,backgroundColor:"#FFFFFF",type:"清空当前帧"'
$layerStart = $lightingView.IndexOf('e.jsxs(s,{type:"左右",w:"full",style:{gap:`${window.innerWidth<=1280?0:10}px`},children:[e.jsx(ProfileX98Action,{variant:"default",children:S.写入自定义层')
$layerEnd = $lightingView.IndexOf(',t.isUseIotSDK&&e.jsx(s,{type:"左右",w:"full",children:e.jsx(ProfileX98Action,{children:S.保存静态灯效',$layerStart)
if($layerStart -lt 0 -or $layerEnd -le $layerStart){throw 'Controles de camada desconhecidos.'}
$oldLayers = $lightingView.Substring($layerStart,$layerEnd-$layerStart)
$lightingView = Replace-Once $lightingView 'a=d.state_lightCustomizationPage;i.useState(void 0)' 'a=d.state_lightCustomizationPage,intensity=useX98StudioIntensity(h.getCurrentDevice());i.useState(void 0)'
$lightingView = Replace-Once $lightingView 'we=()=>{const o=' 'we=({intensity})=>{const o='
$lightingView = Replace-Once $lightingView 't.eventStarted=!1,t.updateKeyboardColorsFromDJ(),R.success(S.读取成功,h.toastOptions)' 't.eventStarted=!1,t.updateKeyboardColorsFromDJ(),Number(I.deviceType?.id)===2964&&void c.updateKeyboardColors(),R.success(S.读取成功,h.toastOptions)'
$lightingView = Replace-Once $lightingView $oldLayers ('Number(I.deviceType?.id)===2964?e.jsx(ProfileX98LayerControls,{editor:c,device:I,intensity,labels:S,busy:v,blocked:o,onStart:()=>{t.eventStarted=!0}}):e.jsxs(e.Fragment,{children:['+$oldLayers+']})')
$lightingView = Replace-Once $lightingView 'children:S.保存静态灯效,disabled:v,onClick:()=>{E(!0),P("staticLightEffect")}' 'className:"x98-rgb-save-work",children:Number(I.deviceType?.id)===2964&&h.languageCode==="pt"?"Salvar em Meus trabalhos":S.保存静态灯效,disabled:v,onClick:()=>{E(!0),P("staticLightEffect")}'
$lightingView = Replace-Once $lightingView 'b&&e.jsx(de,{type:x,visible:b,onClose:()=>E(!1)' 'b&&e.jsx(Number(h.getCurrentDevice()?.deviceType?.id)===2964?ProfileX98SaveEffect:de,{type:x,visible:b,labels:S,onClose:()=>E(!1)'
# The translation dictionary can arrive after the selected language changes.
$lightingView = Replace-Once $lightingView '},[h.getCurrentDevice().deviceType.id,h.languageCode,h.isUseIotSDK]),d=l=>' '},[h.getCurrentDevice().deviceType.id,h.isUseIotSDK,o.灯光,o.灯光编辑,o.灯带,o.我的作品]),d=l=>'
$lightingView = $lightingView.Replace('#007AFF', '#725300').Replace('#5DD4C1', '#e9b915')

foreach($component in @('Q=()=>{','Ce=o=>{','Se=o=>{','be=()=>{','Be=()=>{')){
    $lightingView = Replace-Once $lightingView ($component+'K();') ($component+'K(!1,Number(h.getCurrentDevice()?.deviceType?.id)===2964?12:60);')
}
$lightingView = Replace-Once $lightingView 'const p=await O.getAllItems(T.DBPATH.LIGHT,T.DBPATH.LIGHT_IMAGE_BUFFER);t.allPicsInDb=p})(),(async()=>{await t.state_lightCustomizationPage.clearAllFrames()})()' 'const p=await O.getAllItems(T.DBPATH.LIGHT,T.DBPATH.LIGHT_IMAGE_BUFFER);t.allPicsInDb=p})(),Number(h.getCurrentDevice()?.deviceType?.id)!==2964&&t.state_lightCustomizationPage.clearAllFrames()'
$lightingView = Replace-Once $lightingView 'if(!t.isUseIotSDK)return;(async()=>{C(await O.getAllItems(T.DBPATH.LIGHT,T.DBPATH.LIGHT_IMAGE_BUFFER))})()' 'if(!t.isUseIotSDK||Number(h.getCurrentDevice()?.deviceType?.id)===2964)return;(async()=>{C(await O.getAllItems(T.DBPATH.LIGHT,T.DBPATH.LIGHT_IMAGE_BUFFER))})()'
$lightingView = Replace-Once $lightingView 'style:{padding:"20px",flex:"1 1 auto"},headerStyle:' 'style:{padding:Number(h.getCurrentDevice()?.deviceType?.id)===2964?"0":"20px",flex:"1 1 auto"},headerStyle:'
$lightingView = Replace-Once $lightingView 'be=()=>{K(' 'x98WorkThumbnails=new WeakMap(),be=()=>{K('
$lightingView = Replace-Once $lightingView 'let p="";const _=Buffer.from(re.inflateRaw(r.data)).toString("utf8").split(le.jsonImageSourceSeparator);_.length>1?p=_[1]??"":p=_[0]??"";const F=P(r.screen_type)+p;' 'const cached=x98WorkThumbnails.get(r);let F=cached?.src;if(cached?.data!==r.data||cached?.type!==r.screen_type){const parts=Buffer.from(re.inflateRaw(r.data)).toString("utf8").split(le.jsonImageSourceSeparator);F=P(r.screen_type)+(parts[1]??parts[0]??"");x98WorkThumbnails.set(r,{data:r.data,type:r.screen_type,src:F})}'
$lightingView = Replace-Once $lightingView 'src:F})})' 'src:F,loading:"lazy",decoding:"async",alt:""})})'
$lightingView = Replace-Once $lightingView 'p=async _=>{document.querySelector(".lightSettingsKeyboardSvg")?.contains(_.target)&&S(!0)}' 'p=async _=>{const board=document.querySelector(".lightSettingsKeyboardSvg");if(Number(h.getCurrentDevice()?.deviceType?.id)===2964&&board&&g.current){await a.syncKeyboardColorsToCurrentFrame();g.current=null}if(board?.contains(_.target))S(!0)}'

$lightingView = Replace-Once $lightingView 'tab.key===w.灯光编辑?"Editar RGB":tab.title' 'tab.key===w.灯光编辑?"Estúdio RGB":tab.title'
$communitySource = if (Test-Path -LiteralPath $originalCommunity) { $originalCommunity } else { $communityPath }
Assert-Hash $communitySource $communityHash
$communityView = [IO.File]::ReadAllText($communitySource)
$communityView = Replace-Once $communityView 't.jsx("button",{onClick:()=>{f(S),k(!0)},style:' 't.jsx("button",{type:"button","aria-label":i||D.搜索,onClick:()=>{f(S),k(!0)},style:'
$communityView = Replace-Once $communityView 'children:"🔍"' 'children:t.jsxs("svg",{width:16,height:16,viewBox:"0 0 24 24",fill:"none",stroke:"#725300",strokeWidth:2,strokeLinecap:"round","aria-hidden":true,children:[t.jsx("circle",{cx:10.5,cy:10.5,r:5.5}),t.jsx("path",{d:"m15 15 4 4"})]})'
$geometrySource = if (Test-Path -LiteralPath $originalGeometry) { $originalGeometry } else { $geometryPath }
$keyboardRtSource = if (Test-Path -LiteralPath $originalKeyboardRt) { $originalKeyboardRt } else { $keyboardRtPath }
Assert-Hash $geometrySource $geometryHash
Assert-Hash $keyboardRtSource $keyboardRtHash
$keyboardRtView = [IO.File]::ReadAllText($keyboardRtSource)
# The pinned KeyMappings artwork contains eight copies of the same 102 keys.
# Keep one face, the original hit testing and native state. Draw only changed readings.
$keyboardRtView = Replace-Once $keyboardRtView 'Z=()=>{O();const w=U();return H({ref:w,onInit:S=>{' 'Z=()=>Number(e.getCurrentDevice()?.deviceType?.id)===2964?V.jsx(X98Board,{}):V.jsx(X98OriginalBoard,{}),X98OriginalBoard=()=>{O();const w=U();return H({ref:w,onInit:S=>{'
$keyboardRtView += @'
import{x98MountStarBlack,x98NavigateKeys,x98EngraveKey}from"./index.b078bf5f.js";
let x98Faces;
const x98StarBlackAccent=new Set(["Escape","Space","Enter","ArrowUp","ArrowLeft","ArrowDown","ArrowRight","NumpadEnter"]);
function x98BoardInit(host){
    e.keyboardState=e.createKeyboardState();
    const name="Keyboard_102_SG9009_KeyMappings";
    if(!x98Faces){
        const source=Q[name],end=source.str.indexOf("</svg>");
        x98Faces={[name]:{...source,str:source.str.slice(0,end+6)+"</svg>",id:{default:source.id.default}}};
    }
    const board=T(x98Faces)[name](host);
    board.root.classList.add("x98-faces");
    board.root.classList.toggle("x98-show-readings",localStorage.getItem("x98-he-overlay-values")==="true");
    P.addKeySelectionAndMappingEffects(board);
    const keys=[];
    for(const [code,node] of Object.entries(board.status.default.id)){
        const face=node.querySelector("rect"),badge=node.querySelector("path"),texts=node.querySelectorAll("text");
        face.classList.add("x98-keycap-face");
        if(x98StarBlackAccent.has(code))node.classList.add("x98-star-black-accent");
        const x=Number(face.getAttribute("x")),y=Number(face.getAttribute("y"));
        const w=Number(face.getAttribute("width")),h=Number(face.getAttribute("height"));
        const outline=face.nextElementSibling;
        if(outline?.localName==="rect"){
            const inset=1.4, radius=Math.max(1,Number(face.getAttribute("rx")??5)-inset);
            outline.classList.add("x98-keycap-outline");
            outline.parentNode.append(outline);
            for(const [name,value] of Object.entries({x:x+inset,y:y+inset,width:w-2*inset,height:h-2*inset,rx:radius,ry:radius})){
                outline.setAttribute(name,value);
            }
        }
        // Anchor labels to the cap, leaving separate top and bottom bands for indicators.
        const frame=badge?.parentNode;
        if(frame&&frame!==node){
            frame.classList.add("x98-switch-badge");
            frame.setAttribute("transform","translate("+(x+3.4)+" "+(y+3.4)+") scale(.66) translate("+(1-x)+" "+(1-y)+")");
            const digit=texts[1]?.querySelector("tspan");
            if(digit){
                digit.setAttribute("x",x+6.5);
                digit.setAttribute("y",y+10.6);
                digit.setAttribute("text-anchor","middle");
                digit.setAttribute("font-size","11");
                digit.setAttribute("font-weight","650");
            }
        }
        x98EngraveKey({code,node,x,y,w,h,text:texts[0]});
        keys.push({code,node,badge,number:texts[1],x,y,w,h,values:[]});
    }
    if(keys.length===102){
        x98MountStarBlack(board.root);
        x98NavigateKeys(keys,board.root);
    }
    return {keys,board};
}
function x98Reading(key,index,num,precision){
    const value=Number.isFinite(num)?num.toFixed(precision).replace(/^(\d+\.\d{2})0$/,"$1"):"0.01";
    let el=key.values[index];
    if(!el){
        el=document.createElementNS("http://www.w3.org/2000/svg","text");
        el.setAttribute("class","x98-reading");
        el.setAttribute("text-anchor",index?"end":"start");
        el.setAttribute("x",index?key.x+key.w-3:key.x+3);
        el.setAttribute("y",index===2?key.y+9.6:key.y+key.h-4.1);
        el.setAttribute("fill",["#ff9288","#f7d095","#ffe35b"][index]);
        key.values[index]=el;
        key.node.appendChild(el);
    }
    if(el.textContent!==value){
        el.textContent=value;
        el.style.fontSize=value.length>4&&key.w<46?"6.2px":"7.3px";
    }
}
function x98RefreshBoard(view){
    const device=e.getCurrentDevice(),state=e.keyboardState?.keys;
    if(!device||!state)return;
    const travel=e.current键盘设置页SubpageIndex===x.磁轴设置;
    if(view.travel!==travel){
        view.travel=travel;
        view.board.root.classList.toggle("x98-travel-layer",travel);
    }
    const magnets=new Map();
    for(const magnet of device.磁轴?.所有按键||[])magnets.set(magnet.按键,magnet);
    // The pinned OEM derives the binding list from all magnetic keys on every lookup.
    const advancedKeys=new Set();
    if(!e.isFnLayer){
        for(const binding of e.高级键_当前绑定项||[]){
            for(const code of binding.originalKeys)advancedKeys.add(code);
        }
    }
    const types=e.supportedSwitchTypes,colors=e.轴体颜色字典,display=e.shouldSwitchBeDisplayed;
    const precision=e.travelPrecision;
    let selected=0,rapid=0,first=null,mixed=false,firstCode="",firstMag;
    let selectedCodes;
    for(const key of view.keys){
        const code=key.code,p=state[code];
        if(!p)continue;
        const mag=magnets.get(code),advanced=advancedKeys.has(code);
        const pressed=String(Boolean(p.isSelected));
        if(key.node.getAttribute?.("aria-pressed")!==pressed)key.node.setAttribute?.("aria-pressed",pressed);
        if(p.isSelected&&mag){
            if(!selected){firstCode=String(code).replace(/^(Key|Digit)/,"");firstMag=mag}
            selected++;
            if(mag.RT)rapid++;
            const down=mag.行程设置?.行程按下;
            if(first===null)first=down;
            else if(first!==down)mixed=true;
        }
        if(view.board.root.ownerDocument && (p.isHover||p.isSelected)){
            const value=mag?.行程设置?.行程按下;
            const label=code+" · "+(advanced?"Função avançada":e.getIs禁用(code)?"Desativada":e.getIs改键(code)?"Remapeada":"Padrão")+
                (Number.isFinite(value)?" · "+value+" mm":"")+(mag?.RT?" · RT ligado":"");
            if(key.tip!==label){key.tip=label;key.node.setAttribute("data-x98-tip",label);}
        }
        const withValues=travel&&!advanced&&mag?.行程设置?.type==="行程设置";
        const mode=e.isFnLayer&&e.系统按键.has(code)?"system":
            (!travel||advanced)&&(advanced||e.getIs改键(code))?"changed":
            !travel&&!e.isFnLayer&&e.getIs禁用(code)?"forbidden":"normal";
        const highlight=p.isSelected?"selected":p.isHover?"hover":"";
        if(key.mode!==mode){key.node.dataset.mode=mode;key.mode=mode}
        if(key.highlight!==highlight){key.node.dataset.highlight=highlight;key.highlight=highlight}
        if(key.display!==display){
            key.display=display;
            if(key.number)key.number.style.display=display?"":"none";
            if(key.badge)key.badge.style.display=display?"":"none";
        }
        if(display&&mag){
            const type=mag.轴体||"高特",color=colors[type]||16771625,index=types.indexOf(type)+1;
            if(key.color!==color){key.badge?.setAttribute("fill",M(color));key.color=color}
            if(key.index!==index){if(key.number)r.setText(key.number,String(index));key.index=index}
        }
        if(!travel)continue;
        if(p.isSelected&&!advanced){
            const selection=e.当前选中按键_多键;
            // Index larger selections once per refresh. The OEM still owns the ordered list.
            if(!selectedCodes&&selection.length>=16)selectedCodes=new Set(selection);
            if(!(selectedCodes?selectedCodes.has(code):selection.includes(code))){
                e.当前选中按键_单键=code;
                selection.push(code);
                selectedCodes?.add(code);
            }
        }
        const count=withValues?(mag.RT?3:2):0;
        while(key.values.length>count)key.values.pop().remove();
        if(count){
            const settings=mag.行程设置;
            const down=settings.行程按下,up=mag.RT?mag.rt按下:settings.行程抬起,rt=mag.rt抬起;
            if(key.values.length!==count||key.down!==down||key.up!==up||key.rt!==rt||key.precision!==precision){
                x98Reading(key,0,down,precision);x98Reading(key,1,up,precision);
                if(count===3)x98Reading(key,2,rt,precision);
                key.down=down;key.up=up;key.rt=rt;key.precision=precision;
            }
        }
    }
    if(view.board.root.ownerDocument){
        const summary=document.querySelector(".x98-selection-summary");
        if(summary){
            const mm=num=>Number.isFinite(num)?num.toFixed(precision).replace(/^(\d+\.\d{2})0$/,"$1").replace(".",",")+" mm":"—";
            const rt=!rapid?"RT desligado":rapid===selected?"RT ligado":"RT em "+rapid+" de "+selected;
            const text=selected===0?"":(selected===1?firstCode:selected+" teclas")+" · "+(mixed?"Curso misto":mm(first))+" · "+rt;
            if(summary.textContent!==text)summary.textContent=text;
            const tip=selected===1?"Acionamento "+mm(first)+" · "+(rapid?"RT ao pressionar "+mm(firstMag.rt按下)+" · RT ao soltar "+mm(firstMag.rt抬起):"Soltura "+mm(firstMag.行程设置?.行程抬起)):text;
            if(summary.title!==tip){summary.title=tip;summary.setAttribute("aria-label",text+" · "+tip)}
            const kind=rapid?(selected===rapid?"all":"some"):"none";
            if(summary.dataset.rt!==kind)summary.dataset.rt=kind;
        }
    }
}
function X98Board(){
    O();
    const ref=U();
    H({ref,onInit:x98BoardInit,onRefresh:x98RefreshBoard,onCleanup:()=>P.KeyTip.hide()});
    return V.jsx(G,{divRef:ref});
}
'@
$geometryView = 'import{x98NavigateKeys,x98MountStarBlack,x98EngraveKey,x98BindPaintFaces,x98SyncPaintFaces}from"./index.b078bf5f.js";const x98Bounds=new WeakMap();' + [IO.File]::ReadAllText($geometrySource)
$geometryView = Replace-Once $geometryView 'n.appendChild(M),M.style.cursor="pointer",i.push(M),this.#e(M,t,e.onHover,e.onCurrent)' 'n.appendChild(M),M.style.cursor="pointer",M.dataset.x98KeyTarget=t,M.setAttribute("aria-hidden","true"),i.push(M),this.#e(M,t,e.onHover,e.onCurrent)'
$geometryView = Replace-Once $geometryView 'e.ui.root.appendChild(n),()=>{i.forEach(o=>{' @'
e.ui.root.appendChild(n),(()=>{
if(e.ui.root.hasAttribute("data-x98-layout")&&!e.ui.root.classList.contains("x98-faces")&&
    Number(r.getCurrentDevice()?.deviceType?.id)===2964){
    const paint=e.ui.root.hasAttribute("data-x98-lighting-board");
    const keys=i.map(rect=>{
        const code=rect.dataset.x98KeyTarget,node=e.ui.status.default.id[code];
        const {x,y,width:w,height:h}=rect.getBBox();
        if(node&&!paint){
            node.querySelector("rect")?.classList.add("x98-keycap-face");
            node.querySelector("text")?.classList.add("x98-keycap-legend");
        }
        const dy=Number(node?.dataset.x98Dy||0);
        const key={code,node,x,y,w,h,baseY:y,keycapY:y-dy};
        if(paint&&node){
            for(const layer of Object.values(e.ui.status)){
                const cap=layer.id?.[code];
                if(cap)x98EngraveKey({...key,node:cap});
            }
        }else if(node)x98EngraveKey(key);
        return key;
    }).filter(key=>key.node);
    if(keys.length>=98){
        x98MountStarBlack(e.ui.root);
        if(paint)x98BindPaintFaces(e.ui.root,keys);
        x98NavigateKeys(keys,e.ui.root,paint);
    }
}
})(),()=>{i.forEach(o=>{
'@
# The magnetic editor reads the selection array even in single-key mode.
$geometryView = Replace-Once $geometryView 'y.当前选中按键_多键.length=0,Object.keys(r.keyboardState.keys).forEach(v=>{v!==d' 'y.当前选中按键_多键.length=0,Number(r.getCurrentDevice()?.deviceType?.id)===2964&&r.current键盘设置页SubpageIndex===A.磁轴设置&&y.当前选中按键_多键.push(d),Object.keys(r.keyboardState.keys).forEach(v=>{v!==d'
$geometryView = Replace-Once $geometryView 'e.addEventListener("mousedown",l=>{l.buttons===1?c(n,!0):c(n,!1)})' 'e.addEventListener("mousedown",l=>{const primary=Number(r.getCurrentDevice()?.deviceType?.id)===2964?l.button===0&&(l.buttons&~1)===0:l.buttons===1;c(n,primary)})'
$geometryView = Replace-Once $geometryView 'v>-1&&y.当前选中按键_多键.splice(v,1)}else y.当前选中按键_多键.length=0' 'v>-1&&y.当前选中按键_多键.splice(v,1);if(y.当前选中按键_单键===null&&Number(r.getCurrentDevice()?.deviceType?.id)===2964&&r.current键盘设置页SubpageIndex===A.磁轴设置)y.当前选中按键_单键=y.当前选中按键_多键.at(-1)??null}else y.当前选中按键_多键.length=0'
$geometryView = Replace-Once $geometryView 'e.addEventListener("mouseover",l=>{l.buttons===1&&c(n,!0)})' 'e.addEventListener("mouseover",l=>{const clickOnly=Number(r.getCurrentDevice()?.deviceType?.id)===2964&&r.current键盘设置页SubpageIndex===A.磁轴设置&&["单选","多选"].includes(K.按键选择方式)&&!e.closest("svg")?.hasAttribute("data-x98-lighting-board");l.buttons===1&&!clickOnly&&c(n,!0)})'
$geometryView = Replace-Once $geometryView ':h.keyColor=u.penColor,r.当前选中按键_单键=a' ':h.keyColor=Number(r.getCurrentDevice()?.deviceType?.id)===2964&&u.isRandomColor?Math.floor(Math.random()*16777216):u.penColor,x98SyncPaintFaces(e.root,a),r.当前选中按键_单键=a'
$geometryView = Replace-Once $geometryView 'const d=e.ui.status?.default?.id[t]?.getBBox();' @'
const key=e.ui.x98GeometryKey;
let bounds;
if(key&&Number(r.getCurrentDevice()?.deviceType?.id)===2964){
    bounds=x98Bounds.get(key);
    if(!bounds){bounds=new Map();x98Bounds.set(key,bounds)}
}
let d=bounds?.get(t);
if(!d){
    const keyNode=e.ui.status?.default?.id[t];
    d=keyNode?.getBBox();
    const dy=Number(keyNode?.dataset.x98Dy||0);
    if(dy&&d)d={x:d.x,y:d.y+dy,width:d.width,height:d.height};
    if(d?.width>0&&d.height>0)bounds?.set(t,d);
}
'@
$indexInput = if (Test-Path -LiteralPath $originalIndex) { $originalIndex } else { $indexPath }
$bundleInput = if (Test-Path -LiteralPath $originalBundle) { $originalBundle } else { $bundlePath }
Assert-Hash $indexInput $indexHash
Assert-Hash $bundleInput $bundleHash
$index = [IO.File]::ReadAllText($indexInput)
$bundle = [IO.File]::ReadAllText($bundleInput)

$index = Replace-Once $index '<title>GearHub</title>' '<title>GearHub</title><link rel="stylesheet" href="./assets/perfis-x98he.css">'
$bundle = Replace-Once $bundle 'r=new ZC(n.cloneNode,n.componentInfo,e),t_.set(e,r),cv.add(r)' 'r=new ZC(n.cloneNode,n.componentInfo,e),r.x98GeometryKey=t,t_.set(e,r),cv.add(r)'
$bundle = Replace-Once $bundle "font-family: 'var(--font-family-regular)', sans-serif;" 'font-family: var(--font-family-regular), sans-serif;'
$bundle = Replace-Once $bundle 'w:"265px",h:"100%",style:{backgroundColor:"#3E3E34"' 'className:isX98ProfileDevice()?"attackshark-sidebar x98-sidebar":"attackshark-sidebar",w:"265px",h:"100%",style:{backgroundColor:"#202a34"'
$bundle = Replace-Once $bundle 'w:225,style:{backgroundColor:"#464646"' 'className:isX98ProfileDevice()&&ie.length===1&&v.getCurrentDevice().deviceType.connect==="usb"?"attackshark-device-card x98-device-single":"attackshark-device-card",w:225,style:{backgroundColor:"#2d3945"'
$bundle = Replace-Once $bundle 'padding:"15px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"206px",flex:"1 1 206px"' 'padding:"14px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"0",flex:"0 0 auto"'
$bundle = Replace-Once $bundle 'd.jsx(_O,{children:d.jsx(te,{type:"设备型号",text:v.getCurrentDevice().deviceType.displayName??""})})' 'd.jsx(ProfileX98Device,{device:v.getCurrentDevice()})'
# Use the theme accent as the initial paint color in both editor states.
$bundle = Replace-Once $bundle 'async updateKeyboardColors(){try{const e=this.keyboardSvg;' 'async updateKeyboardColors(){try{const e=this.keyboardSvg;if(x98SyncPaintEditor(this))return;'
$bundle = Replace-Once $bundle 'const i=t.cloneNode(!0);return["#default","#current","#current_hover"]' 'const i=t.cloneNode(!0);if(x98PaintFrameInk(i,e))return i;return["#default","#current","#current_hover"]'
$bundle = Replace-Once $bundle 'totalFrame:[],penColor:7439601,' 'totalFrame:[],penColor:0xffd634,'
$bundle = Replace-Once $bundle '_penColor:7439601,get penColor()' '_penColor:0xffd634,get penColor()'

$bundle = Replace-Once $bundle 'd.jsx(R,{type:"左右",w:188,style:{flexWrap:"wrap",justifyContent:"flex-start",gap:"22px"},children:ie.map' 'd.jsx(R,{className:"x98-device-list",type:"左右",w:188,style:{flexWrap:"wrap",justifyContent:"flex-start",gap:"22px"},children:ie.map'
$bundle = Replace-Once $bundle 'return d.jsx(R,{type:"左右",children:d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(vJ,{type:Ge,status:et?"on":"off",deviceName:ye??""' 'return d.jsxs(R,{type:"左右",className:et&&Number(Se)===2964?"attackshark-device-credit-row":undefined,children:[d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(vJ,{type:Ge,status:et?"on":"off",deviceName:ye??""'
$bundle = Replace-Once $bundle 'style:{margin:0}})})},Se+"_"+_e.toString())' 'style:{margin:0}})}),et&&Number(Se)===2964&&d.jsx(ProfileX98Credit,{})]},Se+"_"+_e.toString())'
$bundle = Replace-Once $bundle 'children:[d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(vJ,{type:Ge,status:et?"on":"off",deviceName:ye??"",onClick:()=>{' 'children:[d.jsx(et&&Number(Se)===2964&&ie.length===1&&H==="usb"?ProfileX98SingleDeviceButton:ProfileX98DeviceSwitch,{type:Ge,online:et,deviceName:ye??"",onClick:()=>{'
$bundle = Replace-Once $bundle 'style:{margin:0}})}),et&&Number(Se)===2964&&d.jsx(ProfileX98Credit,{})' 'style:{margin:0}}),et&&Number(Se)===2964&&d.jsx(ProfileX98Credit,{})'
$bundle = Replace-Once $bundle 'v.getCurrentDevice().deviceType.connect!=="usb"&&d.jsxs(R,{type:"左右",w:188' 'v.getCurrentDevice().deviceType.connect&&v.getCurrentDevice().deviceType.connect!=="usb"&&d.jsxs(R,{type:"左右",w:188'
$bundle = Replace-Once $bundle 'style:{flex:"1 1 0%",position:"relative",zIndex:b.isHighlightKeyboard?2:1' 'className:"attackshark-keyboard-deck",style:{flex:"1 1 0%",position:"relative",zIndex:b.isHighlightKeyboard?2:1'
$bundle = Replace-Once $bundle 'K=w=>{k[w]?.disabled||(o(!0),n(w>b.current键盘设置页SubpageIndex?"right":"left"),i(b.current键盘设置页SubpageIndex),b.current键盘设置页SubpageIndex=w,b.current磁轴设置SubpageIndex=0,setTimeout(()=>{o(!1)},300)),b.reset_键盘状态_UI层()}' 'K=w=>{if(k[w]?.disabled||w===b.current键盘设置页SubpageIndex)return;b.current键盘设置页SubpageIndex=w,b.current磁轴设置SubpageIndex=0,b.reset_键盘状态_UI层()}'
$bundle = Replace-Once $bundle '[t,i]=h.useState(b.current键盘设置页SubpageIndex),[r,n]=h.useState("right"),[a,o]=h.useState(!1),[l,s]=h.useState(!1)' '[l,s]=h.useState(!1)'
$bundle = Replace-Once $bundle 'animation:`${r==="right"?"slideRight":"slideLeft"} 0.3s cubic-bezier(0.4, 0, 0.2, 1)`' 'animation:"none"'
$bundle = Replace-Once $bundle 'd.jsxs(qN,{mode:k,isHover:' 'd.jsxs(qN,{className:"attackshark-keycap","data-stock-accent":k==="常规"&&/^(Escape|Space|Enter|NumpadEnter|ArrowUp|ArrowDown|ArrowLeft|ArrowRight)$/.test(_.code)?true:undefined,mode:k,isHover:'
$bundle = Replace-Once $bundle 'case"常规":return"#3e3e3e";case"已修改":return"#58BAA8"' 'case"常规":return"var(--x98-key)";case"已修改":return"var(--color-key-background-changed)"'
$bundle = Replace-Once $bundle 'case"LightEffects":case"LightCustomization":l=await n();break' 'case"LightEffects":case"LightCustomization":l=d.jsx(R,{className:"attackshark-light-preview",w:"full",h:"full",children:await n()});break'
$bundle = Replace-Once $bundle 'd.jsx(it,{text:e.读取设备配置,onClick:()=>{if(v.isInWirelessMode){v.isShowReadDeviceConfigPrompt=!0;return}b.读取设备配置()},disabled:!b.isDeviceConnected,w:130,h:35})' 'd.jsx("button",{type:"button",className:"attackshark-read-device",disabled:!b.isDeviceConnected,onClick:()=>{if(v.isInWirelessMode){v.isShowReadDeviceConfigPrompt=!0;return}b.读取设备配置()},children:e.读取设备配置})'
$bundle = Replace-Once $bundle 'Tm=e=>d.jsx(R,{type:"上下",w:e.w||150,h:e.h||"full",style:{backgroundColor:e.backgroundColor||"#3E3E3E",borderRadius:e.borderRadius||"12px",justifyContent:"space-around",width:"150px",overflow:"auto",scrollbarWidth:"thin",alignItems:"flex-start",zoom:.82}' 'Tm=e=>d.jsx(R,{className:"attackshark-section-menu",type:"上下",w:e.w||168,h:e.h||"full",style:{backgroundColor:e.backgroundColor||"#25313d",borderRadius:e.borderRadius||"10px",justifyContent:"flex-start",width:"168px",overflow:"auto",scrollbarWidth:"thin",alignItems:"flex-start"}'
$bundle = Replace-Once $bundle 'o.root.getBoundingClientRect().width;const l=o.show(p=>e.isSelected&&!e.disabled?p.selected:p.unselected);fe.setText(l.id.title,e.text||i.未选择按键),kO(l.id.title);' 'const l=o.show(p=>e.isSelected&&!e.disabled?p.selected:p.unselected);fe.setText(l.id.title,e.text||compactX98EmptyLabel(i));'
$legacyTooltip = [regex]::Match($bundle, 'function kO\(e,t\)\{.*?(?=const Ja=)', [Text.RegularExpressions.RegexOptions]::Singleline)
if (!$legacyTooltip.Success) { throw 'O componente de dicas do driver nao foi encontrado.' }
$bundle = Replace-Once $bundle $legacyTooltip.Value ''
$bundle = Replace-Once $bundle 'e.text??(e.keyCode?i[e.keyCode]:t.未选择按键)' 'e.text??(e.keyCode?i[e.keyCode]:compactX98EmptyLabel(t))'
$bundle = Replace-Once $bundle 'divRef:o,type:"上下___交叉轴居左",w:i,style:{position:"fixed",backgroundColor:"#B4EFE4",boxShadow:"0px 2px 8px rgba(0, 0, 0, 0.15)",borderRadius:"8px",padding:"12px"' 'divRef:o,className:"attackshark-help-tip",type:"上下___交叉轴居左",w:i,style:{position:"fixed",backgroundColor:"var(--x98-tooltip)",boxShadow:"0 4px 14px #17171730",borderRadius:"8px",padding:"12px"'
$bundle = Replace-Once $bundle 'position:"absolute",backgroundColor:"#B4EFE4",boxShadow:"4px 4px 8px -4px rgba(0, 0, 0, 0.15)"' 'position:"absolute",backgroundColor:"var(--x98-tooltip)"'
$bundle = Replace-Once $bundle 'const i=await this.dev.getCurrentProfile()??0;this.dj.KB改键设置.当前按键层=i,this.prev按键层索引=i,await this.___获取所有按键信息(i)' 'const i=await this.dev.getCurrentProfile();if(!Number.isInteger(i))return;this.dj.KB改键设置.当前按键层=i;this.prev按键层索引=i;notifyX98Profile(this.dj,i);await this.___获取所有按键信息(i)'
$nativeSlotSwitch = 'this.dj.按键层切换事件="ing_调用中",await Me.stopLight(this.dj.deviceType),await this.dev.setCurrentProfile(t)&&(await this.___获取所有按键信息(t),this.prev按键层索引=t),await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.按键层切换事件="none_调用结束"'
$bundle = Replace-Once $bundle $nativeSlotSwitch ('if(Number(this.dj.deviceType.id)===2964){await switchX98Profile(this,t);return}' + $nativeSlotSwitch)
$bundle = Replace-Once $bundle 'const t=await this.dev.getCurrentProfile()??0;this.本地存储的按键信息=Oe.getLocalStorage(Lt+"_"+this.dev.deviceType.id)??{configs:[],磁轴:[],fnConfigs:[]},this.dj.KB改键设置.当前按键层=t,this.prev按键层索引=t,await this.___获取所有按键信息(t)' 'const confirmed=await this.dev.getCurrentProfile(),t=confirmed??0;this.本地存储的按键信息=Oe.getLocalStorage(Lt+"_"+this.dev.deviceType.id)??{configs:[],磁轴:[],fnConfigs:[]},this.dj.KB改键设置.当前按键层=t,this.prev按键层索引=t,notifyX98Profile(this.dj,confirmed),await this.___获取所有按键信息(t)'
$bundle = Replace-Once $bundle 'checkLightChange=async()=>{const t=this.dj.light.data[this.dj.light.lightType]' 'checkLightChange=async()=>{if(window.x98Preview?.transport==="snapshot-only"||await processX98Lighting(this)||await syncX98SlotLighting(this))return;const t=this.dj.light.data[this.dj.light.lightType]'
$bundle = Replace-Once $bundle 'await this.dev.setLightSetting(i)&&(this.prevLight=i)' 'const index=x98ConfirmedSlots.get(this.dj);if(await canEditX98SlotLighting(this,index)&&await this.dev.setLightSetting(i)){this.prevLight=i;await rememberX98SlotLighting(this,index)}'
$bundle = Replace-Once $bundle 'await this.dev.setLightPic(t,this.dj.灯效编辑.写入自定义层_index)' 'const index=x98ConfirmedSlots.get(this.dj),layer=this.dj.灯效编辑.写入自定义层_index;if(await canEditX98SlotLighting(this,index)&&await this.dev.setLightPic(t,layer)&&this.prevLight?.type==="LightUserPicture"&&this.prevLight.option===layer)await rememberX98SlotLighting(this,index)'
$bundle = Replace-Once $bundle 'children:d.jsx(yJ,{})}),enabled:!v.isNoLocalConfig()&&v.isShowSharingPage' 'children:d.jsx(ProfileX98Page,{})}),enabled:isX98ProfileDevice()||!v.isNoLocalConfig()&&v.isShowSharingPage'
$bundle = Replace-Once $bundle 'e.writeConfig=async t=>{const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:' 'e.writeConfig=async(t,l)=>{if(!l){const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:'
$bundle = Replace-Once $bundle 'const o=Buffer.from(a).toString(),l=JSON.parse(o);if(!l)return{errCode:4' 'const o=Buffer.from(a).toString();l=JSON.parse(o)}if(!l)return{errCode:4'
$bundle = Replace-Once $bundle 'onSave:w=>{v.showSaveToMyWorkDialog=!0,v.layerToShare=w}' 'onSave:w=>{if(isX98ProfileDevice())return openX98ProfilePage(w);v.showSaveToMyWorkDialog=!0,v.layerToShare=w}'
$bundle = Replace-Once $bundle 'Y=h.useMemo(()=>A.map(U=>U.page),[A])' 'Y=h.useMemo(()=>{x98AccountPageIndex=A.findIndex(U=>U.icon==="个人中心"&&U.enabled);x98LightingPageIndex=A.findIndex(U=>U.icon==="灯光设置"&&U.enabled);x98LocalPageIndex=A.findIndex(U=>U.icon==="本地配置");x98CommunityPageIndex=A.findIndex(U=>U.icon==="社区共享"&&U.enabled);x98KeyboardPageIndex=A.findIndex(U=>U.icon==="键盘设置"&&U.enabled);x98MacroPageIndex=A.findIndex(U=>U.icon==="宏编辑"&&U.enabled);x98FnPageIndex=A.findIndex(U=>U.icon==="Fn层设置"&&U.enabled);x98DevicePageIndex=A.findIndex(U=>U.icon==="更多"&&U.enabled);x98SettingsPageIndex=A.findIndex(U=>U.icon==="x98-settings"&&U.enabled);x98QuickTestPageIndex=A.findIndex(U=>U.icon==="x98-test"&&U.enabled);return A.map(U=>U.page)},[A])'
$bundle = Replace-Once $bundle 'd.jsx(fJ,{text:U.text??"",isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:' 'd.jsx(ProfileX98NavItem,{text:profileX98NavLabel(U),isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:'
$bundle = Replace-Once $bundle '},Se]},[Fe(),v.getCurrentDevice().deviceType.other?.screen' '},Se,{text:x98Short("Teste rápido")||"Quick test",icon:"x98-test",page:isX98ProfileDevice()?d.jsx(ProfileX98QuickTest,{}):null,enabled:isX98ProfileDevice()},{text:v.languageCode==="pt"?"Início":"Home",icon:"x98-home",page:isX98ProfileDevice()?d.jsx(X98Home,{}):null,enabled:isX98ProfileDevice()},{...Se,icon:"x98-settings",text:v.languageCode==="pt"?"Configurações":"Settings",page:d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(nJ,{})}),enabled:isX98ProfileDevice()}]},[Fe(),v.getCurrentDevice().deviceType.id,v.getCurrentDevice().deviceType.other?.screen'
$bundle = Replace-Once $bundle 'U.enabled&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0)' 'U.enabled&&v.currentHomePageIndex!==Z&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0,refreshMenu())'
$sideNavStart = $bundle.IndexOf('A.map((U,Z)=>U.enabled&&d.jsx(h.Suspense', [StringComparison]::Ordinal)
$sideNavEnd = if ($sideNavStart -ge 0) { $bundle.IndexOf(',d.jsx(R,{type:"上下",w:"full",style:{flex:"1 1 0%"}})', $sideNavStart, [StringComparison]::Ordinal) } else { -1 }
if ($sideNavEnd -le $sideNavStart) { throw 'Estrutura de navegação do driver não reconhecida.' }
$originalSideNav = $bundle.Substring($sideNavStart, $sideNavEnd-$sideNavStart)
$bundle = Replace-Once $bundle $originalSideNav ('isX98ProfileDevice()?d.jsx(X98SideNav,{pages:A,current:v.currentHomePageIndex,subpage:b.current键盘设置页SubpageIndex,refresh:refreshMenu}):'+$originalSideNav)
$navSpacer = ',d.jsx(R,{type:"上下",w:"full",style:{flex:"1 1 0%"}}),d.jsx(R,{type:"上下",w:"full",children:d.jsxs(R,{type:"上下",className:isX98ProfileDevice()&&ie.length===1'
$bundle = Replace-Once $bundle $navSpacer ($navSpacer.Replace(',d.jsx(R,{type:"上下",w:"full",style:{flex:"1 1 0%"}})',',!isX98ProfileDevice()&&d.jsx(R,{type:"上下",w:"full",style:{flex:"1 1 0%"}})'))
$bundle = Replace-Once $bundle 'd.jsx(R,{type:"上下",w:"full",children:d.jsxs(R,{type:"上下",className:isX98ProfileDevice()&&ie.length===1' 'd.jsx(R,{className:isX98ProfileDevice()?"x98-sidebar-device":undefined,type:"上下",w:"full",children:d.jsxs(R,{type:"上下",className:isX98ProfileDevice()&&ie.length===1'
$bundle = Replace-Once $bundle 'SJ=()=>{ze();' 'SJ=()=>{ze(false,12);const[,refreshMenu]=h.useReducer(value=>value+1,0);const deviceCompany=v.getCurrentDevice().deviceType.company;const topLogo=h.useMemo(()=>`${Ha(deviceCompany)}/topnav_logo.png`,[Ba.currentCompany,deviceCompany]);'
$bundle = Replace-Once $bundle 'src:Ha()+"/topnav_logo.png",alt:v.driverDisplayName,height:87' 'src:isX98ProfileDevice()?Ire:topLogo,className:isX98ProfileDevice()?"x98-mark":undefined,alt:v.driverDisplayName,height:87'
$bundle = Replace-Once $bundle 'src:Ha(v.getCurrentDevice().deviceType.company)+"/topnav_logo.png",alt:v.driverDisplayName,height:87' 'src:isX98ProfileDevice()?Ire:topLogo,className:isX98ProfileDevice()?"x98-mark":undefined,alt:v.driverDisplayName,height:87'
$bundle = Replace-Once $bundle 'ze=(e=!1)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(60),o=h.useRef(!0)' 'ze=(e=!1,maxRate=60)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(maxRate),o=h.useRef(!0)'
$bundle = Replace-Once $bundle 'h.useEffect(()=>{let U=null;const Z=()=>{v.isMouseMoving||(v.isMouseMoving=!0),v.mouseIdleDuration=0,U&&(clearInterval(U),U=null),v.isMouseMoving=!1,U=setInterval(()=>{v.mouseIdleDuration+=1},1e3)};return document.addEventListener("mousemove",Z),()=>{document.removeEventListener("mousemove",Z),U&&clearInterval(U)}},[])' 'h.useEffect(()=>trackX98PointerActivity(v),[])'
$bundle = Replace-Once $bundle 'Cx=e=>{const[t,i]=h.useState(e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{FQ(e).then(i)},[]),t}' 'Cx=e=>{const[t,i]=h.useState(e&&e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{if(!e){i(null);return}let active=true;FQ(e).then(page=>{if(active)i(page)});return()=>{active=false}},[e]),e?t:null}'
$bundle = Replace-Once $bundle 'await this.___checkFn层索引变化(),this.dj.按键修改动作===void 0' 'await this.___checkFn层索引变化(),await processX98FnPreset(this),await processX98Snapshot(this),await processX98Restore(this),this.dj.按键修改动作===void 0'
$bundle = Replace-Once $bundle 'await this.check磁轴按键校准(),await this.checkScreenChange()' 'await (x98CalibrationSessions.has(this.dj)?processX98Calibration(this):this.check磁轴按键校准()),await this.checkScreenChange()'
$bundle = Replace-Once $bundle 'const i=await this.dev.getReportRate();i!==void 0&&(this.dj.其他设置.reportRate=le(i),this.prevReportRate=le(i));const r=await this.dev.getAutoOsen()' 'if(isX98RateDevice(this.dj)){setX98ReportedRate(this,undefined);setX98ReportedRate(this,await readX98ReportRate(this.dev,this.dj))}else{const i=await this.dev.getReportRate();i!==void 0&&(this.dj.其他设置.reportRate=le(i),this.prevReportRate=le(i))}const r=await this.dev.getAutoOsen()'
$bundle = Replace-Once $bundle 'this.___checkChanges(this.prevReportRate,this.dj.其他设置.reportRate,async()=>{await this.dev.setReportRate(this.dj.其他设置.reportRate)&&(this.prevReportRate=le(this.dj.其他设置.reportRate))})' 'isX98RateDevice(this.dj)?await applyX98RequestedRate(this):this.___checkChanges(this.prevReportRate,this.dj.其他设置.reportRate,async()=>{await this.dev.setReportRate(this.dj.其他设置.reportRate)&&(this.prevReportRate=le(this.dj.其他设置.reportRate))})'
$bundle = Replace-Once $bundle 'await this.dev.reset(!ay);const n=' 'await trackX98Reset(this,!ay);const n='
$bundle = Replace-Once $bundle 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()' 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件==="ing_调用中"&&Number(this.dj.deviceType.id)===2964&&window.dispatchEvent(new CustomEvent("attackshark-x98he-reset",{detail:this.dj})),this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()'
$bundle = Replace-Once $bundle 'o.current&&(e?a(60):s?a(1):v.isMouseMoving?a(60):v.mouseIdleDuration>3?a(1):a(60))' 'o.current&&(e?a(60):s?a(1):v.mouseIdleDuration>3&&!v.isMouseMoving?a(1):a(30))'
$bundle = Replace-Once $bundle 'h.useEffect(()=>{const l=1e3/n,s=u=>{if(o.current)try{r.current||(r.current=u),u-r.current>=l&&o.current&&(t(y=>(y+1)%1e5),r.current=u),o.current&&(i.current=requestAnimationFrame(s))}catch{i.current&&(cancelAnimationFrame(i.current),i.current=void 0)}};return i.current=requestAnimationFrame(s),()=>{i.current&&(cancelAnimationFrame(i.current),i.current=void 0)}},[n,o.current])' @'
h.useEffect(()=>subscribeX98Ui(Math.min(n,maxRate),()=>t(value=>(value+1)%1e5)),[n,maxRate])
'@
$bundle = Replace-Once $bundle 'onRefresh:({ui:_,initialFontSize:y})=>{if(!(!_||typeof _.hideAll!="function"))try{_.hideAll();' 'onRefresh:({ui:_,initialFontSize:y})=>{if(!(!_||typeof _.hideAll!="function"))try{const signature=JSON.stringify([r,a,o,t.text,t.w,t.h,window.innerWidth,t.style,t.customizedTextColor,t.customizedHoverTextColor,t.customizedCurrentTextColor,t.customizedBackgroundColor,t.customizedCurrentBackgroundColor,t.customizedHoverBackgroundColor]);if(l.current?.lastRefresh===signature)return;_.hideAll();'
$bundle = Replace-Once $bundle 'g.id.title.style.fontSize=`${k*p}px`,w++;w>=K}}catch{}}}' 'g.id.title.style.fontSize=`${k*p}px`,w++;w>=K}if(l.current)l.current.lastRefresh=signature}catch{}}}'
$bundle = Replace-Once $bundle 'it=e=>{let t={};return new Set([]).has(e.text)' 'it=e=>{let t={backgroundColor:"var(--x98-yellow)",textColor:"var(--x98-ink)",currentBackgroundColor:"var(--x98-yellow-hover)",currentTextColor:"var(--x98-ink)",hoverBackgroundColor:"var(--x98-yellow-hover)",hoverTextColor:"var(--x98-ink)"};return new Set([]).has(e.text)'
$bundle = Replace-Once $bundle 'd.jsx(R,{type:"左右",style:{padding:"0 20px"},children:d.jsx(te,{type:"正文内容",text:v.currentUser?.name??""})})' 'd.jsx(ProfileX98AccountLink,{pages:A})'
$bundle = Replace-Once $bundle 'case"pt":return"Português"' 'case"pt":return"Português (Brasil)"'
$bundle = Replace-Once $bundle 'd.jsx(dO,{text:ti(v.languageCode),isCurrent:i' 'd.jsx(dO,{text:v.languageCode==="pt"?"Português":ti(v.languageCode),isCurrent:i'
$bundle = Replace-Once $bundle 'p&&v)try{const k=localStorage.getItem("currentLanguage")' 'p&&v)try{addProfileX98Locale();const k=localStorage.getItem("currentLanguage")'
$bundle = Replace-Once $bundle 'E=s.existsSync(S)&&k?k:Vd(p)' 'E=v.languageOptions.some(option=>option.languageCode===k)?k:Vd(p)'
$bundle = Replace-Once $bundle 'onSelect:U=>{v.languageCode=U,r(!1)}' 'onSelect:U=>{v.languageCode=U,document.documentElement.lang=U==="pt"?"pt-BR":U,r(!1)}'
$bundle = Replace-Once $bundle 'return Tl.set(e,i),i}catch{const i=Tl.get("cn")' 'return e==="pt"&&Object.assign(i,{"磁轴设置":"Switches magnéticos","按键已修改":"Tecla modificada","按键已禁用":"Tecla desativada","轴体类型":"Tipo de switch","恢复按键":"Restaurar tecla","行程校准":"Calibrar curso","社区分享":"Comunidade","宏设置":"Macros","Fn层设置":"Camada Fn","读取设备配置":"Ler do teclado","行程设置":"Curso das teclas","轴体设置":"Tipo de switch","模拟测试":"Simulação","写入自定义层":"Gravar na camada","读取自定义层":"Ler da camada","保存静态灯效":"Salvar efeito estático","自定义按键":"Mapeamento","高级键":"Teclas avançadas","其他设置":"Outros ajustes","灯光播放模式":"Variação","灯光亮度":"Brilho","灯光速度":"Velocidade"}),Tl.set(e,i),i}catch{const i=Tl.get("cn")'
$hook = 'jQ=({type:e,onSave:t})=>{ze();'
$refreshHook = 'const[,refreshProfileX98Aliases]=h.useReducer(n=>n+1,0);h.useEffect(()=>{window.addEventListener("attackshark-x98he-alias-change",refreshProfileX98Aliases);return()=>window.removeEventListener("attackshark-x98he-alias-change",refreshProfileX98Aliases)},[]);'
$bundle = Replace-Once $bundle $hook ($hook + $refreshHook)

foreach ($rule in @(@{ Name='C'; Index='f()'; Suffix='f()+1' }, @{ Name='j'; Index='B'; Suffix='B+1' })) {
    $pattern = '(' + $rule.Name + '=e==="keyboardSettings"\?)(`[^`]+\$\{' +
        [regex]::Escape($rule.Suffix) + '\}`)(?=:)'
    $matches = [regex]::Matches($bundle, $pattern)
    if ($matches.Count -ne 1) { throw 'Nao foi possivel identificar o seletor de perfis.' }
    $match = $matches[0]
    $replacement = $match.Groups[1].Value + 'profileX98LocalLabel(' + $rule.Index + ',' + $match.Groups[2].Value + ')'
    $bundle = Replace-Once $bundle $match.Value $replacement
}

$bundle = Replace-Once $bundle 'onClick:E,children:d.jsx("span",{children:C})' 'onClick:E,"data-x98-tip":C,className:e==="keyboardSettings"&&isX98ProfileDevice()?"attackshark-slot-trigger":undefined,children:d.jsx("span",{style:{maxWidth:"100%",overflow:"hidden",textOverflow:"ellipsis",whiteSpace:"nowrap"},children:C})'
$bundle = Replace-Once $bundle 'style:{flex:1,textAlign:"center"},children:j' '"data-x98-tip":j,style:{flex:1,minWidth:0,paddingRight:"14px",textAlign:"center",overflow:"hidden",textOverflow:"ellipsis",whiteSpace:"nowrap"},children:j'
$bundle = Replace-Once $bundle 'd.jsx("button",{style:{width:"88px",height:"43px",background:"#3E3E3E",borderRadius:"16px"' 'd.jsx("button",{className:isX98ProfileDevice()?"x98-login":undefined,style:{width:"88px",height:"43px",background:"#3E3E3E",borderRadius:"16px"'
$bundle = Replace-Once $bundle 'd.jsx("button",{style:{width:"88px",height:"43px",background:"transparent",border:"none",fontFamily:"PingFang SC",fontStyle:"normal",fontWeight:500,fontSize:"16px",lineHeight:"22px",color:"#3E3E3E"' 'd.jsx("button",{className:isX98ProfileDevice()?"x98-register":undefined,style:{width:"88px",height:"43px",background:"transparent",border:"none",fontFamily:"PingFang SC",fontStyle:"normal",fontWeight:500,fontSize:"16px",lineHeight:"22px",color:"#3E3E3E"'
$bundle = Replace-Once $bundle 'children:[d.jsx("div",{style:{width:"130px",height:"35px",borderRadius:"12px",border:"1px solid #ccc"' 'children:[d.jsx(e==="fnSettings"&&isX98ProfileDevice()?"button":"div",{...(e==="fnSettings"&&isX98ProfileDevice()?{type:"button",disabled:x,"aria-expanded":r,onKeyDown:event=>{if(event.key==="Escape"&&r){event.preventDefault();n(false)}}}:{}),style:{width:"130px",height:"35px",borderRadius:"12px",border:"1px solid #ccc"'
$bundle = Replace-Once $bundle 'className:e==="keyboardSettings"&&isX98ProfileDevice()?"attackshark-slot-trigger":undefined,children:d.jsx("span"' 'className:isX98ProfileDevice()?e==="keyboardSettings"?"attackshark-slot-trigger":e==="fnSettings"?"x98-fn-trigger":undefined:undefined,children:d.jsx("span"'
$bundle = Replace-Once $bundle 'className:"dropdown-menu",style:{width:"130px"' 'className:isX98ProfileDevice()?e==="keyboardSettings"?"dropdown-menu attackshark-slot-dropdown":e==="fnSettings"?"dropdown-menu x98-fn-dropdown":"dropdown-menu":"dropdown-menu",style:{width:"130px"'

# Keep the firmware effect handler and color picker.
$fxStart = $lightingView.IndexOf('e.jsxs(s,{type:"上下",w:"full",h:"full",style:{},children:[e.jsx(s,{type:"左右___主轴居中",children:e.jsxs(s,{type:"上下",children:[e.jsx(s,{h:20})')
$fxEnd = $lightingView.IndexOf(',v&&e.jsx(me,{onClose:()=>b(!1),onTurnOnIot:E})',$fxStart)
if($fxStart -lt 0 -or $fxEnd -le $fxStart){throw 'Estrutura de efeitos desconhecida.'}
$legacyFx = $lightingView.Substring($fxStart,$fxEnd-$fxStart)
$fxHandler = 'if(a){R.error(o.省电模式下无法设置灯效||"省电模式下无法设置灯效",h.toastOptions);return}if(!d&&(x==="LightMusicFollow2"||x==="LightScreenColor")){b(!0);return}n.light.lightType=x'
if(!$legacyFx.Contains($fxHandler)){throw 'Seletor de efeitos incompatível.'}
$studio = @'
e.jsx(X98LightStudio,{
    current:D,items:j.filter(x=>x!=="LightMusicFollow2"&&x!=="LightScreenColor").map(x=>({value:x,name:o[x]||x})),effects:n.light.data,disabled:a,labels:o,
    onApply:(x,draft)=>applyX98LightEffect(n,x,draft),
    warning:a?o.省电模式下无法设置灯效:null
})
'@
$lightingView = Replace-Once $lightingView $legacyFx ('Number(n.deviceType?.id)===2964?'+$studio+':'+$legacyFx)
$lightingView = Replace-Once $lightingView 'l=N($.LightEffects),C=Object.keys(n.light.data)' 'l=N(Number(n.deviceType?.id)===2964?null:$.LightEffects),C=Object.keys(n.light.data)'
$lightingView = Replace-Once $lightingView 'if(!d&&(n.light.lightType==="LightMusicFollow2"||n.light.lightType==="LightScreenColor")){n.light.lightType=' 'if(Number(n.deviceType?.id)!==2964&&!d&&(n.light.lightType==="LightMusicFollow2"||n.light.lightType==="LightScreenColor")){n.light.lightType='


# Detached views should not be retained by the registry. Parse once, without
# duplicating the whole SVG and scanning artwork that has no paint references.
$bundle = Replace-Once $bundle 'd1=new WeakMap,cv=new Set;class ZC' 'd1=new WeakMap,cv=new WeakSet;class ZC'
$bundle = Replace-Once $bundle 'const l=o.children[0]?.cloneNode(!0);if(o.innerHTML="",!l)return null;if(l instanceof SVGElement){const s=new Map;' 'const l=o.firstElementChild;if(!l)return null;l.remove();if(l instanceof SVGElement&&n.includes("url(#__id__")){const s=new Map;'
$bundle = Replace-Once $bundle 'w:"full",h:"100dvh",style:{backgroundColor:"#F9F9F9",flex:"1 1 0%",minWidth:"1015px"' 'className:isX98ProfileDevice()?"x98-shell":undefined,w:"full",h:"100dvh",style:{backgroundColor:"#F9F9F9",flex:"1 1 0%",minWidth:"1015px"'
$bundle = Replace-Once $bundle 'd.jsx(R,{type:"左右",w:"full",h:un.isMousePage?"85%":"full",style:{flex:"1 1 auto"},children:M()})' 'd.jsx(R,{className:"x98-stage",type:"左右",w:"full",h:un.isMousePage?"85%":"full",style:{flex:"1 1 auto"},children:M()})'
# The compact X98 interface works below the vendor's modal minimum of 1280 × 720.
$bundle = Replace-Once $bundle 'y&&!f&&d.jsx(d.Fragment,{children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"full",style:{backgroundColor:"rgba(0, 0, 0, 1)"' 'y&&!f&&(!isX98ProfileDevice()||innerWidth<760||innerHeight<650)&&d.jsx(d.Fragment,{children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"full",style:{backgroundColor:"rgba(0, 0, 0, 1)"'
$bundle = Replace-Once $bundle 'children:e("注册")})]}),Ct&&d.jsx(R,{w:"full",h:"full",type:"左右",style:{paddingRight:"20px"}' 'children:e("注册")})]}),isX98ProfileDevice()&&d.jsxs("div",{className:"x98-header-tools",children:[d.jsx(X98HeaderTools,{})]}),isX98ProfileDevice()?d.jsx(X98WindowControls,{}):Ct&&d.jsx(R,{w:"full",h:"full",type:"左右",style:{paddingRight:"20px"}'
$bundle = Replace-Once $bundle 'zn.operateElectron("hide")},style:{background:"none"' 'zn.operateElectron("hide")},"aria-label":v.languageCode==="pt"?"Minimizar":"Minimize",style:{background:"none"'
$bundle = Replace-Once $bundle 'zn.operateElectron(G?"unmaximize":"maximize")}catch{}},style:{background:"none"' 'zn.operateElectron(G?"unmaximize":"maximize")}catch{}},"aria-label":v.languageCode==="pt"?"Maximizar ou restaurar":"Maximize or restore",style:{background:"none"'
$bundle = Replace-Once $bundle 'zn.operateElectron("exit")},style:{background:"none"' 'zn.operateElectron("exit")},"aria-label":v.languageCode==="pt"?"Fechar":"Close",style:{background:"none"'

$bundle = Replace-Once $bundle 'd.jsx(eJ,{}),d.jsx(R,{type:"左右",style:{cursor:"pointer",whiteSpace:"nowrap",color:"black"}' 'd.jsx(eJ,{}),isX98ProfileDevice()?null:d.jsx(R,{type:"左右",style:{cursor:"pointer",whiteSpace:"nowrap",color:"black"}'

# Avoid synchronous SVG layout on every tab and locale refresh.
$bundle = Replace-Once $bundle 'Dm=lx(De(yO).tab_二级标签页_黑底白字);' 'DmLegacy=lx(De(yO).tab_二级标签页_黑底白字),Dm=props=>isX98ProfileDevice()?d.jsx(ProfileX98Tab,{...props,vertical:true}):d.jsx(DmLegacy,props);'
$bundle = Replace-Once $bundle 'pO=e=>{const t=at(),[i,r]=We.useState(window.innerWidth)' 'pO=props=>isX98ProfileDevice()?d.jsx(ProfileX98Tab,props):d.jsx(x98OriginalTab,props),x98OriginalTab=e=>{const t=at(),[i,r]=We.useState(window.innerWidth)'
$bundle = Replace-Once $bundle 'dO=e=>{ze();const t=at();return ct({ref:t,onInit:i=>{const r=De(tO).dropDownButton_语言切换(i)' 'dO=props=>isX98ProfileDevice()?d.jsx(ProfileX98Language,props):d.jsx(x98OriginalLang,props),x98OriginalLang=e=>{ze();const t=at();return ct({ref:t,onInit:i=>{const r=De(tO).dropDownButton_语言切换(i)'

# Cache the static outline only. Each mounted keyboard owns its interactive
# elements. Index the first node with each ID within its own SVG state.
$bundle = Replace-Once $bundle 'let c1=0;function QC(e,t)' 'const x98Artwork=new WeakMap();let c1=0;function QC(e,t)'
$bundle = Replace-Once $bundle 'd1.set(i,o)),o.innerHTML=n;const l=o.firstElementChild;if(!l)return null;l.remove();' @'
d1.set(i,o));const lighting=t==="Keyboard_102_SG9009_LightSettings";
const large=n.length>80000&&typeof t==="string"&&t.startsWith("Keyboard_102_SG9009")&&n.startsWith("<svg")&&(lighting||!n.includes("url("));
const cached=large&&x98Artwork.get(e);
if(cached)return cached.cloneNode(true);
// Remove only the stock glow on the X98 lighting drawing. Never cache duplicate URL references.
const markup=lighting&&large?n.replace(/<filter id="__id__\d+"[^>]*>[\s\S]*?<\/filter>/g,"").replace(/ filter="url\(#__id__\d+\)"/g,""):n;
const cacheable=large&&!markup.includes("url(");
o.innerHTML=cacheable?markup:n;const l=o.firstElementChild;if(!l)return null;l.remove();
// All four arrows are offset by 8 units in the 932 x 289 artwork.
// Align the whole cluster together, once per template. getBBox ignores its own transform.
if(l.getAttribute("width")==="932"&&l.getAttribute("height")==="289"&&typeof t==="string"&&t.startsWith("Keyboard_102_SG9009")){
    l.setAttribute("viewBox","0 -4 932 289");
    l.dataset.x98Layout="";
    if(lighting)l.dataset.x98LightingBoard="";
    if(t==="Keyboard_102_SG9009_Calibration")l.dataset.x98Calibration="";
    for(const arrow of l.querySelectorAll('g[id="#ArrowLeft"],g[id="#ArrowDown"],g[id="#ArrowRight"],g[id="#ArrowUp"]')){
        arrow.setAttribute("transform","translate(0 -8)");
        arrow.dataset.x98Dy="-8";
    }
}
if(cacheable){x98Artwork.set(e,l);return l.cloneNode(true)}
'@
$bundle = Replace-Once $bundle 'this.root.querySelectorAll("text, path").forEach(a=>{a&&a.style&&(a.style.pointerEvents="none")})' 'this.root.classList.add("x98-ui-svg"),this.root.getAttribute("width")==="932"&&this.root.getAttribute("height")==="289"&&this.root.classList.add("x98-board")'
$bundle = Replace-Once $bundle 'n[a]={root:l,id:{},ext:{}},Object.keys(o).forEach(s=>{try{const u=l.querySelector("#\\#"+s);u&&n[a]&&(n[a].id[s]=u)}catch{}})}catch{n[a]={root:null,id:{},ext:{}}}})}catch{}this.status=n}else' @'
n[a]={root:l,id:{},ext:{}};
if(Object.keys(o).length>32){
    const id=n[a].id;
    for(const item of l.querySelectorAll('[id^="#"]')){
        const key=item.id.slice(1);
        if(!Object.hasOwn(id,key)&&Object.hasOwn(o,key))id[key]=item;
    }
}else Object.keys(o).forEach(s=>{try{const u=l.querySelector("#\\#"+s);u&&n[a]&&(n[a].id[s]=u)}catch{}})
}catch{n[a]={root:null,id:{},ext:{}}}})}catch{}this.status=n;
if(this.root.hasAttribute("data-x98-calibration")&&Number(v.getCurrentDevice()?.deviceType?.id)===2964){
    try{x98MountCalibration(this.root,n.calibration?.id)}catch{/* Keep the native calibration controls usable. */}
}
}else
'@

# Keep the vendor's slot synchronization hooks but show just the top picker.
$bundle = Replace-Once $bundle 'children:[jQ({type:"keyboardSettings",onSave:w=>' 'className:isX98ProfileDevice()?"x98-old-slot":undefined,children:[jQ({type:"keyboardSettings",onSave:w=>'
$bundle = Replace-Once $bundle 'cn=e=>d.jsx(d.Fragment,{children:e.shouldLockScreen?' 'cn=e=>isX98ProfileDevice()?d.jsx(X98Load,e):d.jsx(d.Fragment,{children:e.shouldLockScreen?'
$bundle = Replace-Once $bundle 'text:Fe().加载中||"加载中..."' 'text:x98LoadingLabel(Fe().加载中)'
$bundle = Replace-Once $bundle 'text:e("初始化设备加载文本")' 'text:v.languageCode==="pt"?"Preparando o teclado…":e("初始化设备加载文本")'
$bundle = Replace-Once $bundle 'text:e("读取设备配置加载文本_有线模式")' 'text:v.languageCode==="pt"?"Lendo as configurações do teclado…":e("读取设备配置加载文本_有线模式")'
$bundle = Replace-Once $bundle 'text:e("读取设备配置加载文本_无线模式")' 'text:v.languageCode==="pt"?"Lendo as configurações pela conexão sem fio…":e("读取设备配置加载文本_无线模式")'
$bundle = Replace-Once $bundle 'text:e("恢复出厂提示文本")' 'text:v.languageCode==="pt"?"Restaurando as configurações de fábrica…":e("恢复出厂提示文本")'
$index = Replace-Once $index '<div id="app"></div>' '<div id="app"></div><div id="x98-boot" class="x98-load x98-load-cover" role="status"><img class="x98-mark" src="../company/company_AttackShark/default_logo.png" alt="Attack Shark"><div class="x98-loading-track" aria-hidden="true"></div><span>X98 HE</span></div>'
$fn = Replace-Once $fn 'children:[F({type:"fnSettings",onSave:' 'className:"x98-fn-layer",children:[F({type:"fnSettings",onSave:'
$bundle = $bundle.Replace('i.fn板载||"FN板载"', 'isX98ProfileDevice()&&v.languageCode==="pt"?"Editar Fn":i.fn板载||"FN板载"')
$communityView = $communityView.Replace('color:"#74EBD5"','color:"#ffd634"')
foreach($filter in @('S,s','S,l','f,x','f,j')){
    $state,$item = $filter.Split(',')
    $key = 't.jsx(m,{id:'+ $item +',style:{cursor:"pointer",display:"flex",alignItems:"center",borderBottom:'+ $state +'==='+ $item +'?"2px solid var(--color-highlight)":"none"},onClick:'
    $value = 't.jsx("button",{type:"button",className:"x98-community-filter",id:'+ $item +',"aria-pressed":'+ $state +'==='+ $item +',onClick:'
    $communityView = Replace-Once $communityView $key $value
    $fnName = @{s='u';l='h';x='T';j='T'}[$item]
    $origin = 'color:' + $state + '===' + $item + '?"#74ebd5":"#989898"},children:' + $fnName + '(' + $item + ')'
    $translated = 'color:"inherit"},children:e.languageCode==="pt"?({new:"Mais recentes",hot:"Mais populares",myLike:"Meus favoritos",like:"Meus favoritos",myShare:"Meus compartilhamentos",arts:"Meus compartilhamentos"})[' + $item + ']:' + $fnName + '(' + $item + ')'
    $communityView = Replace-Once $communityView $origin $translated
}

$index = Replace-Once $index '</body>' '<svg width="0" height="0" style="position:absolute;pointer-events:none" aria-hidden="true"><defs><linearGradient id="x98-face" x2="0%" y2="100%"><stop stop-color="#46484e"/><stop offset=".1" stop-color="#393b41"/><stop offset=".90" stop-color="#28292d"/><stop offset=".94" stop-color="#1a1b1e"/><stop offset="1" stop-color="#131417"/></linearGradient><linearGradient id="x98-rim" x2="0%" y2="100%"><stop stop-color="#696b71"/><stop offset=".5" stop-color="#494b50"/><stop offset="1" stop-color="#202125"/></linearGradient></defs></svg></body>'
$communityView = Replace-Once $communityView 't.jsx(Ce,{}),t.jsx(K,{type:"小标题",text:i.请稍候||"请稍候"})' 't.jsx(Ce,{text:i.请稍候})'
$bundle = Replace-Once $bundle 'return v.isShowDeviceRecoveryPage?d.jsx(h.Suspense,' 'useX98Boot(n||o);return v.isShowDeviceRecoveryPage?d.jsx(h.Suspense,'
$bundle = Replace-Once $bundle 'children:d.jsx(oJ,{})' 'children:d.jsx(X98Welcome,{children:d.jsx(oJ,{})})'
$bundle = Replace-Once $bundle '):v.isShowWelcomePage&&!v.isShowFirmwareUpgradeSuccessDialogBeforeWelcomePage?' '):(v.isShowWelcomePage||!v.getCurrentDevice()?.isOnline)&&!v.isShowFirmwareUpgradeSuccessDialogBeforeWelcomePage?'

$bundle = Replace-Once $bundle 'const t=Object.keys(v.keyboardState.keys);for(const i of t){const r=v.keyboardState.keys[i].keyColor,n=e.allKey.find(a=>a.key===i);n&&(n.rgb=r)}' 'const t=new Map;for(const i of e.allKey)t.has(i.key)||t.set(i.key,i);for(const [i,r] of Object.entries(v.keyboardState.keys)){const n=t.get(i);n&&(n.rgb=r.keyColor)}'
$bundle = Replace-Once $bundle 'v.isShowLogInOrRegisterPopUp&&d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(kJ,{onClose:()=>{v.isShowLogInOrRegisterPopUp=!1}})})' 'v.isShowLogInOrRegisterPopUp&&d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(["pt","en"].includes(v.languageCode)&&isX98ProfileDevice()?X98SignIn:kJ,{onClose:()=>{v.isShowLogInOrRegisterPopUp=!1}})})'
# Use the existing commands for login, device updates and startup preferences.
$views.settings = 'import{X98Prefs,isX98ProfileDevice}from"./index.b078bf5f.js";' + $views.settings
$settingsStart = 'e.jsxs(i,{type:"上下",w:"full",h:"full",style:{flex:"1 1 auto"},children:[e.jsxs(i,{type:"左右___主轴居中",w:j?1200:600'
$views.settings = Replace-Once $views.settings $settingsStart ('isX98ProfileDevice()&&(j||window.x98Preview?.transport==="snapshot-only")?e.jsx(X98Prefs,{strings:t,version:"v"+O,firmware:C,checking:F,update:Q,upgrade:Z,start:X,setStart:Y,hide:P}):'+$settingsStart)

$views.account = 'import{X98Account,isX98ProfileDevice}from"./index.b078bf5f.js";' + $views.account
$logout = [regex]::Match($views.account,'onClick:(async\(\)=>\{const r=await y.userLogout.+?\}),hidden:!1').Groups[1].Value
$changePass = [regex]::Match($views.account,'onClick:(async\(\)=>\{x&&a&&n&&await y.userChangePassword.+?\}),hidden:!1').Groups[1].Value
if (!$logout -or !$changePass) { throw 'Comandos da conta indisponiveis.' }
$accStart = 'e.jsx(s,{type:"左右___主轴居中",w:"full",h:"full",style:{alignItems:"flex-start",paddingTop:"31px"'
$views.account = Replace-Once $views.account $accStart ('isX98ProfileDevice()?e.jsx(X98Account,{strings:t,user:d,fields:[x,a,n],setters:[m,P,E],waiting:i.isWaitingServerResponse,login:()=>{V.logInOrRegisterPopUpInitialPage="login";V.isShowLogInOrRegisterPopUp=!0},logout:'+$logout+',submit:'+$changePass+'}):'+$accStart)

# Keep the remote page controls visible while rows load, including empty pages.
$bundle = Replace-Once $bundle 'getListData:{},totalPages:0,currentPage:1,pageSize:6' 'getListData:{},totalPages:0,currentPage:1,pageSize:6,x98PageStatus:"",x98PageRetry:0'
$communityView = Replace-Once $communityView 'e.isWaitingShareImage&&t.jsxs(m,{type:"上下",w:"full",h:"full",style:{position:"absolute"' 'e.isWaitingShareImage&&(!e.isWaitingServerResponse||e.current社区分享SubpageIndex===ge.动画分享)&&t.jsxs(m,{type:"上下",w:"full",h:"full",style:{position:"absolute"'
$communityView = 'import{createX98ProfileFeed,displayX98CommunityPage,watchX98CommunityPage,isX98ProfileDevice,readX98CommunityView,clearX98CommunityView,openX98ProfileDownloads,x98PublicationColumns,X98CommunityDownloadButton,downloadX98CommunityFile}from"./index.b078bf5f.js";' + $communityView
$communityView = Replace-Once $communityView 'Re=()=>{oe();const i=ie();Oe();const[f,k]=p.useState("hot"),R=' 'Re=({initialView}={})=>{oe();const i=ie();Oe();const[f,k]=p.useState(initialView??"hot"),entryFocus=p.useRef(null),[feedRevision,refreshFeed]=p.useReducer(count=>count+1,0),x98Feed=p.useMemo(()=>createX98ProfileFeed(),[f,e.getCurrentDevice()?.deviceType.id,e.currentUser?.name,e.currentUser?.email,feedRevision]);p.useEffect(()=>{if(initialView)entryFocus.current?.focus({preventScroll:true})},[initialView]);const R='
$communityView = Replace-Once $communityView '[k,R]=p.useState("配置分享"),D=e.supportStaticLightEffects;p.useLayoutEffect(()=>{R(' '[k,R]=p.useState("配置分享"),[entry,setEntry]=p.useState(()=>readX98CommunityView()??(isX98ProfileDevice()?"new":undefined)),D=e.supportStaticLightEffects;p.useLayoutEffect(()=>{if(entry){clearX98CommunityView(entry);q.current社区分享SubpageIndex=ge.配置分享;return}R('
$communityView = Replace-Once $communityView 'case"配置分享":return t.jsx(Re,{})' 'case"配置分享":return t.jsx(Re,{initialView:entry})'
$communityView = Replace-Once $communityView 'const T=S[P].key;R(T),f=="keyboard"' 'const T=S[P].key;setEntry(undefined);R(T),f=="keyboard"'
$communityView = Replace-Once $communityView 'children:t.jsx(m,{style:{gap:"32px"},children:["new","hot","like","arts"].map(x=>t.jsx("button",' 'children:t.jsxs("div",{className:"x98-community-filterbar",children:[t.jsx("div",{className:"x98-community-filters",children:["new","hot","like","arts"].map(x=>t.jsx("button",'
$communityView = Replace-Once $communityView 'className:"x98-community-filter",id:x,"aria-pressed":f===x,' 'className:"x98-community-filter",id:x,ref:x===initialView?entryFocus:undefined,"aria-pressed":f===x,'
$communityView = Replace-Once $communityView 'arts:"Meus compartilhamentos"})[x]:T(x)})},x))})})}),t.jsx(de,{columns:A,' 'arts:isX98ProfileDevice()?"Minhas publicações":"Meus compartilhamentos"})[x]:T(x)})},x))}),isX98ProfileDevice()&&t.jsx("small",{className:"x98-model-label",children:e.languageCode==="pt"?"Modelo · X98 HE":"Model · X98 HE"}),isX98ProfileDevice()&&t.jsx("button",{type:"button",className:"x98-community-action",onClick:openX98ProfileDownloads,children:e.languageCode==="pt"?"Importar do PC":"Import from this PC"})]})})}),t.jsx(de,{columns:A,'
$communityView = Replace-Once $communityView 'key:"download",title:i.下载||"下载",width:"80px",render:(y,a)=>t.jsx(m,' 'key:"download",title:i.下载||"下载",width:"100px",render:(y,a)=>isX98ProfileDevice()?t.jsx(X98CommunityDownloadButton,{name:a.image.bit_image.title,download:()=>z(a)}):t.jsx(m,'
$communityView = Replace-Once $communityView 'return[...x,...f==="arts"?h:n]' 'if(isX98ProfileDevice())return x98PublicationColumns(x,f==="arts",h,n);return[...x,...f==="arts"?h:n]'
$communityView = Replace-Once $communityView 'const z=async x=>{const h=ie(),n=x.image.bit_image.md5,' 'const z=async x=>{const h=ie();if(!e.currentUser){I.next({type:"error",message:h.请登陆后再尝试||"请登陆后再尝试"});return}const n=x.image.bit_image.md5,'
$communityView = Replace-Once $communityView 'return e.supportDynamicLightEffects,ce(S).then(U=>{s&&(e.state_communitySharingPage.sharedDataList=U.filter(c=>c.image.bit_image.screen_type.includes(X.keyboard_light_png)||c.image.bit_image.screen_type.includes(X.keyboard_light_gif)))}),()=>{s=!1}},[S,T,e.getCurrentDevice()?.deviceType.id,A,z,l]' 'return watchX98CommunityPage(e.state_communitySharingPage,ce(S),()=>s,U=>{e.state_communitySharingPage.sharedDataList=U.filter(c=>c.image.bit_image.screen_type.includes(X.keyboard_light_png)||c.image.bit_image.screen_type.includes(X.keyboard_light_gif))}),()=>{s=!1}},[S,T,e.getCurrentDevice()?.deviceType.id,A,z,l,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'return(async a=>{' 'if(isX98ProfileDevice()){const state=e.state_communitySharingPage;state.totalPages=Math.max(D,Math.ceil(x98Feed.items.length/P));state.sharedDataList=[];state.imageShareList=[];watchX98CommunityPage(state,displayX98CommunityPage(x98Feed,f,D,state,()=>x,images=>n(images,hash=>downloadX98CommunityFile(hash,()=>x).catch(()=>undefined))),()=>x,()=>{});return ()=>{x=!1}}return watchX98CommunityPage(e.state_communitySharingPage,(async a=>{'
$communityView = Replace-Once $communityView ')(f).then(async a=>{x&&(e.state_communitySharingPage.sharedDataList=a.filter(d=>d.image.bit_image.screen_type.includes(h)))}),()=>{x=!1}},[f,D,e.getCurrentDevice()?.deviceType.id]' ')(f),()=>x,a=>{e.state_communitySharingPage.sharedDataList=a.filter(d=>d.image.bit_image.screen_type.includes(h))}),()=>{x=!1}},[f,D,x98Feed,e.getCurrentDevice()?.deviceType.id,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'await e.state_communitySharingPage.handleDeleteMyShareItem(a.image.bit_image.id)' 'await e.state_communitySharingPage.handleDeleteMyShareItem(a.image.bit_image.id);if(isX98ProfileDevice())refreshFeed()'
$communityView = Replace-Once $communityView 'return(async h=>{const n=Z;if(!n)return[];if(h==="new")' 'return watchX98CommunityPage(e.state_communitySharingPage,(async h=>{const n=Z;if(!n)return[];if(h==="new")'
$communityView = Replace-Once $communityView ')(f).then(async h=>{j&&(e.state_communitySharingPage.sharedDataList=h.filter(n=>n.image.bit_image.screen_type.includes(X.macro)))}),()=>{j=!1}},[f,D,e.getCurrentDevice()?.deviceType.id]' ')(f),()=>j,h=>{e.state_communitySharingPage.sharedDataList=h.filter(n=>n.image.bit_image.screen_type.includes(X.macro))}),()=>{j=!1}},[f,D,e.getCurrentDevice()?.deviceType.id,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'const d=await ne.getAllShareImageList(),g=new Array' 'const d=(await ne.getAllShareImageList())??[],g=new Array'
$communityView = Replace-Once $communityView 'n=async a=>{const d=(await ne.getAllShareImageList())??[],g=new Array' 'n=async (a,download=hash=>w.downloadImageBymd5(hash))=>{const d=(await ne.getAllShareImageList())??[],g=new Array'
$communityView = Replace-Once $communityView 'const o=await w.downloadImageBymd5(L.bit_image.md5);if(!x)' 'const o=await download(L.bit_image.md5);if(!x)'
$communityView = $communityView.Replace('e.state_communitySharingPage.sharedDataList=o}})]})}', 'e.state_communitySharingPage.sharedDataList=o;if(isX98ProfileDevice()&&f==="like")refreshFeed()}})]})}')
$communityView = Replace-Once $communityView 'const n=await ne.getAllShareImageList();if(n===void 0||n.length===0)return[];const y=new Array' 'const n=(await ne.getAllShareImageList())??[];const y=new Array'
$communityView = $communityView.Replace('if(_.errCode!==0)return[];e.state_communitySharingPage.imageShareList', 'if(_.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList').Replace('if(g.errCode!==0)return[];e.state_communitySharingPage.imageShareList', 'if(g.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList').Replace('),y.errCode!==0)return[];if(!j)return[];e.state_communitySharingPage.imageShareList', '),!j)return[];if(y.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList')
$communityView = $communityView.Replace('X98CommunityDownloadButton,downloadX98CommunityFile}', 'X98CommunityDownloadButton,downloadX98CommunityFile,X98CommunityShell}')
$communityView = Replace-Once $communityView 'return t.jsx(Be,{overflow:"hidden",tabs:S.map' 'return t.jsx(isX98ProfileDevice()?X98CommunityShell:Be,{overflow:"hidden",tabs:S.map'
$communityView = Replace-Once $communityView 'tabs:S.map((P,T)=>({...P,key:T}))' 'tabs:S.map((P,T)=>({...P,category:P.key,key:T}))'
$communityProfileStart = $communityView.IndexOf('Re=({initialView}')
if ($communityProfileStart -lt 0) { throw 'A lista de perfis da Comunidade não foi encontrada.' }
$communityProfileEnd = $communityView.IndexOf('Ae=()=>', $communityProfileStart)
if ($communityProfileEnd -le $communityProfileStart) { throw 'A lista de perfis da Comunidade está incompleta.' }
$communityProfiles = $communityView.Substring($communityProfileStart, $communityProfileEnd-$communityProfileStart)
$communityProfiles = Replace-Once $communityProfiles 'const[f,k]=p.useState(initialView??"hot"),entryFocus' 'const[f,k]=p.useState(initialView??"hot"),[query,setQuery]=p.useState(""),entryFocus'
$communityProfiles = Replace-Once $communityProfiles 'E=e.state_communitySharingPage.sharedDataList,P=10,T=p.useCallback' 'E=e.state_communitySharingPage.sharedDataList,P=10,searchText=query.trim().toLocaleLowerCase(),filtered=e.getCurrentDevice()?.deviceType.id===2964&&searchText?E.filter(row=>[row.image?.bit_image?.title,row.image?.bit_image?.description,row.image?.user_name].some(value=>typeof value==="string"&&value.toLocaleLowerCase().includes(searchText))):E,T=p.useCallback'
$communityProfiles = Replace-Once $communityProfiles 'k(x),e.state_communitySharingPage.currentPage=1},children:t.jsx("span",{style:{color:"inherit"},children:e.languageCode==="pt"?({new:"Mais recentes",hot:"Mais populares",myLike:"Meus favoritos",like:"Meus favoritos",myShare:"Meus compartilhamentos",arts:isX98ProfileDevice()?' 'setQuery(""),k(x),e.state_communitySharingPage.currentPage=1},children:t.jsx("span",{style:{color:"inherit"},children:e.languageCode==="pt"?({new:"Recentes",hot:"Populares",myLike:"Favoritos",like:"Favoritos",myShare:"Meus compartilhamentos",arts:isX98ProfileDevice()?'
$communityProfiles = Replace-Once $communityProfiles 'isX98ProfileDevice()&&t.jsx("small",{className:"x98-model-label",children:e.languageCode==="pt"?"Modelo · X98 HE":"Model · X98 HE"}),isX98ProfileDevice()&&t.jsx("button",{type:"button",className:"x98-community-action",onClick:openX98ProfileDownloads,children:e.languageCode==="pt"?"Importar do PC":"Import from this PC"})' 'isX98ProfileDevice()&&window.x98Preview?.transport!=="snapshot-only"&&t.jsxs("label",{className:"x98-community-search",children:[t.jsx("span",{children:e.languageCode==="pt"?"Filtrar nesta página":"Filter this page"}),t.jsx("input",{type:"search",value:query,onChange:x=>setQuery(x.currentTarget.value),placeholder:e.languageCode==="pt"?"Nome do perfil…":"Profile name…"})]})'
$communityProfiles = Replace-Once $communityProfiles 't.jsx(de,{columns:A,dataSource:e.state_communitySharingPage.sharedDataList,pageSize:P,totalPagesFromServer:R,currentPageFromServer:D' 'searchText&&isX98ProfileDevice()&&E.length&&!filtered.length?t.jsx("p",{className:"x98-community-no-matches",role:"status",children:e.languageCode==="pt"?"Nenhum perfil desta página corresponde ao filtro.":"No profiles on this page match the filter."}):t.jsx(de,{columns:A,dataSource:filtered,pageSize:P,totalPagesFromServer:R,currentPageFromServer:D'
$communityView = $communityView.Substring(0,$communityProfileStart)+$communityProfiles+$communityView.Substring($communityProfileEnd)

$views.table = Replace-Once $views.table 't.jsx(N,{}),t.jsx(T,{type:"小标题",text:x.请稍候||"请稍候"})' 't.jsx(N,{text:x.请稍候})'
$views.table = 'import{X98Pager,X98CommunityPageState,isX98ProfileDevice,perfilState as x98TableState}from"./index.b078bf5f.js";' + $views.table
$views.table = Replace-Once $views.table 'children:"数据表格加载失败"' 'children:x98TableState.languageCode==="pt"?"Não foi possível carregar a lista.":x98TableState.languageCode==="en"?"Could not load the list.":"数据表格加载失败"'
$views.table = Replace-Once $views.table 'children:"重新加载数据"' 'children:x98TableState.languageCode==="pt"?"Tentar novamente":x98TableState.languageCode==="en"?"Try again":"重新加载数据"'
$views.table = Replace-Once $views.table 'children:x.暂无数据||"暂无数据"' 'children:x98TableState.languageCode==="pt"?"Nenhum item para exibir":x.暂无数据||(x98TableState.languageCode==="en"?"No items to display":"暂无数据")'
$views.table = Replace-Once $views.table 'const x=W(),{safeExecute:h}' 'const x=W(),x98Remote=isX98ProfileDevice()&&u>0&&o.current社区分享SubpageIndex!==q.动画分享,x98List=o.state_communitySharingPage,{safeExecute:h}'
$views.table = Replace-Once $views.table 'n.length===0&&!o.isWaitingServerResponse?t.jsxs(y,' 'n.length===0&&!o.isWaitingServerResponse&&!(x98Remote&&(o.current社区分享SubpageIndex===q.配置分享||r>1||x98List.x98PageStatus==="loading"||x98List.x98PageStatus==="failed"))?t.jsxs(y,'
$views.table = Replace-Once $views.table 'children:[P().map((e,i)=>t.jsx(O,{columns:l,style:{maxHeight:a===6?88:48' 'children:[x98Remote&&(n.length===0||x98List.x98PageStatus==="failed")&&t.jsx(X98CommunityPageState,{page:d,status:x98List.x98PageStatus,model:o.current社区分享SubpageIndex===q.配置分享,retry:()=>x98List.x98PageRetry++}),P().map((e,i)=>t.jsx(O,{columns:l,style:{maxHeight:a===6?88:48'
$views.table = Replace-Once $views.table 'o.isWaitingServerResponse&&o.current社区分享SubpageIndex!=q.动画分享&&t.jsxs(y,' 'o.isWaitingServerResponse&&!x98Remote&&o.current社区分享SubpageIndex!=q.动画分享&&t.jsxs(y,'
$pagerStart = 't.jsxs(y,{type:"左右",w:"90%",h:60,style:{flex:"0 0 0%",justifyContent:"center",alignItems:"center",gap:"10px",padding:"10px 0",visibility:n.length>0?"visible":"hidden"}'
$views.table = Replace-Once $views.table $pagerStart ('isX98ProfileDevice()?(r>1&&(x98Remote||n.length)?t.jsx(X98Pager,{items:G(),page:d,total:r,seek:L,skip:U,compatible:x98Remote&&o.current社区分享SubpageIndex===q.配置分享}):null):'+$pagerStart)
$bundle = Replace-Once $bundle 'd.jsx(h.Suspense,{fallback:d.jsx(d.Fragment,{}),children:d.jsx(gJ,{isOpen:i,' 'isX98ProfileDevice()?null:d.jsx(h.Suspense,{fallback:d.jsx(d.Fragment,{}),children:d.jsx(gJ,{isOpen:i,'

# Keep the original macro editor commands, event model, recorder and shortcuts.
$macro = $views.macro
$start = $macro.IndexOf('id:"macro-editing-page-container"')
if ($start -lt 0) {throw 'Editor de macros ausente.'}
$prefix = $macro.Substring(0,$start)
$editor = $macro.Substring($start)
$editor = $editor.Replace('o.jsx(I,{disabled:', 'o.jsx(X98MacroAction,{disabled:').Replace('o.jsx(G,{disabled:', 'o.jsx(X98Playback,{disabled:')
$editor = Replace-Once $editor 'o.jsx(Q,{range:{min:1,max:65535},disabled:t.currentSelectMacro?.type!=="循环次数"||e.isRecord!=="stop",value:t.currentSelectMacro?.loopTime??1,onChange:a=>{t.currentSelectMacro&&(t.currentSelectMacro.loopTime=a)}})' 'isX98ProfileDevice()?o.jsx("input",{className:"x98-macro-number",type:"number",min:1,max:65535,"aria-label":t.languageCode==="pt"?"Repetições":"Repeats",disabled:t.currentSelectMacro?.type!=="循环次数"||e.isRecord!=="stop",value:t.currentSelectMacro?.loopTime??1,onChange:a=>{const number=a.currentTarget.valueAsNumber;if(Number.isInteger(number)&&number>=1&&number<=65535)t.currentSelectMacro.loopTime=number}}):o.jsx(Q,{range:{min:1,max:65535},disabled:t.currentSelectMacro?.type!=="循环次数"||e.isRecord!=="stop",value:t.currentSelectMacro?.loopTime??1,onChange:a=>{t.currentSelectMacro&&(t.currentSelectMacro.loopTime=a)}})'
$editor = Replace-Once $editor 'o.jsx(Q,{range:{min:0,max:65535},disabled:e.isFixed===!1||e.isRecord!=="stop",value:e.fixedTime,onChange:a=>{a>65535?e.fixedTime=65535:e.fixedTime=a}})' 'isX98ProfileDevice()?o.jsx("input",{className:"x98-macro-number",type:"number",min:0,max:65535,"aria-label":t.languageCode==="pt"?"Intervalo fixo em milissegundos":"Fixed interval in milliseconds",disabled:e.isFixed===!1||e.isRecord!=="stop",value:e.fixedTime,onChange:a=>{const number=a.currentTarget.valueAsNumber;if(Number.isInteger(number)&&number>=0&&number<=65535)e.fixedTime=number}}):o.jsx(Q,{range:{min:0,max:65535},disabled:e.isFixed===!1||e.isRecord!=="stop",value:e.fixedTime,onChange:a=>{a>65535?e.fixedTime=65535:e.fixedTime=a}})'
$editor = Replace-Once $editor 'children:C?.map((a,d)=>a.id?' 'children:isX98ProfileDevice()&&!C?.some(a=>a.id)?o.jsx(X98MacroEmpty,{}):C?.map((a,d)=>a.id?'
$editor = Replace-Once $editor 'o.jsx(h,{type:"左右",w:"full",style:{justifyContent:"flex-end",padding:"5px 25px"},children:o.jsx(Z,{type:"提示文本",text:p.设置完成之后请点击保存按钮保存宏' 'isX98ProfileDevice()?o.jsx(X98MacroHint,{macro:t.currentSelectMacro,count:t.currentSelectMacro?.event?.length||0,recording:e.isRecord!=="stop"}):o.jsx(h,{type:"左右",w:"full",style:{justifyContent:"flex-end",padding:"5px 25px"},children:o.jsx(Z,{type:"提示文本",text:p.设置完成之后请点击保存按钮保存宏'
$macroBoundary='o.jsxs(o.Fragment,{children:[o.jsxs(h,{'
if(!$prefix.EndsWith($macroBoundary)){throw 'Cabeçalho de macros incompatível.'}
$prefix=$prefix.Substring(0,$prefix.Length-$macroBoundary.Length)+'o.jsxs(isX98ProfileDevice()?"main":o.Fragment,{...(isX98ProfileDevice()?{className:"x98-macro-page"}:{}),children:[isX98ProfileDevice()&&o.jsx(X98SectionHeader,{pt:"Macros",en:"Macros"}),o.jsxs(h,{'
$views.macro = 'import{X98MacroAction,X98Playback,X98MacroEmpty,X98MacroHint,X98SectionHeader,isX98ProfileDevice}from"./index.b078bf5f.js";'+$prefix+$editor.Replace('o.jsx(X98MacroAction,{','o.jsx(isX98ProfileDevice()?X98MacroAction:I,{').Replace('o.jsx(X98Playback,{','o.jsx(isX98ProfileDevice()?X98Playback:G,{')

# Responsive X98 keyboard and magnetic controls
$bundle = Replace-Once $bundle 'd.jsx(q9,{children:d.jsxs(R,{type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}' 'd.jsx(q9,{children:d.jsxs(R,{className:"x98-board-row",type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}'
$fn = Replace-Once $fn 'e.jsx(k,{children:e.jsxs(i,{type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}' 'e.jsx(k,{children:e.jsxs(i,{className:"x98-board-row",type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}'
$fnLayerStart = $fn.IndexOf('e.jsxs(i,{type:"上下",style:{position:"relative",cursor:t.getCurrentDevice().deviceType.other?.isLayerSelectionDisabledOnDriver')
$fnLayerEnd = $fn.IndexOf(',e.jsx(a,{type:"问号",visibility:"hidden"})', $fnLayerStart)
$fnDialogsStart = $fn.LastIndexOf(',t.isHighlightKeyboard&&e.jsx(i') + 1
$fnDialogsEnd = $fn.LastIndexOf(']})};export{z as Page_Fn设置页}')
if ($fnLayerStart -lt 0 -or $fnLayerEnd -le $fnLayerStart -or $fnDialogsStart -lt 1 -or $fnDialogsEnd -le $fnDialogsStart) { throw 'Controles da camada Fn não encontrados.' }
$fnLayer = $fn.Substring($fnLayerStart,$fnLayerEnd-$fnLayerStart)
$fnDialogs = $fn.Substring($fnDialogsStart,$fnDialogsEnd-$fnDialogsStart)
$fn = Replace-Once $fn 'component:e.jsx(R,{}),disabled:!1}];return e.jsxs(i,' ('component:e.jsx(R,{}),disabled:!1}];return isX98ProfileDevice()?e.jsx(X98FnWorkspace,{board:m,layer:'+$fnLayer+',mapping:b[0].component,overlays:e.jsxs(e.Fragment,{children:['+$fnDialogs+']})}):e.jsxs(i,')
$fn = 'import{X98FnWorkspace,isX98ProfileDevice}from"./index.b078bf5f.js";'+$fn
$bundle = Replace-Once $bundle 'tJ=h.lazy(()=>m(()=>import("./67e4ec02.js"),[],import.meta.url).then(e=>({default:e.Page_Fn设置页})))' 'tJ=()=>d.jsx(isX98ProfileDevice()&&x98FnComponent||x98LazyFn,{}),x98LazyFn=h.lazy(loadX98Fn)'
$bundle = Replace-Once $bundle 'this.root.classList.add("x98-board")' '(this.root.classList.add("x98-board"),this.root.hasAttribute("viewBox")||this.root.setAttribute("viewBox","0 0 932 289"),this.root.hasAttribute("data-x98-lighting-board")&&Number(v.getCurrentDevice()?.deviceType?.id)===2964&&x98MountStarBlack(this.root))'
$bundle = Replace-Once $bundle 'style:{flexWrap:"nowrap",overflowY:"auto",scrollbarGutter:"stable"}' 'className:"x98-travel"+(O?"":" x98-travel-no-selection"),style:{flexWrap:"nowrap",overflowY:"auto"}'
$bundle = Replace-Once $bundle 'm9=()=>{ze();const e=Fe(),t=b.禁用按键列表,{multilingualKeyCodeToDisplayText_wrap:i}=Ja();return h.useEffect(()=>{},[]),' 'm9=()=>{ze();const e=Fe(),t=b.禁用按键列表,{multilingualKeyCodeToDisplayText_wrap:i}=Ja();return h.useEffect(()=>{},[]),isX98ProfileDevice()?d.jsx(X98DisableKey,{list:t,labels:i}):'
$travelStart = $bundle.IndexOf('className:"x98-travel"')
if ($travelStart -lt 0) { throw 'Curso das teclas: área do driver não encontrada.' }
$travelEnd = $bundle.IndexOf('),E&&d.jsxs(R,{type:"左右",w:"full",h:"full",style:{overflow:"auto"}', $travelStart)
if ($travelEnd -le $travelStart) { throw 'Curso das teclas: fim da área do driver não encontrado.' }
$travelView = $bundle.Substring($travelStart, $travelEnd - $travelStart)
$travelView = Replace-Once $travelView 'children:[d.jsx(R,{type:"左右",w:"full",style:{borderBottom:"1px solid #E5E5E5",flexWrap:"wrap",padding:"10px 0"}' 'children:[d.jsx(R,{className:"x98-travel-toolbar",type:"左右",w:"full",style:{borderBottom:"1px solid #E5E5E5",flexWrap:"wrap",padding:"10px 0"}'
$travelView = Replace-Once $travelView 'style:{gap:"20px",flexWrap:"nowrap",alignItems:"flex-start",flexGrow:1},children:[' 'className:"x98-travel-settings",style:{gap:"20px",flexWrap:"nowrap",alignItems:"flex-start",flexGrow:1},children:['
$travelView = Replace-Once $travelView 'd.jsxs(R,{type:"左右___主轴居中",w:"full",h:"full",className:"x98-travel-settings"' 'isX98ProfileDevice()&&!O&&d.jsx("p",{className:"x98-travel-empty",children:v.languageCode==="pt"?"Clique nas teclas para montar um grupo e ajuste o acionamento de todas de uma vez.":"Click keys to build a group, then adjust their actuation together."}),d.jsxs(R,{type:"左右___主轴居中",w:"full",h:"full",className:"x98-travel-settings"'
$travelView = Replace-Once $travelView 'h:50,w:265,style:{flex:1,gap:"10px",flexWrap:"wrap"}' 'className:"x98-travel-caption",h:50,w:265,style:{flex:1,gap:"10px",flexWrap:"wrap"}'
$travelView = Replace-Once $travelView 'flex:"1 1 500px",borderRight:"1px solid #E5E5E5",alignItems:"center",justifyContent:"center"},children:[d.jsx(R,{type:"左右",w:20,h:"full"}),d.jsx(R,{type:"上下",style:{marginBottom:"10px"},children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"full",children:d.jsxs(R,{type:"上下",style:{},children:[d.jsx(R,{type:"左右___主轴居中",w:"full",children:b.当前选中按键_多键' 'flex:"1 1 500px",borderRight:"1px solid #E5E5E5",alignItems:"center",justifyContent:"center"},children:[d.jsx(R,{type:"左右",w:20,h:"full"}),d.jsx(R,{className:"x98-travel-press",type:"上下",children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"auto",children:d.jsxs(R,{type:"上下",w:"full",children:[d.jsx(R,{type:"左右___主轴居中",w:"full",children:b.当前选中按键_多键'
$travelView = Replace-Once $travelView 'd.jsxs(R,{type:"左右___主轴居中",w:"full",h:"full",children:[d.jsx(E2,{}),d.jsxs(R,{type:"左右",w:"full",style:{gap:"20px"}' 'd.jsxs(R,{className:"x98-travel-graphic",type:"左右___主轴居中",w:"full",h:"auto",children:[d.jsx(E2,{}),d.jsxs(R,{type:"左右",w:"auto",style:{gap:"10px"}'
$travelView = Replace-Once $travelView 'style:{flex:"1 1 400px",minWidth:"400px",gap:"20px"},children:d.jsxs(R,{type:"上下",w:"full",h:"full",style:{justifyContent:"flex-start"}' 'style:{flex:"1 1 400px",minWidth:"400px",gap:"20px"},children:d.jsxs(R,{className:"x98-travel-rt",type:"上下",w:"full",h:"auto",style:{justifyContent:"flex-start"}'
$travelView = Replace-Once $travelView 'text:e.单独设置按键再次按下触发和松开重置行程||' 'text:x98Short("Separar acionamento e soltura do RT")||e.单独设置按键再次按下触发和松开重置行程||'
$travelView = $travelView.Replace('d.jsx(Pi.TravelDistanceSettings.Press,{','d.jsx(X98TravelControl,{widget:Pi.TravelDistanceSettings.Press,label:x98Short("Acionamento")||"Actuation",')
$travelView = $travelView.Replace('d.jsx(Pi.TravelDistanceSettings.Release,{','d.jsx(X98TravelControl,{widget:Pi.TravelDistanceSettings.Release,label:x98Short("Soltura")||"Release",')
$travelView = $travelView.Replace('d.jsx(Pi.RT_Press,{','d.jsx(X98TravelControl,{widget:Pi.RT_Press,label:x98Short("Sensibilidade do Rapid Trigger ao pressionar")||"Rapid Trigger press sensitivity",')
$travelView = $travelView.Replace('d.jsx(Pi.RT_Release,{','d.jsx(X98TravelControl,{widget:Pi.RT_Release,label:x98Short("Sensibilidade do Rapid Trigger ao soltar")||"Rapid Trigger release sensitivity",')
$bundle = $bundle.Substring(0, $travelStart) + $travelView + $bundle.Substring($travelEnd)
$bundle = Replace-Once $bundle 'return r.id.switch.style.transform="translateY(0)",i},onRefresh:t=>{const i=window.innerWidth' 'return r.id.switch.style.transform="translateY(0)",isX98ProfileDevice()&&x98MountSwitch(i.root,r.id.switch),i},onRefresh:t=>{const i=window.innerWidth'
$bundle = Replace-Once $bundle 'n.id.switch.style.transform=`translateY(${s}px)`}}),d.jsx(R,{divRef:e' 'x98SwitchDepth(t.root,n.id.switch,s)}}),d.jsx(R,{divRef:e'
$bundle = Replace-Once $bundle 'return l.id.switch.style.transform="translateY(0)",o},[]),r=h.useMemo(()=>b.选中按键行程最大值' 'return l.id.switch.style.transform="translateY(0)",isX98ProfileDevice()&&x98MountSwitch(o.root,l.id.switch),o},[]),r=h.useMemo(()=>b.选中按键行程最大值'
$nativeTravel = 'i===10?this.dj.磁轴.模拟测试数值=t.value[2]/i:i===100?this.dj.磁轴.模拟测试数值=(t.value[3]<<8|t.value[2])/i:this.dj.磁轴.模拟测试数值=(t.value[3]<<8|t.value[2])/i'
$bundle = Replace-Once $bundle $nativeTravel ($nativeTravel + ',x98ObserveNativeTravel(this.dj,t.value,this.dj.磁轴.模拟测试数值)')
$bundle = Replace-Once $bundle 'E9=()=>{ze(!0);const t=at()' 'E9=({x98Travel,x98Range}={})=>{ze(!0);const t=at()'
$bundle = Replace-Once $bundle 'const l=b.模拟测试数值,u=14*Math.max(0,Math.min(1,l/r));o.id.switch.style.transform=`translateY(${u}px)`},[r,b.getCurrentDevice().磁轴.模拟测试_是否开始]' 'const l=x98Travel??b.模拟测试数值,u=14*Math.max(0,Math.min(1,l/(x98Range??r)));x98SwitchDepth(a.root,o.id.switch,u)},[r,b.getCurrentDevice().磁轴.模拟测试_是否开始,x98Travel,x98Range]'
$bundle = Replace-Once $bundle 'T9=()=>{ze(!0);const t=at();return kr(t),NB({enabled:b.state_模拟测试.模拟测试_已开启,onKeyDown:i=>{}})' 'T9=({x98Travel,x98Range,x98DeadZone}={})=>{ze(!0);const t=at();return kr(t),NB({enabled:x98Travel===undefined&&b.state_模拟测试.模拟测试_已开启,onKeyDown:i=>{}})'
$bundle = Replace-Once $bundle 'const y=b.get死区(),p=b.选中按键行程最大值||3.3,f=b.state_模拟测试.模拟测试数值,g=Math.max(0,Math.min(p,f))' 'const y=x98DeadZone??b.get死区(),p=x98Range??(b.选中按键行程最大值||3.3),f=x98Travel??b.state_模拟测试.模拟测试数值,g=Math.max(0,Math.min(p,f))'
$bundle = Replace-Once $bundle 'style:{marginTop:"40px"},children:[d.jsx(te,{wrap:!0,type:"正文内容",text:e.单独设置按下抬起触发行程' 'className:"x98-split-travel",children:[d.jsx(te,{wrap:!0,type:"正文内容",text:x98Short("Ajustar pressão e soltura separadamente")||e.单独设置按下抬起触发行程'
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e.按键选择方式||"按键选择方式"})','d.jsx(te,{type:"正文内容",text:x98Short("Seleção")||e.按键选择方式||"按键选择方式"})')
$oldSelection = 'd.jsx(te,{type:"正文内容",text:x98Short("Seleção")||e.按键选择方式||"按键选择方式"}),d.jsx(Hn,{text:e.拖选||"拖选",onClick:()=>{b.按键选择方式="拖选"},isCurrent:b.按键选择方式==="拖选",w:66,h:36}),d.jsx(Hn,{text:e.全选||"全选",onClick:()=>{b.selectAll(),b.按键选择方式="全选"},isCurrent:b.按键选择方式==="全选",w:66,h:36}),d.jsx(it,{text:e.取消选择||"取消选择",onClick:()=>{b.取消选择(),b.按键选择方式="拖选"}})'
$oldSelectionPanel = 'b.state_行程设置.当前模式==="自定义模式"&&d.jsxs(R,{type:"左右",w:"full",h:"full",style:{gap:"10px"},children:['+$oldSelection+']})'
$bundle = Replace-Once $bundle $oldSelectionPanel ('isX98ProfileDevice()?d.jsx(X98KeySelection,{}):'+$oldSelectionPanel)
$bundle = Replace-Once $bundle 'M9=()=>{ze();const e=Fe(),t=b.supportedSwitchTypes' 'M9=()=>isX98ProfileDevice()?d.jsx(X98SwitchEditor,{}):d.jsx(X98OriginalSwitchEditor,{}),X98OriginalSwitchEditor=()=>{ze();const e=Fe(),t=b.supportedSwitchTypes'
$bundle = Replace-Once $bundle 'Em=e=>{ze();const t=Fe(),{multilingualKeyCodeDisplayText:i}=Ja()' 'Em=e=>isX98ProfileDevice()?d.jsx(X98KeyChoice,e):d.jsx(X98OriginalKeyChoice,e),X98OriginalKeyChoice=e=>{ze();const t=Fe(),{multilingualKeyCodeDisplayText:i}=Ja()'
$bundle = Replace-Once $bundle 'v.同步磁轴设置页面数据(),b.按键选择方式="拖选",()=>{b.reset_当前选中按键_单键()' 'v.同步磁轴设置页面数据(),b.按键选择方式=isX98ProfileDevice()?"多选":"拖选",()=>{b.reset_当前选中按键_单键()'
$bundle = Replace-Once $bundle 'b.state_行程设置.is单独设置按下抬起行程_RT=!1,b.按键选择方式="拖选",()=>{b.reset_键盘状态_UI层()' 'b.state_行程设置.is单独设置按下抬起行程_RT=!1,b.按键选择方式=isX98ProfileDevice()?"多选":"拖选",()=>{b.reset_键盘状态_UI层()'
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e["保存方式: 自动保存"]||"保存方式: 自动保存"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:w,children:d.jsx(Cr,{type:"问号",','d.jsx(te,{type:"正文内容",text:x98Short("Salvar automaticamente")||e["保存方式: 自动保存"]||"保存方式: 自动保存"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:w,children:d.jsx(Cr,{type:"问号",')
$bundle = Replace-Once $bundle 'd.jsx(te,{type:"小标题",text:e.防误触模式||"防误触模式"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:k,chi' 'd.jsx(te,{type:"小标题",text:x98Short("Evitar toques acidentais")||e.防误触模式||"防误触模式"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:k,chi'
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e.设置按键触发键程||"设置按键触发键程"})','d.jsx(te,{type:"正文内容",text:x98Short("Curso de acionamento")||e.设置按键触发键程||"设置按键触发键程"})')
$bundle = $bundle.Replace('text:e.全程连续快速触发RT||','text:x98Short("Rapid Trigger contínuo")||e.全程连续快速触发RT||')
$bundle = Replace-Once $bundle 'd.jsx(it,{disabled:b.当前选中按键_多键.length===0||v.当前选中按键_单键===void 0||v.getIsTravelAndDeadZoneDisabled(),text:e.死区设定||"死区设定",onClick:()=>{i(!0)}})' 'd.jsx(X98TravelAction,{disabled:b.当前选中按键_多键.length===0||v.当前选中按键_单键===void 0||v.getIsTravelAndDeadZoneDisabled(),text:x98Short("Zona morta")||e.死区设定||"死区设定",onClick:()=>{i(!0)}})'
$bundle = $bundle.Replace('d.jsx(it,{disabled:v.state_行程设置.autoSaveMode||v.当前选中按键_多键.length===0,text:e.确认||"确认",','d.jsx(X98TravelAction,{disabled:window.x98Preview?.transport==="snapshot-only"||v.state_行程设置.autoSaveMode||v.当前选中按键_多键.length===0,text:x98Short(v.当前选中按键_多键.length>1?"Aplicar ao grupo":"Aplicar ajustes")||e.确认||"确认",')
$travelEntry = 'children:[!E&&d.jsxs(R,{type:"上下",w:"95%",h:"full",className:"x98-travel"'
$bundle = Replace-Once $bundle $travelEntry ('children:[!E&&isX98ProfileDevice()&&d.jsx(X98ActuationEditor,{}),!E&&!isX98ProfileDevice()&&d.jsxs(R,{type:"上下",w:"95%",h:"full",className:"x98-travel"')
$bundle = Replace-Once $bundle 'text:e.键盘回报率||"键盘回报率"}),d.jsx(R,{type:"左右",w:"full",h:"48px",style:{gap:"16px",minWidth:"120px"},children:d.jsx("select",{value:b.getCurrentDevice()?.其他设置.reportRate,onChange:w=>{const x=b.getCurrentDevice();x&&(x.其他设置.reportRate=Number(w.target.value))},style:{width:"240px",height:"48px",backgroundColor:"#F8F8F8",borderRadius:"8px",border:"1px solid transparent",minWidth:"120px",maxWidth:"100%",transition:"all 0.2s ease",textAlign:"center"},children:v.reportRateOptionList.map(w=>d.jsxs("option",{value:w,children:[w," Hz"]},w))})' 'text:isX98RateDevice(r)?(x98Short("Taxa USB global")||"Global USB polling rate"):e.键盘回报率||"键盘回报率"}),d.jsx(X98RateSetting,{device:r,current:isX98RateDevice(r)?readX98ConfiguredRate(r):Number(r.其他设置?.reportRate),title:isX98RateDevice(r)?(x98Short("Taxa USB global")||"Global USB polling rate"):e.键盘回报率,options:v.reportRateOptionList'
# Mark only the vendor help anchors, with keyboard access for the question mark.
$bundle = Replace-Once $bundle 'Vn=We.memo(({text:e,position:t="top",width:i=200,visible:r,triggerRef:n,onClickOutside:a})=>{' 'Vn=We.memo(({text:e,position:t="top",width:i=200,visible:r,triggerRef:n,onClickOutside:a})=>{x98UseHelp(n,r);'
# Tooltips
$bundle = Replace-Once $bundle 'const S=n.current.getBoundingClientRect(),C=w.getBoundingClientRect();let E=0,P=0;switch(t){case"top":E=S.top-C.height-12,P=S.left+(S.width-C.width)/2;break;case"bottom":E=S.bottom+12,P=S.left+(S.width-C.width)/2;break;case"left":E=S.top+(S.height-C.height)/2,P=S.left-C.width-12;break;case"right":E=S.top+(S.height-C.height)/2,P=S.right+12;break}const L=8;E=Math.max(L,Math.min(E,window.innerHeight-C.height-L)),P=Math.max(L,Math.min(P,window.innerWidth-C.width-L)),s({top:E+window.scrollY,left:P+window.scrollX}),_(!0)' 's(x98PlaceHint(w,n.current.getBoundingClientRect(),t)),_(!0)'
$bundle = Replace-Once $bundle 'className:"attackshark-help-tip",type:"上下___交叉轴居左",w:i' 'className:"attackshark-help-tip",type:"上下___交叉轴居左",w:Math.max(Number(i)||200,268)'
$bundle = Replace-Once $bundle 'if(r)return document.addEventListener("mousedown",k),()=>{document.removeEventListener("mousedown",k)}},[r,k])' 'if(!r)return;const stop=e=>{if(e.key==="Escape")a?.()};document.addEventListener("keydown",stop);document.addEventListener("mousedown",k);return()=>{document.removeEventListener("keydown",stop);document.removeEventListener("mousedown",k)}},[r,k])'
$geometryView = Replace-Once $geometryView 'this.tipElement.id="key-binding-tip",this.tipElement.style.position="absolute"' 'this.tipElement.id="key-binding-tip",this.tipElement.setAttribute("role","tooltip"),this.tipElement.style.position="fixed"'
$geometryView = Replace-Once $geometryView 'l.style.left=`${y.left+(y.width-o.width)/2}px`,l.style.top=`${y.top-o.height-8}px`' 'const left=Math.max(10,Math.min(innerWidth-o.width-10,y.left+(y.width-o.width)/2)),above=y.top-o.height-10;l.dataset.side=above>=10?"top":"bottom";l.style.left=left+"px";l.style.top=Math.max(10,Math.min(innerHeight-o.height-10,above>=10?above:y.bottom+10))+"px";l.style.setProperty("--tip-x",Math.min(o.width-10,Math.max(10,y.left+y.width/2-left))+"px")'
$bundle = $bundle.Replace('text:`${e.已选择} ${b.当前选中按键_多键.length} ${e.个按键}`','text:x98Short(b.当前选中按键_多键.length===1?"1 tecla selecionada":b.当前选中按键_多键.length+" teclas selecionadas")||`${e.已选择} ${b.当前选中按键_多键.length} ${e.个按键}`')
# Keyboard tabs must not wait for a periodic refresh after an idle interval.
$bundle = Replace-Once $bundle 'GQ=()=>{ze();const e=Fe()' 'GQ=()=>{ze();const redraw=PB(),e=Fe()'
$bundle = Replace-Once $bundle 'b.current键盘设置页SubpageIndex=w,b.current磁轴设置SubpageIndex=0,b.reset_键盘状态_UI层()};return h.useEffect' 'b.current键盘设置页SubpageIndex=w,b.current磁轴设置SubpageIndex=0,b.reset_键盘状态_UI层();redraw()};return h.useEffect'
$keyboardStart = $bundle.IndexOf('GQ=()=>{ze();const redraw=PB(),e=Fe()')
if ($keyboardStart -lt 0) { throw 'Controles de teclado: início da área do driver não encontrado.' }
$keyboardEnd = $bundle.IndexOf('},HQ=""+new URL', $keyboardStart)
if ($keyboardEnd -le $keyboardStart) { throw 'Controles de teclado: fim da área do driver não encontrado.' }
$keyboardPage = $bundle.Substring($keyboardStart,$keyboardEnd-$keyboardStart)
$dialogStart = $keyboardPage.IndexOf(',b.isHighlightKeyboard&&d.jsx(R,{type:"上下",w:"full",h:"full",style:{position:"fixed"')
$dialogEnd = $keyboardPage.LastIndexOf(']})})')
if($dialogStart -lt 0 -or $dialogEnd -le $dialogStart){throw 'Diálogos do teclado não encontrados.'}
$keyboardDialogs = $keyboardPage.Substring($dialogStart+1,$dialogEnd-$dialogStart-1)
$keyboardPage = Replace-Once $keyboardPage 'd.jsx(y9,{children:d.jsxs(R,{type:"上下",h:"full",w:"full",style:{display:"flex",flexDirection:"column",flex:"1 1 0%",minWidth:"1015px",position:"relative"}' ('d.jsx(y9,{children:isX98ProfileDevice()?d.jsx(X98KeyboardWorkspace,{pages:k,current:b.current键盘设置页SubpageIndex,choose:K,board:f,overlays:d.jsxs(d.Fragment,{children:['+$keyboardDialogs.Replace('b.isHighlightKeyboard&&','b.current键盘设置页SubpageIndex!==vi.自定义按键&&b.isHighlightKeyboard&&')+']})}):d.jsxs(R,{type:"上下",h:"full",w:"full",style:{display:"flex",flexDirection:"column",flex:"1 1 0%",minWidth:"1015px",position:"relative"}')
$bundle = $bundle.Substring(0,$keyboardStart) + $keyboardPage + $bundle.Substring($keyboardEnd)
$bundle = Replace-Once $bundle 'text:e.请先到上方键盘选择按键后设置}),d.jsx(te,{type:"提示文本",text:e.组合键最多可选择3个字符' 'text:isX98ProfileDevice()&&b.当前选中按键_单键?null:e.请先到上方键盘选择按键后设置}),d.jsx(te,{type:"提示文本",text:e.组合键最多可选择3个字符'
$bundle = Replace-Once $bundle 'y.push({text:u.禁用按键,component:d.jsx(m9,{}),enabled:!0}),d.jsxs(R' 'y.push({text:u.禁用按键,component:d.jsx(m9,{}),enabled:!0}),isX98ProfileDevice()?d.jsx(X98MappingPanels,{items:y,selected:e,choose:t}):d.jsxs(R'
$bundle = Replace-Once $bundle 'B9=e=>{ze();const[t,i]=h.useState("按住")' 'B9=e=>isX98ProfileDevice()?d.jsx(X98ModTapEditor,e):d.jsx(X98OriginalModTap,e),X98OriginalModTap=e=>{ze();const[t,i]=h.useState("按住")'
$bundle = Replace-Once $bundle 'V9=e=>{ze();const t=Fe(),[i,r]=h.useState(!1)' 'V9=e=>isX98ProfileDevice()?d.jsx(X98ToggleEditor,e):d.jsx(X98OriginalToggle,e),X98OriginalToggle=e=>{ze();const t=Fe(),[i,r]=h.useState(!1)'
$bundle = Replace-Once $bundle 'U9=e=>{ze();const t=h.useRef(null)' 'U9=e=>isX98ProfileDevice()?d.jsx(X98DksEditor,e):d.jsx(X98OriginalDks,e),X98OriginalDks=e=>{ze();const t=h.useRef(null)'
$bundle = Replace-Once $bundle '!t&&d.jsx(B9,{strings:e,onConfirm:()=>' '!t&&d.jsx(B9,{strings:e,onConfirm:draft=>'
$bundle = Replace-Once $bundle 'b.同步到设备_高级键_按住单击(),b.reset_键盘状态_UI层()}})]})},' 'b.同步到设备_高级键_按住单击(draft),b.reset_键盘状态_UI层()}})]})},'
$bundle = Replace-Once $bundle '同步到设备_高级键_按住单击=()=>{v.debug;' '同步到设备_高级键_按住单击=draft=>{v.debug;'
$bundle = Replace-Once $bundle 'r=v.state_高级键_按住单击.按住组合键,n=v.state_高级键_按住单击.单击组合键,a=ue.htmlCodeMapHIDCode(r[0])' 'r=draft?.hold??v.state_高级键_按住单击.按住组合键,n=draft?.tap??v.state_高级键_按住单击.单击组合键,a=ue.htmlCodeMapHIDCode(r[0])'
$bundle = Replace-Once $bundle 'type:"MT",按住_改键:u,单击_改键:p,按键时间:this.state_高级键_按住单击.按键时间' 'type:"MT",按住_改键:u,单击_改键:p,按键时间:draft?.time??this.state_高级键_按住单击.按键时间'
$bundle = Replace-Once $bundle 'style:{zIndex:i.length-K,position:"absolute",width:He,height:He,cursor:"pointer",left:g(K)},onClick:w=>{},children:[k===0' 'style:{zIndex:i.length-K,position:"absolute",width:He,height:He,cursor:"pointer",left:g(K)},...(e.pointLabels?{role:"button",tabIndex:0,"aria-label":e.pointLabels[K],"aria-pressed":k!==0,onKeyDown:event=>{if(["Enter"," "].includes(event.key)){event.preventDefault();event.currentTarget.firstElementChild?.click()}}}:{}),children:[k===0'
$bundle = Replace-Once $bundle 'Y9=()=>{ze();const e=Fe(),{multilingualKeyCodeDisplayText:t}=Ja()' 'Y9=()=>isX98ProfileDevice()?d.jsx(X98SnapKeyEditor,{}):d.jsx(X98OriginalSnapKeyEditor,{}),X98OriginalSnapKeyEditor=()=>{ze();const e=Fe(),{multilingualKeyCodeDisplayText:t}=Ja()'
$bundle = Replace-Once $bundle 'component:d.jsx(Y9,{}),disabled:_}];return d.jsxs(R' 'component:d.jsx(Y9,{}),disabled:_}];return isX98ProfileDevice()?d.jsx(X98AdvancedPanels,{items:p,selected:r,choose:n}):d.jsxs(R'
$bundle = Replace-Once $bundle '{text:e.模拟测试,component:d.jsx(I9,{})}' '{text:e.模拟测试,component:d.jsx(I9,{}),simulation:true}'
$bundle = Replace-Once $bundle 'if(!s){const _=u.findIndex(y=>y.text===e.轴体设置);u.splice(_,1)}return d.jsxs(R' 'if(!s){const _=u.findIndex(y=>y.text===e.轴体设置);u.splice(_,1)}if(isX98ProfileDevice())return d.jsx(X98ActuationPanels,{items:u.filter(item=>!item.simulation)});return d.jsxs(R'
$bundle = Replace-Once $bundle 'd.jsx(Dm,{text:_.text,isCurrent:b.current磁轴设置SubpageIndex===y,onClick:()=>{l||' 'd.jsx(Dm,{text:_.simulation&&isX98ProfileDevice()?(x98Short("Teste rápido")||"Quick test"):_.text,isCurrent:b.current磁轴设置SubpageIndex===y,onClick:()=>{if(_.simulation&&isX98ProfileDevice()){openX98KeyTest();return}l||'
# Keep preset bookkeeping in the existing RGB undo and redo snapshots.
$bundle = $bundle.Replace('{currentIndex:this.currentIndex,totalFrames:JSON.parse(JSON.stringify(this.totalFrames))}', 'captureX98LightingHistory(this)')
$bundle = $bundle.Replace('captureX98LightingHistory(this)),this.totalFrames=e.totalFrames,this.currentIndex=e.currentIndex', 'captureX98LightingHistory(this)),restoreX98LightingHistory(this,e)')
$bundle = Replace-Once $bundle 'async clearCurrentFrame(){const e=this.totalFrames?.[this.currentIndex];e&&Array.isArray(e.allKey)' 'async clearCurrentFrame(){const e=this.totalFrames?.[this.currentIndex];x98GamePaintByFrame.delete(e);e&&Array.isArray(e.allKey)'
$initialization = @'
const x98Assets=new Map();
function x98Asset(variable){
    if(x98Assets.has(variable))return x98Assets.get(variable);
    const declaration=getComputedStyle(document.documentElement).getPropertyValue(variable).trim();
    const value=declaration.startsWith('url("')?declaration.slice(5,-2):declaration.slice(1,-1);
    if(!value.startsWith("data:image/webp;base64,"))return null;
    x98Assets.set(variable,value);
    return value;
}
function x98Image(source,className,x,y,width,height){
    const image=document.createElementNS("http://www.w3.org/2000/svg","image");
    image.setAttribute("aria-hidden","true");
    image.classList.add(className);
    for(const [key,value] of Object.entries({x,y,width,height}))image.setAttribute(key,value);
    return {image,load:()=>image.setAttribute("href",source)};
}
const x98HostLocks={ NumLock:null, CapsLock:null };
const x98PhysicalLamps={ W:null, OS:null };
let x98ObserverConnected;
function x98UpdateLamps(group){
    const pt=v.languageCode==="pt";
    const labels=[];
    for(const lamp of group.querySelectorAll("rect")){
        const {lock}=lamp.dataset;
        const value=Object.hasOwn(x98HostLocks,lock)?x98HostLocks[lock]:x98PhysicalLamps[lock];
        const state=value===undefined||value===null?"unknown":value?"on":"off";
        lamp.dataset.state=state;
        const text=state==="unknown"?(pt?"sem leitura":"unavailable"):state==="on"?(pt?"ligado":"on"):(pt?"desligado":"off");
        const label=lock==="W"?(pt?"Bloqueio da tecla Windows":"Windows key lock"):
            lock==="OS"?(pt?"Modo Mac":"Mac mode"):lock;
        labels.push(label+" "+text);
    }
    const description=(pt?"Indicadores do teclado. ":"Keyboard indicators. ")+labels.join(", ");
    group.firstElementChild.textContent=description;
    group.setAttribute("aria-label",description);
}
function x98CreateLamps(root){
    const ns="http://www.w3.org/2000/svg", group=document.createElementNS(ns,"g");
    group.classList.add("x98-lock-lamps");
    group.setAttribute("role","img");
    group.append(document.createElementNS(ns,"title"));
    ["NumLock","CapsLock","W","OS"].forEach((lock,index)=>{
        const lamp=document.createElementNS(ns,"rect");
        for(const [key,value] of Object.entries({x:48.5,y:6.6+index*10,width:7,height:2.8,rx:1}))lamp.setAttribute(key,value);
        lamp.dataset.lock=lock;
        group.append(lamp);
    });
    root.append(group);
    x98UpdateLamps(group);
}
function x98SetHostLocks(num,caps){
    if(x98HostLocks.NumLock===num&&x98HostLocks.CapsLock===caps)return;
    x98HostLocks.NumLock=num;
    x98HostLocks.CapsLock=caps;
    document.querySelectorAll(".x98-lock-lamps").forEach(x98UpdateLamps);
}
function x98ObserveHostLocks(){
    const read=event=>{
        if(x98ObserverConnected!==false&&typeof event.getModifierState==="function")x98SetHostLocks(
            event.getModifierState("NumLock"),event.getModifierState("CapsLock"));
    };
    document.addEventListener("keydown",read,true);
    document.addEventListener("keyup",read,true);
}
function x98SetPhysicalLamps(state){
    if(!state||!Object.hasOwn(state,"W")||!Object.hasOwn(state,"OS")||
        ![state.W,state.OS].every(value=>value===null||typeof value==="boolean"))return;
    const host=[state.NumLock,state.CapsLock];
    const reportsHost=host.every(value=>value===null||typeof value==="boolean");
    const refresh=reportsHost&&(x98HostLocks.NumLock!==host[0]||x98HostLocks.CapsLock!==host[1])||
        x98PhysicalLamps.W!==state.W||x98PhysicalLamps.OS!==state.OS;
    if(reportsHost){
        x98ObserverConnected=host.every(value=>typeof value==="boolean");
        Object.assign(x98HostLocks,{NumLock:host[0],CapsLock:host[1]});
    }
    Object.assign(x98PhysicalLamps,{W:state.W,OS:state.OS});
    if(refresh)document.querySelectorAll(".x98-lock-lamps").forEach(x98UpdateLamps);
}
function x98ObservePhysicalLamps(){
    if(typeof window.require!=="function"){
        window.addEventListener("x98-passive-indicators",event=>x98SetPhysicalLamps(event.detail));
        return;
    }
    const process=window.require("process");
    if(process.platform!=="win32"||!process.env.SystemRoot)return;
    const exe=window.require("path").join(process.env.SystemRoot,"System32","WindowsPowerShell","v1.0","powershell.exe");
    const observer=window.require("child_process").spawn(exe,
        ["-NoLogo","-NoProfile","-NonInteractive","-STA","-EncodedCommand","__X98_INDICATOR_OBSERVER__"],
        {windowsHide:true,stdio:["pipe","pipe","ignore"]});
    const clear=()=>x98SetPhysicalLamps({NumLock:null,CapsLock:null,W:null,OS:null});
    observer.on("error",clear);
    observer.on("close",clear);
    const stream=window.require("readline").createInterface({input:observer.stdout});
    stream.on("line",line=>{
        if(line.length>80)return;
        try{x98SetPhysicalLamps(JSON.parse(line));}catch{}
    });
    window.addEventListener("pagehide",()=>observer.stdin.destroy(),{once:true});
}
let x98HaloId=0;
function x98SpectrumHue(x,y){
    return Math.round(3+172*x/932+12*y/280);
}
function x98MountLightHalo(root){
    const ns="http://www.w3.org/2000/svg";
    const defs=document.createElementNS(ns,"defs");
    const filter=document.createElementNS(ns,"filter");
    const id="x98-rgb-halo-"+(++x98HaloId);
    filter.id=id;
    filter.setAttribute("x","-40%");
    filter.setAttribute("y","-40%");
    filter.setAttribute("width","180%");
    filter.setAttribute("height","180%");
    const primitive=(tag,attrs)=>{
        const item=document.createElementNS(ns,tag);
        for(const [key,value] of Object.entries(attrs))item.setAttribute(key,value);
        filter.append(item);
        return item;
    };
    primitive("feMorphology",{in:"SourceAlpha",operator:"erode",radius:"2.6",result:"cap"});
    primitive("feComposite",{in:"SourceGraphic",in2:"cap",operator:"out",result:"rim"});
    primitive("feGaussianBlur",{in:"rim",stdDeviation:"2.05",result:"near"});
    primitive("feOffset",{in:"near",dy:"1.15",result:"emitter"});
    primitive("feGaussianBlur",{in:"near",stdDeviation:"3.35",result:"scatter"});
    primitive("feOffset",{in:"scatter",dy:"2.9",result:"reflect"});
    const merge=primitive("feMerge",{});
    merge.setAttribute("result","light");
    for(const layer of ["reflect","emitter"]){
        const item=document.createElementNS(ns,"feMergeNode");
        item.setAttribute("in",layer);
        merge.append(item);
    }
    primitive("feGaussianBlur",{in:"cap",stdDeviation:".7",result:"capShadow"});
    primitive("feComposite",{in:"light",in2:"capShadow",operator:"out"});
    defs.append(filter);
    root.prepend(defs);
    root.style.setProperty("--x98-rgb-halo",'url("#'+id+'")');
}
let x98StarBlackReady=false;
function x98MountStarBlack(root){
    if(root.querySelector(".x98-star-black-surface"))return;
    const source=x98Asset("--x98-star-black-image");
    if(!source)return;
    const {image,load}=x98Image(source,"x98-star-black-surface",-16,-16,964,322);
    const show=()=>{
        root.setAttribute("viewBox","-16 -16 964 322");
        root.classList.add("x98-star-black");
        x98CreateLamps(root);
    };
    image.addEventListener("load",()=>{
        if(!root.classList.contains("x98-star-black"))show();
        x98StarBlackReady=true;
    },{once:true});
    image.addEventListener("error",()=>{
        image.remove();
        root.classList.remove("x98-star-black");
        root.querySelector(".x98-lock-lamps")?.remove();
        x98StarBlackReady=false;
    },{once:true});
    root.prepend(image);
    image.id="x98-key-surface-"+(++x98SurfaceId);
    const defs=document.createElementNS(image.namespaceURI,"defs");
    const clip=document.createElementNS(image.namespaceURI,"clipPath");
    const rim=document.createElementNS(image.namespaceURI,"rect");
    clip.id=image.id+"-edge";
    for(const [name,value] of Object.entries({x:-16,y:-16,width:964,height:322,rx:21}))rim.setAttribute(name,value);
    clip.append(rim);
    defs.append(clip);
    root.prepend(defs);
    image.style.clipPath='url("#'+clip.id+'")';
    if(root.classList.contains("x98-preview-board"))x98MountLightHalo(root);
    load();
    if(x98StarBlackReady)show();
}
// Leave the manufacturer's rect[id], heights, opacity and calibration events intact.
function x98MountCalibration(root,nodes){
    const keys=Object.entries(nodes??{}).map(([code,node])=>({
        code,node,face:node.querySelector("rect:not([id])"),progress:node.querySelector("rect[id]"),text:node.querySelector("text")
    }));
    if(keys.length!==102||keys.some(k=>!k.face||!k.progress||!k.text))return;
    for(const {code,node,face,progress,text} of keys){
        face.classList.add("x98-keycap-face");
        if(["Escape","Space","Enter","ArrowUp","ArrowLeft","ArrowDown","ArrowRight","NumpadEnter"].includes(code))
            node.classList.add("x98-star-black-accent");
        // Keep each legend above its native progress bar, even at full travel.
        progress.after(text);
        const [x,y,w,h]=["x","y","width","height"].map(name=>Number(face.getAttribute(name)));
        x98EngraveKey({code,node,x,y,w,h,text});
    }
    x98MountStarBlack(root);
}
let x98SurfaceId=0;
const x98ShiftedDigits=")!@#$%^&*(";
const x98ShortKeyNames={ArrowUp:"↑",ArrowDown:"↓",ArrowLeft:"←",ArrowRight:"→",Space:"—",
    ShiftLeft:"Shift",ShiftRight:"Shift",ControlLeft:"Ctrl",ControlRight:"Ctrl",AltLeft:"Alt",AltRight:"Alt",
    Escape:"Esc",NumpadEnter:"Enter",PrintScreen:"PrtSc",ScrollLock:"ScrLk",Pause:"Pause"};
function x98EngraveKey({code,node,x,y,w,h,text=node?.querySelector("text")}){
    if(!text)return;
    text.classList.add("x98-keycap-legend");
    const spans=[...text.querySelectorAll("tspan")];
    const digit=code.match(/^Digit([0-9])$/);
    if(digit&&spans.length<2){
        const ns="http://www.w3.org/2000/svg";
        if(!spans.length){
            text.textContent="";
            spans.push(document.createElementNS(ns,"tspan"));
            text.append(spans[0]);
        }
        const shifted=document.createElementNS(ns,"tspan");
        shifted.textContent=x98ShiftedDigits[Number(digit[1])];
        text.append(shifted);
        spans.push(shifted);
    }
    const main=spans[0]??text;
    const plain=code.replace(/^(Key|Digit)(?=[A-Z0-9]$)/,"");
    if(plain!==code||/^F\d{1,2}$/.test(code)||Object.hasOwn(x98ShortKeyNames,code)){
        main.textContent=x98ShortKeyNames[code]??plain;
    }
    const center=x+w/2,length=main.textContent.trim().length;
    const mainSize=length===1?13.5:length===2?12:Math.min(12,Math.max(9,(w-8)/(length*.59)));
    const place=(span,left,top,size,anchor)=>{
        span.setAttribute("x",left);
        span.setAttribute("y",top);
        span.setAttribute("font-size",size);
        span.setAttribute("text-anchor",anchor);
        span.removeAttribute("dy");
        span.removeAttribute("dx");
    };
    place(main,center,y+h/2+mainSize*.35,mainSize,"middle");
    // Keep the alternate character in its own band instead of joining the number.
    for(const alternate of spans.slice(1)){
        if(!alternate.textContent.trim()){alternate.remove();continue}
        alternate.classList.add("x98-keycap-alternate");
        place(alternate,x+w-4,y+11,9,"end");
    }
}
function x98KeycapOverlay(root,{node,x,y,w,h,baseX=x,baseY=y,keycapY=y}){
    const mounted=node.querySelector(".x98-activity-keycap");
    if(mounted)return mounted;
    const image=root.querySelector(".x98-star-black-surface");
    if(!image||!(w>0&&h>0))return null;
    const ns="http://www.w3.org/2000/svg";
    const viewport=document.createElementNS(ns,"svg");
    viewport.classList.add("x98-activity-keycap");
    viewport.setAttribute("aria-hidden","true");
    for(const [name,value] of Object.entries({x,y:keycapY,width:w,height:h}))viewport.setAttribute(name,value);
    const cover=document.createElementNS(ns,"rect");
    cover.setAttribute("width",w);cover.setAttribute("height",h);
    cover.setAttribute("rx",4);cover.setAttribute("fill","#111214");
    const cap=document.createElementNS(ns,"use");
    cap.setAttribute("href","#"+image.id);cap.setAttribute("x",-baseX);cap.setAttribute("y",-baseY);
    viewport.append(cover,cap);
    const legend=node.querySelector(".x98-keycap-legend");
    const ink=node.querySelector(":scope > .x98-preview-ink");
    (legend?.parentNode??node).insertBefore(viewport,ink??legend);
    return viewport;
}
const x98VisualPresses=new WeakMap();
function x98ReleaseVisualKey(key){
    const entry=x98VisualPresses.get(key.node);
    if(!entry)return;
    clearTimeout(entry.timer);
    entry.timer=setTimeout(()=>{
        for(const node of entry.nodes)delete node.dataset.x98Pressed;
        x98VisualPresses.delete(key.node);
    },Math.max(0,105-(performance.now()-entry.start)));
}
function x98TapVisualKey(root,key,held=false){
    const nodes=key.layers??[key.node];
    clearTimeout(x98VisualPresses.get(key.node)?.timer);
    for(const node of nodes){
        x98KeycapOverlay(root,{...key,node});
        node.dataset.x98Pressed="";
    }
    x98VisualPresses.set(key.node,{nodes,start:performance.now()});
    if(!held)x98ReleaseVisualKey(key);
    void x98PlayKeySound(key.code).catch(()=>{});
}
const x98FeedbackBoards=new WeakMap();
function x98BindKeyFeedback(root,keys,paint=false,preview=false){
    if(x98FeedbackBoards.has(root))return;
    const byCode=new Map(keys.map(key=>[key.code,key]));
    const byNode=new Map(keys.flatMap(key=>(key.layers??[key.node]).map(node=>[node,key])));
    const press=code=>{const key=byCode.get(code);if(key)x98TapVisualKey(root,key)};
    x98FeedbackBoards.set(root,press);
    const pointed=event=>{
        const node=event.target.closest?.("[data-key],[data-x98-key-navigation],[data-x98-key-target]");
        return root.contains(node)?byNode.get(node)??byCode.get(node.dataset.x98KeyTarget):null;
    };
    const held=new Map();
    const release=event=>{
        const key=held.get(event.pointerId);
        if(key)x98ReleaseVisualKey(key);
        held.delete(event.pointerId);
    };
    const hold=event=>{
        const key=pointed(event);
        if(!key||held.get(event.pointerId)===key)return;
        release(event);
        held.set(event.pointerId,key);
        x98TapVisualKey(root,key,true);
    };
    root.addEventListener("pointerdown",event=>{if(event.button===0)hold(event)},true);
    root.addEventListener("mousedown",event=>{
        if(event.isTrusted||event.button!==0)return;
        const key=pointed(event);
        if(key)x98TapVisualKey(root,key);
    },true);
    for(const type of ["pointerup","pointercancel","pointerleave"])root.addEventListener(type,release);
    if(paint)root.addEventListener("pointerover",event=>{if(event.buttons===1)hold(event)},true);
    if(preview){
        root.setAttribute("tabindex","0");
        root.addEventListener("keydown",event=>{
            if(event.key==="Tab"||event.repeat||event.altKey||event.ctrlKey||event.metaKey||!byCode.has(event.code))return;
            event.preventDefault();
            press(event.code);
        });
    }
}
function x98SwitchFrame(mm){
    return Math.min(14,Math.max(0,Math.round((Number.isFinite(mm)?mm:0)*4)));
}
function x98MountSwitch(root,original){
    if(!original)return;
    const strip=x98Asset("--x98-switch-travel");
    if(!strip)return;
    const {image,load}=x98Image(strip,"x98-switch-poses",0,0,120,1800);
    image.addEventListener("load",()=>{
        root.setAttribute("viewBox","0 0 120 120");
        root.classList.add("x98-switch-render");
    },{once:true});
    image.addEventListener("error",()=>image.remove(),{once:true});
    root.append(image);
    load();
}
function x98SwitchDepth(root,original,depth){
    const poses=root.querySelector(".x98-switch-poses");
    if(poses)poses.setAttribute("y",-120*x98SwitchFrame(depth/4));
    original.style.transform="translateY("+depth+"px)";
}
function x98NavigateKeys(keys,root,paint=false){
    const first=keys.find(key=>key.code==="Escape")??keys[0];
    if(!first)return;
    const pointerTargets=new Map(Array.from(root.querySelectorAll("[data-x98-key-target]"),node=>[node.dataset.x98KeyTarget,node]));
    const point=key=>[key.x+key.w/2,key.y+key.h/2+(key.keycapY===undefined&&!paint&&key.code.startsWith("Arrow")?-8:0)];
    const vectors={ArrowLeft:[-1,0],ArrowRight:[1,0],ArrowUp:[0,-1],ArrowDown:[0,1]};
    let current=first;
    const pt=v.languageCode==="pt";
    x98BindKeyFeedback(root,keys,paint);
    root.setAttribute("role","group");
    root.setAttribute("aria-label",pt?"Teclas do X98 HE. Use as setas para navegar e Enter ou Espaço para agir.":"X98 HE keys. Use arrows to navigate and Enter or Space to act.");
    for(const key of keys){
        const {node,code}=key;
        const label=b.keyCodeToDisplayText?.[code]||code.replace(/^(Key|Digit)(?=[A-Z0-9]$)/,"");
        if(node.hasAttribute("data-x98-key-navigation"))continue;
        node.dataset.x98KeyNavigation="";
        node.setAttribute("role","button");
        node.setAttribute("aria-label",paint?(pt?"Pintar ":"Paint ")+label:label);
        if(!paint)node.setAttribute("aria-pressed","false");
        node.setAttribute("tabindex",key===first?"0":"-1");
        node.addEventListener("focus",()=>{
            if(current===key)return;
            current.node.setAttribute("tabindex","-1");
            current=key;
            node.setAttribute("tabindex","0");
        });
        node.addEventListener("keydown",event=>{
            if(event.altKey||event.ctrlKey||event.metaKey)return;
            const vector=vectors[event.key];
            if(vector){
                event.preventDefault();
                const [x,y]=point(key);
                let next, best=Infinity;
                for(const other of keys){
                    const [ox,oy]=point(other),dx=ox-x,dy=oy-y;
                    const toward=dx*vector[0]+dy*vector[1];
                    if(toward<14)continue;
                    const across=dx*vector[1]-dy*vector[0];
                    const score=toward*toward+across*across*(vector[0]?7:2.5);
                    if(score<best){best=score;next=other}
                }
                next?.node.focus({preventScroll:true});
            }else if(event.key==="Enter"||event.key===" "){
                event.preventDefault();
                if(!event.repeat)(pointerTargets.get(code)??node).dispatchEvent(
                    new MouseEvent("mousedown",{bubbles:true,button:0,buttons:1}));
            }
        });
    }
}
// One floating hint for named actions, including buttons inside scrollable menus.
function x98PlaceHint(node,rect,preferred="top"){
    const {width,height}=node.getBoundingClientRect(),gap=10,edge=10;
    const clamp=(v,max)=>Math.max(edge,Math.min(v,max-edge));
    const cx=rect.left+rect.width/2,cy=rect.top+rect.height/2;
    const space={top:rect.top,bottom:innerHeight-rect.bottom,left:rect.left,right:innerWidth-rect.right};
    const opposite={top:"bottom",bottom:"top",left:"right",right:"left"};
    const side=[preferred,opposite[preferred],"top","bottom","left","right"].find(k=>space[k]>=(k==="top"||k==="bottom"?height:width)+gap+edge)||preferred;
    const x=clamp(side==="left"?rect.left-gap-width:side==="right"?rect.right+gap:cx-width/2,innerWidth-width);
    const y=clamp(side==="top"?rect.top-gap-height:side==="bottom"?rect.bottom+gap:cy-height/2,innerHeight-height);
    node.dataset.side=side;
    node.style.setProperty("--tip-x",clamp(cx-x,width)+"px");
    node.style.setProperty("--tip-y",clamp(cy-y,height)+"px");
    return {left:Math.round(x),top:Math.round(y)};
}
function x98UseHelp(ref,visible){
    h.useLayoutEffect(()=>{
        const el=ref?.current;
        if(!el)return;
        const icon=el.querySelector("svg");
        if(!icon||el.querySelector("button,input,select"))return;
        const key=e=>{
            if(e.key==="Enter"||e.key===" "){
                e.preventDefault();e.stopPropagation();
                icon.dispatchEvent(new MouseEvent("click",{bubbles:true}));
            }
        };
        el.dataset.x98Help="";
        el.tabIndex=0;
        el.setAttribute("role","button");
        el.setAttribute("aria-label",x98Short("Ajuda")||"Help");
        el.setAttribute("aria-expanded",String(visible));
        el.addEventListener("keydown",key);
        return()=>{el.removeEventListener("keydown",key)};
    },[ref,visible]);
}
function x98InstallHints(){
    let owner=null,box=null,timer=0;
    const hide=()=>{
        clearTimeout(timer);
        if(owner&&box&&owner.getAttribute("aria-describedby")===box.id)owner.removeAttribute("aria-describedby");
        box?.remove();box=null;owner=null;
    };
    const enter=event=>{
        const next=event.target.closest?.("[data-x98-tip]");
        if(!next||next===owner||!next.dataset.x98Tip)return;
        hide();owner=next;
        timer=setTimeout(()=>{
            if(!next.isConnected||!next.getClientRects().length||next.matches("[aria-expanded=true]"))return hide();
            box=document.createElement("div");box.className="x98-hint";box.id="x98-hint";
            box.setAttribute("role","tooltip");box.textContent=next.dataset.x98Tip;
            if(!next.hasAttribute("aria-describedby")&&!next.hasAttribute("aria-description"))next.setAttribute("aria-describedby",box.id);
            document.body.appendChild(box);
            const pos=x98PlaceHint(box,next.getBoundingClientRect(),next.closest(".x98-files-menu")?"left":"top");
            box.style.left=pos.left+"px";box.style.top=pos.top+"px";
        },event.type==="focusin"?150:350);
    };
    const leave=event=>{if(owner?.contains(event.target)&&(!(event.relatedTarget instanceof Node)||!owner.contains(event.relatedTarget)))hide()};
    document.addEventListener("pointerover",enter,true);document.addEventListener("focusin",enter,true);
    document.addEventListener("pointerout",leave,true);document.addEventListener("focusout",leave,true);
    document.addEventListener("pointerdown",hide,true);document.addEventListener("click",hide,true);
    document.addEventListener("scroll",hide,true);window.addEventListener("resize",hide);window.addEventListener("blur",hide);
    document.addEventListener("keydown",event=>{
        if(event.key==="Escape"||event.key==="Enter"||event.key===" "){
            hide();
            const tip=document.getElementById("key-binding-tip");
            if(tip)tip.style.display="none";
        }
    },true);
}
x98InstallHints();
function x98Short(label){return v.languageCode==="pt"?label:null}
function X98TravelAction({text,isCurrent,disabled,onClick}){
    return d.jsx("button",{type:"button",className:"x98-action"+(isCurrent?" primary":""),"data-slot":"button","aria-pressed":isCurrent,disabled,onClick,children:text});
}
function X98KeySelection(){
    const pt=v.languageCode==="pt";
    const mode=b.按键选择方式;
    return d.jsxs("div",{className:"x98-selection-actions",role:"group","aria-label":pt?"Seleção de teclas":"Key selection",children:[
        d.jsx(X98TravelAction,{text:pt?"Clique a clique":"Click to select",isCurrent:mode==="多选",onClick:()=>{b.按键选择方式="多选"}}),
        d.jsx(X98TravelAction,{text:pt?"Arrastar":"Drag",isCurrent:mode==="拖选",onClick:()=>{b.按键选择方式="拖选"}}),
        d.jsx(X98TravelAction,{text:pt?"Selecionar tudo":"Select all",isCurrent:mode==="全选",onClick:()=>{b.selectAll();b.按键选择方式="全选"}}),
        d.jsx(X98TravelAction,{text:pt?"Limpar seleção":"Clear selection",onClick:()=>{b.取消选择();if(mode==="全选")b.按键选择方式="多选"}})
    ]});
}
function X98SwitchEditor(){
    ze();
    const strings=Fe(),pt=v.languageCode==="pt",protectedMode=window.x98Preview?.transport==="snapshot-only";
    const active=b.轴体设置_当前选中轴体;
    const pending=v.getCurrentDevice().按键修改动作;
    h.useEffect(()=>{if(pending===undefined)b.isLoading=false},[pending]);
    return d.jsxs("section",{className:"x98-switch-editor","aria-label":pt?"Tipos de switch":"Switch types",children:[
        d.jsx("p",{children:pt?"Selecione as teclas e escolha o tipo de switch instalado.":"Select the keys and choose the installed switch type."}),
        d.jsx(X98KeySelection,{}),
        d.jsx("div",{className:"x98-switch-options",role:"group","aria-label":pt?"Tipo de switch":"Switch type",
            children:b.supportedSwitchTypes.map((type,index)=>d.jsxs("button",{type:"button",className:"x98-switch-option",
                "aria-pressed":type===active,onClick:()=>{b.轴体设置_当前选中轴体=type},children:[
                    d.jsx("span",{className:"x98-switch-sample",style:{"--x98-switch-color":gO(b.轴体颜色字典[type]??0xffd634)},"aria-hidden":true,children:index+1}),
                    d.jsx("span",{children:strings[b.switchDisplayText[type]]||b.switchDisplayText[type]||type})
                ]},type))}),
        d.jsxs("div",{className:"x98-switch-actions",children:[
            protectedMode&&d.jsx("small",{children:pt?"USB bloqueado nesta prévia.":"USB is blocked in this preview."}),
            d.jsx(ProfileX98Action,{primary:true,disabled:protectedMode||!b.isDeviceConnected||
                !b.当前选中按键_多键.length||!b.supportedSwitchTypes.includes(active),
                onClick:()=>b.保存轴体设置(),children:pt?"Aplicar tipo de switch":"Apply switch type"})
        ]})
    ]});
}
function X98KeyChoice({text,keyCode,onClick,isSelected,style}){
    const strings=Fe(),{multilingualKeyCodeDisplayText:labels}=Ja();
    const label=text??(keyCode?labels[keyCode]??keyCode:compactX98EmptyLabel(strings));
    return d.jsx("button",{type:"button",className:"x98-action x98-key-choice","aria-pressed":isSelected,
        disabled:!onClick,onClick,style,children:label});
}
function X98TravelControl({widget,label,...settings}){
    const {min,max,step,onChange,disabled}=settings;
    const value=settings.travelDistance??settings.value;
    const drag=h.useRef(null),id=h.useId();
    if(!isX98ProfileDevice()||![min,max,step,value].every(Number.isFinite)||step<=0||max<min)return d.jsx(widget,settings);
    const pt=v.languageCode==="pt";
    const simulated=window.x98Preview?.transport==="snapshot-only";
    const format=number=>new Intl.NumberFormat(pt?"pt-BR":"en",{minimumFractionDigits:2,maximumFractionDigits:3}).format(number)+" mm";
    const limit=number=>Number(Math.min(max,Math.max(min,min+Math.round((number-min)/step)*step)).toFixed(6));
    const move=(number,commit)=>{
        const next=limit(number);
        if(next!==value)onChange(next,commit&&!simulated);
        if(drag.current)drag.current.next=next;
    };
    const finish=(cancel=false)=>{
        const update=drag.current;
        drag.current=null;
        if(!update||update.next===update.start)return;
        onChange(cancel?update.start:update.next,!cancel&&!simulated);
    };
    return d.jsxs("div",{className:"x98-travel-control",children:[
        d.jsx("label",{htmlFor:id,children:label}),
        d.jsx("output",{htmlFor:id,children:format(value)}),
        d.jsx("button",{type:"button",disabled:disabled||value<=min,"aria-label":(pt?"Diminuir ":"Decrease ")+label,
            onClick:()=>move(value-step,true),children:"−"}),
        d.jsx("input",{type:"range",id,min,max,step,value,disabled,"aria-valuetext":format(value),
            onPointerDown:()=>{if(!disabled)drag.current={start:value,next:value}},
            onChange:event=>move(event.currentTarget.valueAsNumber,!drag.current),
            onPointerUp:()=>finish(),onPointerCancel:()=>finish(true),onBlur:()=>finish()}),
        d.jsx("button",{type:"button",disabled:disabled||value>=max,"aria-label":(pt?"Aumentar ":"Increase ")+label,
            onClick:()=>move(value+step,true),children:"+"})
    ]});
}
const x98SoundContacts={
    actuation:{body:440,resonance:1050,decay:330,level:.031,duration:.017},
    bottom:{body:245,resonance:680,decay:225,level:.074,duration:.031},
    release:{body:365,resonance:915,decay:305,level:.022,duration:.021}
};
function x98MakeKeySound(context,kind,variant){
    const {body,resonance,decay,level,duration}=x98SoundContacts[kind];
    const sound=context.createBuffer(1,Math.round(context.sampleRate*duration),context.sampleRate);
    const data=sound.getChannelData(0);
    const tuning=1+(variant-1)*.032;
    const smoothing=1-Math.exp(-2*Math.PI*1450/context.sampleRate);
    const drift=1-Math.exp(-2*Math.PI*180/context.sampleRate);
    let texture=0,baseline=0,peak=0;
    for(let i=0;i<data.length;i++){
        const time=i/context.sampleRate;
        texture+=(Math.random()*2-1-texture)*smoothing;
        baseline+=(texture-baseline)*drift;
        const caseRing=.27*Math.sin(2*Math.PI*body*tuning*time)*Math.exp(-time*decay);
        const capRing=.12*Math.sin(2*Math.PI*resonance*tuning*time)*Math.exp(-time*decay*2);
        const contact=.75*(texture-baseline)*Math.exp(-time*decay*1.6);
        const attack=1-Math.exp(-time*1150);
        data[i]=(caseRing+capRing+contact)*attack*Math.min(1,4*(1-time/duration));
        peak=Math.max(peak,Math.abs(data[i]));
    }
    for(let i=0;i<data.length;i++)data[i]*=level/Math.max(peak,.01);
    return sound;
}
let x98Audio;
const x98StabilizedKeys=new Set(["Space","Enter","Backspace","NumpadEnter","ShiftLeft","ShiftRight"]);
function x98KeyAudio(){
    if(!x98Audio){
        const context=new AudioContext();
        const mix=context.createDynamicsCompressor();
        mix.threshold.value=-15;
        mix.ratio.value=6;
        mix.attack.value=.001;
        mix.release.value=.09;
        mix.connect(context.destination);
        x98Audio={context,mix,buffers:new Map(),lastVoice:new Map()};
    }
    return x98Audio;
}
function x98PrimeKeyAudio(){
    if(localStorage.getItem("x98-test-muted")==="true")return;
    const {context}=x98KeyAudio();
    if(context.state!=="running")void context.resume().catch(()=>{});
}
async function x98PlayKeySound(key,pitch=1,kind="bottom",strength=1){
    if(localStorage.getItem("x98-test-muted")==="true")return;
    const {context,mix,buffers,lastVoice}=x98KeyAudio();
    const started=performance.now();
    if(context.state!=="running")await context.resume();
    if(performance.now()-started>180||localStorage.getItem("x98-test-muted")==="true")return;
    const variant=((lastVoice.get(kind)??2)+1)%3;
    lastVoice.set(kind,variant);
    const index=kind+variant;
    if(!buffers.has(index))buffers.set(index,x98MakeKeySound(context,kind,variant));
    const cue=context.createBufferSource();
    const level=context.createGain();
    const large=x98StabilizedKeys.has(key);
    cue.buffer=buffers.get(index);
    cue.playbackRate.value=(large?(key==="Space"?.82:.91):1)*pitch;
    level.gain.value=strength*(large&&kind==="bottom"?1.12:1);
    cue.connect(level);
    level.connect(mix);
    cue.onended=()=>{cue.disconnect();level.disconnect()};
    cue.start();
}
function x98TravelImpacts(play){
    const keys=new Map();
    return {
        observe(key,mm,time,limit){
            const previous=keys.get(key);
            if(mm<=.055){
                if(previous?.peak>=.24)play(key,"release",.68);
                keys.delete(key);
                return;
            }
            const last=previous?.mm??0;
            if(mm===last)return;
            const speed=Math.max(0,(mm-last)/Math.max(5,time-(previous?.time??time-16)));
            const nearBottom=mm>=limit-.075;
            if(nearBottom&&mm>last&&!previous?.contact){
                play(key,"bottom",.76+Math.min(.42,speed*2));
            }
            keys.set(key,{mm,time,peak:Math.max(mm,previous?.peak??0),
                contact:nearBottom||Boolean(previous?.contact&&mm>limit-.45)});
        },
        forget:key=>keys.delete(key),
        reset:()=>keys.clear()
    };
}
function x98TestActuation(travel){
    const mm=travel?.行程按下;
    if(travel?.type!=="行程设置"||!Number.isFinite(mm)||mm<0)return null;
    return {mm,keycap:Math.min(4,mm),pitch:1.10-Math.min(5,mm)*.035};
}
const x98TravelMaps=new WeakMap();
const x98NativeTravelListeners=new WeakMap();
function x98ObserveNativeTravel(device,report,depth){
    const listener=x98NativeTravelListeners.get(device);
    if(listener&&report?.length>=5&&report[0]===5&&report[1]===27&&
        Number.isInteger(report[4])&&Number.isFinite(depth)&&depth>=0&&depth<=6){
        listener(report[4],depth);
    }
}
function x98NativeCourseFrames(positions,points,slot){
    const keys=new Set(positions.values());
    const live=Array(128).fill(0),actuation=Array(128).fill(null);
    for(const [key,position] of positions){
        const point=points.get(key);
        if(Number.isFinite(point)&&point>=0&&point<=6)actuation[position]=Math.round(point*200);
    }
    const held=new Map(),stale=new Set();
    let pending=false,lastFrame=-1;
    return {
        accept(position,depth,now){
            if(!keys.has(position))return;
            const count=Math.round(depth*200);
            if(count)held.set(position,now);else held.delete(position);
            const previouslyStale=stale.delete(position);
            pending=pending||previouslyStale||live[position]!==count;
            live[position]=count;
        },
        flush(now){
            for(const [position,seen] of held){
                if(now-seen<1750)continue;
                held.delete(position);stale.add(position);live[position]=0;pending=true;
            }
            if(!pending)return null;
            pending=false;
            lastFrame=Math.max(Math.floor(now),lastFrame+1);
            return {schema:1,model:2964,firmware:1282,source:"physical",acquisition:"native",slot,
                ms:lastFrame,live:live.slice(),actuation,stale:[...stale]};
        }
    };
}
function x98LiveTravel(frame,keys){
    const native=frame?.source==="physical"&&frame.acquisition==="native";
    const count=value=>Number.isInteger(value)&&value>=0&&value<=1200;
    if(!keys||frame?.schema!==1||frame.model!==2964||frame.firmware!==1282||
        !["physical","synthetic"].includes(frame.source)||!Number.isInteger(frame.slot)||frame.slot<0||frame.slot>3||
        !Number.isSafeInteger(frame.ms)||frame.ms<0||(!native&&frame.ms>125000)||
        !Array.isArray(frame.live)||frame.live.length!==128||!frame.live.every(count)||
        !Array.isArray(frame.actuation)||frame.actuation.length!==128||
            !frame.actuation.every(value=>count(value)||(native&&value===null))||
        (frame.stale!==undefined&&(!Array.isArray(frame.stale)||frame.stale.length>128||
            !frame.stale.every(index=>Number.isInteger(index)&&index>=0&&index<128&&frame.live[index]===0))))return null;
    const held=new Map(),withoutRecent=new Set(),stale=new Set(frame.stale);
    for(const [code,index] of keys){
        const mm=frame.live[index]/200,point=frame.actuation[index]===null?undefined:frame.actuation[index]/200;
        if(stale.has(index))withoutRecent.add(code);
        if(mm>0)held.set(code,{mm,point,keycap:Math.min(4,mm)});
    }
    return {source:frame.source,slot:frame.slot,ms:frame.ms,held,withoutRecent};
}
function x98MeasuredDepth(frame,key,native){
    if(frame&&key&&!frame.withoutRecent.has(key))return frame.held.get(key)?.mm??0;
    return native??null;
}
function x98KeyInMotion(frame,previous){
    let moved="",difference=0;
    for(const code of new Set([...frame.held.keys(),...(previous?.held.keys()??[])])){
        if(frame.withoutRecent.has(code))continue;
        const delta=Math.abs((frame.held.get(code)?.mm??0)-(previous?.held.get(code)?.mm??0));
        if(delta>difference){moved=code;difference=delta}
    }
    return moved;
}
function X98Checkbox({label,checked,mixed,onChange,disabled}){
    return d.jsxs("label",{className:"x98-check-option",children:[
        d.jsx("input",{type:"checkbox",checked:Boolean(checked),"aria-checked":mixed?"mixed":undefined,ref:node=>{if(node)node.indeterminate=Boolean(mixed)},disabled,onChange:event=>onChange(event.currentTarget.checked)}),
        d.jsx("span",{children:label})
    ]});
}
const x98ActuationDrafts=new WeakMap();
const x98ActuationFields={
    press:["行程设置","行程按下"],
    release:["行程设置","行程抬起"],
    bottom:["行程设置","死区"],
    top:["行程设置","顶部死区"],
    rapid:["RT"],
    rtPress:["rt按下"],
    rtRelease:["rt抬起"]
};
function x98ActuationValue(key,field){
    const [head,tail]=x98ActuationFields[field];
    return tail?key[head][tail]:key[head];
}
function planX98Actuation(keys,edits,rtMinimum){
    return keys.flatMap(key=>{
        const next={...edits};
        if(next.rapid&&rtMinimum){
            for(const field of ["rtPress","rtRelease"]){
                const current=x98ActuationValue(key,field);
                if(!Object.hasOwn(next,field)&&Number.isFinite(rtMinimum[field])&&
                    (!Number.isFinite(current)||current<rtMinimum[field]))next[field]=rtMinimum[field];
            }
        }
        const changes=Object.entries(next).filter(([field,value])=>Object.hasOwn(x98ActuationFields,field)&&
            (field==="rapid"?typeof value==="boolean":Number.isFinite(value))&&
            x98ActuationValue(key,field)!==value);
        return changes.length?[{key,changes}]:[];
    });
}
function X98ActuationField({label,value,min,max,step,disabled,onEdit,onCommit,format,mixedText}){
    const id=h.useId(),pointer=h.useRef(false);
    const mixed=value===undefined;
    return d.jsxs("div",{className:"x98-actuation-field",children:[
        d.jsx("label",{htmlFor:id,children:label}),
        d.jsx("output",{htmlFor:id,children:mixed?mixedText:format(value)}),
        d.jsx("input",{id,type:"range",min,max,step,value:value??min,disabled,"data-mixed":mixed,
            "aria-valuetext":mixed?mixedText:format(value),
            onPointerDown:()=>{pointer.current=true},
            onPointerUp:()=>{pointer.current=false;onCommit()},
            onPointerCancel:()=>{pointer.current=false},
            onBlur:()=>{if(pointer.current){pointer.current=false;onCommit()}},
            onChange:event=>onEdit(event.currentTarget.valueAsNumber,!pointer.current)}),
        d.jsx("button",{type:"button",className:"x98-actuation-step",disabled:disabled||!mixed&&value<=min,
            "aria-label":label+" − "+format(step),onClick:()=>onEdit(Math.max(min,(value??min)-step),true),children:"−"}),
        d.jsx("button",{type:"button",className:"x98-actuation-step",disabled:disabled||!mixed&&value>=max,
            "aria-label":label+" + "+format(step),onClick:()=>onEdit(Math.min(max,(value??min)+step),true),children:"+"})
    ]});
}
function X98ActuationEditor(){
    ze();
    const device=v.getCurrentDevice(),options=b.state_行程设置,pt=v.languageCode==="pt";
    const [rtSplit,setRtSplit]=h.useState(false),[releaseOpen,setReleaseOpen]=h.useState(false);
    const [notice,setNotice]=h.useState(""),[,refresh]=h.useReducer(value=>value+1,0);
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const selected=new Set(b.当前选中按键_多键);
    if(b.当前选中按键_单键)selected.add(b.当前选中按键_单键);
    const keys=(device?.磁轴?.所有按键??[]).filter(key=>selected.has(key.按键)&&
        key.行程设置?.type==="行程设置"&&!b.getIs禁用当前选中按键的行程设置和死区设置(key.按键));
    const slot=device?.KB改键设置?.当前按键层;
    const signature=keys.map(key=>key.按键).sort().join("|");
    const draft=x98ActuationDrafts.get(device);
    const matching=Boolean(draft&&draft.slot===slot&&draft.signature===signature);
    const edits=matching?draft.edits:{};
    const active=Boolean(device?.isOnline&&Number.isInteger(slot)&&keys.length);
    const locked=Boolean(draft&&!matching);
    const automatic=options.autoSaveMode&&keys.length===1&&!protectedMode;
    const uniform=field=>{
        if(Object.hasOwn(edits,field))return edits[field];
        const value=keys[0]&&x98ActuationValue(keys[0],field);
        return keys.every(key=>x98ActuationValue(key,field)===value)?value:undefined;
    };
    const millimeters=h.useMemo(()=>new Intl.NumberFormat(pt?"pt-BR":"en",{
        minimumFractionDigits:2,maximumFractionDigits:3
    }),[pt]);
    const format=value=>millimeters.format(value)+" mm";
    const topSupported=v.isSupportTopDeadZone();
    const pressMax=Math.min(options.按下行程最大值,...keys.map(key=>b.get轴体行程最大值byKeyCode(key.按键)||options.按下行程最大值));
    const releaseMax=Math.min(options.抬起键程最大值,...keys.map(key=>{
        const max=b.get轴体行程最大值byKeyCode(key.按键)||options.抬起键程最大值;
        return max-(edits.bottom??key.行程设置.死区??0);
    }));
    const fields={
        press:[pt?"Acionamento":"Actuation",options.按下行程最小值,pressMax,options.按下行程步进],
        release:[pt?"Soltura":"Release",options.抬起键程最小值,releaseMax,options.抬起键程步进],
        bottom:[pt?"Zona morta inferior":"Bottom dead zone",options.死区最小值,options.死区最大值,.05],
        top:[pt?"Zona morta superior":"Top dead zone",options.topDeadZoneMin,options.topDeadZoneMax,.05],
        rtPress:[pt?"Sensibilidade do RT ao pressionar":"Rapid Trigger press sensitivity",options.RT按下_最小值,options.RT按下_最大值,options.RT按下_步进],
        rtRelease:[pt?"Sensibilidade do RT ao soltar":"Rapid Trigger release sensitivity",options.RT抬起_最小值,options.RT抬起_最大值,options.RT抬起_步进]
    };
    const apply=changes=>{
        if(!active||protectedMode||locked||device!==v.getCurrentDevice()||slot!==device.KB改键设置?.当前按键层)return;
        if(x98ConfirmedSlots.get(device)!==slot){
            setNotice(pt?"Aguarde o teclado confirmar o slot ativo. O rascunho foi mantido.":
                "Wait for the keyboard to confirm the active slot. Your draft is still available.");
            return;
        }
        if(device.按键修改动作||window.x98Operation){
            setNotice(pt?"Aguarde a alteração anterior terminar.":"Wait for the previous change to finish.");
            return;
        }
        if(Object.entries(changes).some(([field,value])=>{
            if(field==="rapid")return false;
            const [,min,max]=fields[field];
            return !Number.isFinite(value)||value<min||value>max;
        })){
            setNotice(pt?"Confira os limites do curso para as teclas selecionadas.":"Check the travel limits for the selected keys.");
            return;
        }
        const changePlan=planX98Actuation(keys,changes,{rtPress:fields.rtPress[1],rtRelease:fields.rtRelease[1]});
        for(const {key,changes} of changePlan)for(const [field,value] of changes){
            const [head,tail]=x98ActuationFields[field];
            if(tail)key[head][tail]=value;
            else key[head]=value;
        }
        if(changePlan.length){
            device.按键修改动作={type:"磁轴修改",keys:changePlan.map(({key})=>key.按键)};
            if(b.当前选中按键_单键)b.同步选中按键行程设置(b.当前选中按键_单键);
            setNotice(pt?"Ajustes enviados ao driver.":"Settings sent to the driver.");
        }
        x98ActuationDrafts.delete(device);
        refresh();
    };
    const stage=(changes,commit)=>{
        if(!active||locked)return;
        const next={...x98ActuationDrafts.get(device)?.edits,...changes};
        for(const [field,value] of Object.entries(next)){
            if(keys.every(key=>x98ActuationValue(key,field)===value))delete next[field];
        }
        if(Object.keys(next).length)x98ActuationDrafts.set(device,{slot,signature,edits:next});
        else x98ActuationDrafts.delete(device);
        setNotice("");
        refresh();
        if(commit&&automatic)apply(next);
    };
    const field=(name,link=null)=>{
        const [label,min,max,step]=fields[name];
        if(![min,max,step].every(Number.isFinite)||max<min||step<=0)return null;
        const formatValue=value=>Number((min+Math.round((Math.max(min,Math.min(max,value))-min)/step)*step).toFixed(6));
        return d.jsx(X98ActuationField,{label,min,max,step,format,value:uniform(name),disabled:!active||locked,
            mixedText:keys.length?(pt?"Misto":"Mixed"):"—",
            onEdit:(value,commit)=>{
                const next=formatValue(value);
                stage(link?{[name]:next,[link]:next}:{[name]:next},commit);
            },onCommit:()=>{if(automatic)apply(x98ActuationDrafts.get(device)?.edits??{})}},name);
    };
    const changed=Object.keys(edits),rapid=uniform("rapid");
    const showRapid=rapid!==false&&keys.length>0;
    const sensitivityMixed=uniform("rtPress")!==uniform("rtRelease")||uniform("rtPress")===undefined||uniform("rtRelease")===undefined;
    const showSplit=rtSplit||sensitivityMixed;
    const slotName=Number.isInteger(slot)?profileX98LocalLabel(slot,(pt?"Perfil ":"Profile ")+(slot+1)):"";
    const scope=pt?"Slot "+(slot+1)+" · "+slotName+" · "+keys.length+(keys.length===1?" tecla":" teclas"):
        "Slot "+(slot+1)+" · "+slotName+" · "+keys.length+(keys.length===1?" key":" keys");
    const discard=()=>{x98ActuationDrafts.delete(device);setNotice("");refresh()};
    return d.jsxs("section",{className:"x98-travel x98-actuation-editor",children:[
        d.jsx(X98TravelOptions,{draft:changed.length||locked}),
        !keys.length&&d.jsx("p",{className:"x98-travel-empty",children:pt?"Selecione as teclas que deseja ajustar.":"Select the keys you want to adjust."}),
        keys.length>0&&d.jsxs("div",{className:"x98-actuation-columns",children:[
            d.jsxs("section",{className:"x98-actuation-card",children:[
                d.jsx("h2",{children:pt?"Curso das teclas":"Key travel"}),
                d.jsxs("div",{className:"x98-actuation-travel",children:[
                    d.jsx(E2,{}),d.jsxs("div",{children:[
                        field("press"),
                        d.jsx(X98Checkbox,{label:pt?"Ajustar a soltura":"Adjust release",checked:releaseOpen||changed.includes("release"),onChange:setReleaseOpen}),
                        (releaseOpen||changed.includes("release"))&&field("release")
                    ]})
                ]}),
                d.jsxs("details",{className:"x98-actuation-zones",children:[
                    d.jsx("summary",{children:pt?"Zonas mortas":"Dead zones"}),field("bottom"),topSupported&&field("top")
                ]})
            ]}),
            d.jsxs("section",{className:"x98-actuation-card",children:[
                d.jsx("h2",{children:"Rapid Trigger"}),
                d.jsx(X98Checkbox,{label:pt?"Rapid Trigger contínuo":"Continuous Rapid Trigger",checked:rapid, mixed:rapid===undefined,
                    disabled:!active||locked,onChange:value=>stage({rapid:value},true)}),
                showRapid&&d.jsxs(d.Fragment,{children:[
                    d.jsx(X98Checkbox,{label:pt?"Sensibilidades separadas":"Separate sensitivities",
                        checked:showSplit,disabled:sensitivityMixed,onChange:setRtSplit}),
                    field("rtPress",showSplit?null:"rtRelease"),showSplit&&field("rtRelease")
                ]})
            ]})
        ]}),
        (locked||changed.length>0)&&d.jsxs("div",{className:"x98-actuation-review","aria-live":"polite",children:[
            d.jsx("span",{children:locked?(pt?"Há ajustes pendentes no slot "+(draft.slot+1)+". Volte à seleção original ou descarte as alterações.":
                "There are pending settings in slot "+(draft.slot+1)+". Return to the original selection or discard the changes."):
                scope+" · "+changed.map(name=>name==="rapid"?"Rapid Trigger":fields[name][0]).join(", ")}),
            d.jsx("button",{type:"button",className:"x98-action",onClick:discard,children:pt?"Descartar ajustes":"Discard settings"}),
            !locked&&d.jsx("button",{type:"button",className:"x98-action primary",disabled:protectedMode||!active,
                onClick:()=>apply(edits),children:keys.length>1?(pt?"Aplicar ao grupo":"Apply to group"):(pt?"Aplicar ajustes":"Apply settings")}),
            !locked&&protectedMode&&d.jsx("small",{children:pt?"USB bloqueado":"USB blocked"})
        ]}),
        notice&&d.jsx("p",{role:"status",children:notice})
    ]});
}
function X98TravelOptions({draft}){
    ze();
    const pt=v.languageCode==="pt",simulated=window.x98Preview?.transport==="snapshot-only";
    const options=b.state_行程设置,online=Boolean(v.getCurrentDevice()?.isOnline);
    const [showValues,setValues]=h.useState(()=>localStorage.getItem("x98-he-overlay-values")==="true");
    const [previewStab,setPreviewStab]=h.useState(()=>b.getRTStabValue()||0);
    const [previewPrevent,setPreviewPrevent]=h.useState(()=>Boolean(b.当前防误触()));
    const stability=simulated?previewStab:b.getRTStabValue();
    const prevention=simulated?previewPrevent:b.当前防误触();
    const changeValues=next=>{
        document.querySelector(".x98-keyboard-workspace .x98-faces")?.classList.toggle("x98-show-readings",next);
        localStorage.setItem("x98-he-overlay-values",String(next));
        setValues(next);
    };
    const toggleStability=enabled=>{
        if(simulated)setPreviewStab(enabled?25:0);
        else if(online&&Boolean(options.isRTStab启用)!==enabled)b.toggleRTStab();
    };
    return d.jsxs("div",{className:"x98-travel-options",children:[
        d.jsxs("div",{className:"x98-travel-command",children:[
            d.jsx(X98KeySelection,{}),
            d.jsx("small",{className:"x98-selection-summary",role:"status","aria-live":"polite"})
        ]}),
        d.jsxs("div",{className:"x98-travel-preferences",role:"group","aria-label":pt?"Opções de acionamento":"Actuation options",children:[
            d.jsx(X98Checkbox,{label:pt?"Salvar automaticamente em uma tecla":"Auto-save single-key edits",checked:options.autoSaveMode,disabled:!!draft,onChange:next=>{options.autoSaveMode=next}}),
            d.jsx(X98Checkbox,{label:pt?"Valores nas teclas":"Values on keys",checked:showValues,onChange:changeValues}),
            d.jsxs("div",{className:"x98-rt-stability",children:[
                d.jsx(X98Checkbox,{label:pt?"Estabilidade do RT":"RT stability",checked:Boolean(stability),
                    disabled:!simulated&&!online,onChange:toggleStability}),
                Boolean(stability)&&d.jsx("select",{value:stability,disabled:!simulated&&!online,
                    "aria-label":pt?"Nível de estabilidade do RT":"RT stability level",onChange:event=>{
                        const level=Number(event.currentTarget.value);
                        if(simulated)setPreviewStab(level);
                        else if(online)b.设置RTStab(level);
                    },children:[25,50,75,100].map(level=>d.jsx("option",{value:level,children:level+"%"},level))})
            ]}),
            d.jsx(X98Checkbox,{label:pt?"Evitar toques acidentais":"Prevent accidental presses",checked:prevention,
                disabled:!simulated&&!online,onChange:next=>{if(simulated)setPreviewPrevent(next);else if(online)b.设置防误触(next)}})
        ]})
    ]});
}
function x98RetainKeyboardArt(){
    const selector=".x98-keyboard-visual svg.x98-star-black";
    const board=document.querySelector(selector);
    if(!board)return;
    const {left,top,width,height}=board.getBoundingClientRect();
    if(!width||!height)return;
    document.querySelector(".x98-board-transition-art")?.remove();
    const art=document.createElement("div");
    art.className="x98-board-transition-art";
    art.setAttribute("aria-hidden","true");
    Object.assign(art.style,{left:left+"px",top:top+"px",width:width+"px",height:height+"px"});
    document.getElementById("app").append(art);
    const expires=performance.now()+400;
    const check=()=>{
        if(!art.isConnected)return;
        const next=document.querySelector(selector);
        if(next&&next!==board||performance.now()>=expires){art.remove();return}
        requestAnimationFrame(check);
    };
    requestAnimationFrame(check);
}
function X98KeyboardTabs({pages,current,choose,fn=false}){
    const pt=v.languageCode==="pt",magnetic=!v.getCurrentDevice()?.deviceType?.other?.noMagneticSwitch;
    const entries=[
        [vi.自定义按键,pt?"Mapeamento":"Key mapping","keyboard"],
        [vi.磁轴设置,pt?"Acionamento":"Actuation","actuation"],
        [magnetic?vi.高级设置:vi.高级设置_Nomag,pt?"Teclas avançadas":"Advanced keys","advanced"]
    ];
    return d.jsx("nav",{className:"x98-keyboard-tabs x98-section-nav","aria-label":pt?"Configuração do teclado":"Keyboard configuration",
        children:[
            ...entries.filter(([index])=>(magnetic||index!==vi.磁轴设置)&&(!pages||pages[index]&&!pages[index].disabled))
                .map(([index,label,icon])=>d.jsxs("button",{type:"button","aria-current":!fn&&current===index?"page":undefined,
                    onClick:()=>{if(fn)x98RetainKeyboardArt();if(choose)choose(index);else openX98KeyboardTab(index)},
                    children:[d.jsx(X98Glyph,{size:19,icon}),label]},index)),
            x98FnPageIndex>=0&&d.jsxs("button",{type:"button","aria-current":fn?"page":undefined,
                onClick:()=>{if(!fn&&v.宏编辑.isRecord==="stop"){x98RetainKeyboardArt();openX98FnPage()}},
                children:[d.jsx(X98Glyph,{size:19,icon:"fn"}),pt?"Camada Fn":"Fn layer"]},"fn")
        ]});
}
function X98SectionHeader({pt,en,slot=false,actions,description}){
    return d.jsxs("header",{className:"x98-page-heading",children:[
        d.jsxs("div",{children:[d.jsx("h1",{children:v.languageCode==="pt"?pt:en}),description&&d.jsx("p",{children:description})]}),
        (slot||actions)&&d.jsxs("div",{className:"x98-heading-actions",children:[slot&&d.jsx(X98EditorSlot,{}),actions]})
    ]});
}
function X98ProductBoard({perspective=false}){
    const board=h.useRef(null);
    h.useEffect(()=>{
        if(perspective)return;
        let live=true;
        import("./perfis-x98he.mjs").then(({mountX98Activity})=>{
            if(live&&board.current)mountX98Activity(board.current);
        }).catch(()=>{});
        return()=>{live=false};
    },[perspective]);
    return d.jsx("div",{ref:board,className:perspective?"x98-product-board x98-product-perspective":"x98-product-board","aria-hidden":true});
}
function X98SidebarAccount({current,onClick}){
    const pt=v.languageCode==="pt",user=v.currentUser;
    return d.jsxs("button",{type:"button",className:"x98-sidebar-account","data-page":"个人中心",disabled:v.宏编辑.isRecord!=="stop",
        "aria-label":pt?"Conta":"Account","aria-current":current?"page":undefined,onClick,children:[
            d.jsx(X98Glyph,{path:x98NavPaths["个人中心"],size:24,icon:"account"}),
            d.jsxs("span",{children:[
                d.jsx("strong",{children:user?.name||(pt?"Conta":"Account")}),
                d.jsx("small",{children:user?(pt?"Conta":"Account"):(pt?"Entrar":"Sign in")})
            ]}),
            d.jsx(X98Glyph,{path:"m9 6 6 6-6 6",size:15})
        ]});
}
function X98HeaderTools(){
    const pt=v.languageCode==="pt";
    const notice=h.useRef(null),help=h.useRef(null);
    const profile=v.getCurrentDevice()?.KB改键设置?.当前按键层;
    const stop=v.宏编辑.isRecord==="stop";
    const pop=(ref,label,path,icon)=>d.jsx("button",{type:"button",className:"x98-header-icon","aria-label":label,
        "aria-haspopup":"dialog",title:label,onClick:()=>ref.current.showModal(),children:d.jsx(X98Glyph,{path,size:20,icon})});
    const modal=(ref,id,title,body)=>d.jsxs("dialog",{ref,className:"x98-lab-dialog x98-header-dialog","aria-labelledby":id,children:[
        d.jsx("h2",{id,children:title}),body,
        d.jsx("button",{type:"button",onClick:()=>ref.current.close(),children:pt?"Fechar":"Close"})
    ]});
    return d.jsxs(d.Fragment,{children:[
        d.jsx("button",{type:"button",className:"x98-header-device",disabled:!stop,onClick:()=>{v.isShowWelcomePage=true},children:[
            "X98 HE",d.jsx(X98Glyph,{path:"m6 9 6 6 6-6",size:15})
        ]}),
        d.jsx(ProfileX98Current,{}),
        pop(notice,pt?"Estado do dispositivo":"Device status","M5 17h14l-2-4V9a5 5 0 0 0-10 0v4zm5 3a2 2 0 0 0 4 0","bell"),
        pop(help,pt?"Ajuda":"Help","M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M9 9a3 3 0 1 1 4 3v2m0 3h.01","help"),
        modal(notice,"x98-notice-title",pt?"Estado do dispositivo":"Device status",d.jsx("p",{children:Number.isInteger(profile)?
            (pt?"Perfil aberto: ":"Open profile: ")+profileX98LocalLabel(profile,(pt?"Perfil ":"Profile ")+(profile+1)):
            (pt?"Nenhum perfil confirmado.":"No profile confirmed.")})),
        modal(help,"x98-help-title",pt?"Ajuda":"Help",d.jsxs("div",{children:[
            d.jsx("p",{children:pt?"Conecte o teclado por USB. Use Teclado para configurar as teclas e Dispositivo para consultar conexão, testes e firmware.":"Connect via USB. Use Keyboard to configure keys and Device to check the connection, tests, and firmware."}),
            d.jsx("a",{href:"https://attackshark.com/pages/contact",target:"_blank",rel:"noopener noreferrer",children:pt?"Suporte Attack Shark":"Attack Shark support"})
        ]}))
    ]});
}
function X98WindowControls(){
    const pt=v.languageCode==="pt";
    const resize=()=>{
        const remote=window.require?.("@electron/remote");
        const max=remote?.getCurrentWindow?.()?.isMaximized?.();
        zn.operateElectron(max?"unmaximize":"maximize");
    };
    if(!Ct&&window.x98Preview?.transport!=="snapshot-only")return null;
    const buttons=[
        [pt?"Minimizar":"Minimize","M5 12h14",()=>zn.operateElectron("hide")],
        [pt?"Maximizar ou restaurar":"Maximize or restore","M5 5h14v14H5z",resize],
        [pt?"Fechar":"Close","m5 5 14 14M19 5 5 19",()=>zn.operateElectron("exit")]
    ];
    return d.jsx("div",{className:"x98-window-controls",children:buttons.map(([label,path,onClick])=>
        d.jsx("button",{type:"button","aria-label":label,title:label,disabled:!Ct,onClick,children:d.jsx(X98Glyph,{path,size:18})},label))});
}
function X98Welcome({children}){
    ze(false,8);
    const pt=v.languageCode==="pt",device=v.getCurrentDevice(),dialog=h.useRef(null);
    const online=isX98ProfileDevice()&&device?.isOnline;
    const otherDevice=Object.values(v.deviceDic??{}).some(entry=>entry.isOnline&&Number(entry.deviceType?.id)!==2964);
    const preview=window.x98Preview?.transport==="snapshot-only";
    const slot=online?x98ConfirmedSlots.get(device):undefined;
    const firmware=online&&!preview?device.deviceType.version?.usb:undefined;
    const transport={usb:"USB","24g":"2,4 GHz",bt:"Bluetooth"}[device?.deviceType?.connect];
    const connection=preview?(pt?"Modo protegido":"Protected mode"):(pt?"Conectado":"Connected")+(transport?" ("+transport+")":"");
    const [help,setHelp]=h.useState("guide");
    const openHelp=()=>{setHelp("guide");dialog.current.showModal()};
    const enter=action=>{v.isShowWelcomePage=false;action?.()};
    const shortcuts=[
        [pt?"Personalizar teclas":"Map keys",pt?"Remapeie, crie macros e configure funções avançadas.":"Remap keys, create macros, and set advanced functions.",x98NavPaths["键盘设置"],()=>openX98KeyboardTab(vi.自定义按键)],
        [pt?"Ajustar atuação":"Adjust actuation",pt?"Defina o ponto de acionamento e o Rapid Trigger.":"Set actuation and Rapid Trigger.","M3 6h18M3 12h18M3 18h18M7 4v4m8 2v4m-5 2v4",()=>openX98KeyboardTab(vi.磁轴设置)],
        [pt?"Iluminação RGB":"RGB lighting",pt?"Escolha efeitos, cores e personalize por tecla.":"Choose effects, colors, and per-key lighting.",x98NavPaths["x98-rgb"],openX98LightingPage]
    ];
    const action=(label,path,onClick,primary=false,icon)=>d.jsxs("button",{type:"button","data-primary":primary||undefined,
        onClick,children:[d.jsx(X98Glyph,{path,size:25,icon}),label]});
    return d.jsxs("div",{className:"x98-welcome",children:[
        d.jsxs("aside",{className:"x98-welcome-product",children:[
            d.jsx("img",{className:"x98-mark",src:Ire,alt:"Attack Shark",width:180,height:54}),
            d.jsx("h1",{children:pt?"Bem-vindo ao Attack Shark":"Welcome to Attack Shark"}),
            d.jsx("p",{children:pt?"Gerencie e personalize o seu teclado com controle total de performance, teclas e iluminação.":"Manage and customize your keyboard performance, keys, and lighting."}),
            d.jsx("div",{className:"x98-welcome-art",children:d.jsx(X98ProductBoard,{perspective:true})}),
            d.jsxs("footer",{children:[
                action(pt?"Ajuda e suporte":"Help and support","M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M9 9a3 3 0 1 1 4 3v2m0 3h.01",()=>{setHelp("support");dialog.current.showModal()},false,"help")
            ]})
        ]}),
        d.jsxs("main",{className:"x98-welcome-controls",children:[
            d.jsx("div",{className:"x98-welcome-top",children:d.jsx(X98WindowControls,{})}),
            d.jsxs("section",{className:"x98-welcome-selection",children:[
                d.jsxs("header",{children:[
                    d.jsxs("div",{children:[d.jsx("h2",{children:pt?"Dispositivos":"Devices"}),
                        online&&d.jsx("p",{children:pt?"Selecione seu teclado para abrir os controles.":"Select your keyboard to open its controls."})]})
                ]}),
                online&&d.jsxs("button",{type:"button",className:"x98-welcome-device-button","aria-label":pt?"Abrir X98 HE":"Open X98 HE",onClick:()=>enter(),children:[
                    d.jsx(X98ProductBoard,{}),
                    d.jsxs("span",{className:"x98-welcome-device-name",children:[
                        d.jsx("strong",{children:"X98 HE"}),
                        d.jsx("span",{children:pt?"Teclado Magnético (Hall Effect)":"Magnetic Keyboard (Hall Effect)"}),
                        d.jsxs("span",{className:"x98-home-status","data-online":!preview,children:[
                            d.jsx(X98Glyph,{path:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0m-13 0 3 3 5-6",size:18,icon:"check"}),connection
                        ]})
                    ]}),
                    d.jsx("span",{className:"x98-welcome-device-meta",children:[
                        [pt?"Perfil ativo":"Active profile",Number.isInteger(slot)?profileX98LocalLabel(slot,(pt?"Perfil ":"Profile ")+(slot+1)):(pt?"A confirmar":"Unconfirmed")],
                        ["Firmware",Number.isInteger(firmware)&&firmware>0?"V"+firmware.toString(16).toUpperCase():(pt?"Indisponível":"Unavailable")],
                        ["Driver","v__X98_OEM__"]
                    ].map(([name,value])=>d.jsxs("span",{children:[d.jsx("span",{children:name}),d.jsx("b",{children:value})]},name))}),
                    d.jsx(X98Glyph,{path:"m9 6 6 6-6 6",size:18,className:"x98-device-enter-arrow"})
                ]}),
                !online&&(otherDevice?d.jsx("div",{className:"x98-welcome-native",children}):
                    d.jsxs("section",{className:"x98-welcome-disconnected","aria-labelledby":"x98-offline-title",children:[
                        d.jsx("div",{className:"x98-offline-icon",children:d.jsx(X98Glyph,{path:x98NavPaths["x98-usb"],size:30})}),
                        d.jsxs("div",{children:[
                            d.jsx("h3",{id:"x98-offline-title",children:pt?"Nenhum teclado conectado":"No keyboard connected"}),
                            d.jsx("p",{role:"status",children:pt?"Conecte o X98 HE com o cabo USB. Ele aparecerá aqui automaticamente.":"Connect the X98 HE with its USB cable. It will appear here automatically."})
                        ]})
                    ]})),
                d.jsx("div",{className:"x98-welcome-actions",children:
                    action(pt?"Guia de configuração":"Setup guide","M12 6c-3-3-7-3-10-1v14c3-2 7-2 10 1 3-3 7-3 10-1V5c-3-2-7-2-10 1v14",openHelp,!online,"guide")
                }),
                online&&d.jsxs("section",{className:"x98-welcome-start",children:[
                    d.jsx("h3",{children:pt?"Comece por aqui":"Get started"}),
                    d.jsx("div",{className:"x98-home-shortcuts",children:shortcuts.map(([title,description,icon,go],index)=>
                        d.jsxs("button",{type:"button",onClick:()=>enter(go),children:[
                            d.jsx(X98Glyph,{path:icon,size:39,icon:["keyboard","sliders","rgb"][index]}),
                            d.jsxs("span",{children:[d.jsx("strong",{children:title}),d.jsx("small",{children:description})]}),
                            d.jsx(X98Glyph,{path:"m9 6 6 6-6 6",size:17})
                        ]},title))})
                ]})
            ]})
        ]}),
        d.jsxs("dialog",{ref:dialog,className:"x98-lab-dialog x98-welcome-help","aria-labelledby":"x98-welcome-help-title",children:[
            d.jsx("h2",{id:"x98-welcome-help-title",children:help==="guide"?(pt?"Guia de configuração":"Setup guide"):(pt?"Ajuda e suporte":"Help and support")}),
            d.jsx("p",{children:help==="guide"?(pt?"Conecte o X98 HE via USB e selecione o teclado. Abra Teclado para remapear teclas, Acionamento para ajustar o Rapid Trigger, ou Iluminação RGB para mudar os efeitos.":"Connect the X98 HE over USB, then select it. Open Keyboard to remap keys, Actuation to set Rapid Trigger, or RGB Lighting to change effects."):
                (pt?"Use o suporte do fabricante para tirar dúvidas, relatar problemas ou enviar sugestões.":"Use the manufacturer’s support to ask questions, report issues, or send feedback.")}),
            help!=="guide"&&d.jsx("a",{href:"https://attackshark.com/pages/contact",target:"_blank",rel:"noopener noreferrer",children:pt?"Suporte Attack Shark":"Attack Shark support"}),
            d.jsx("button",{type:"button",onClick:()=>dialog.current.close(),children:pt?"Fechar":"Close"})
        ]})
    ]});
}
function X98Home(){
    ze(false,8);
    const device=v.getCurrentDevice(),pt=v.languageCode==="pt";
    const online=Boolean(device?.isOnline),preview=window.x98Preview?.transport==="snapshot-only";
    const transport={usb:"USB","24g":"2,4 GHz",bt:"Bluetooth"}[device?.deviceType?.connect];
    const slot=online?x98ConfirmedSlots.get(device):undefined;
    const rate=online&&!preview?readX98ConfiguredRate(device):undefined;
    const firmware=online&&!preview?device.deviceType?.version?.usb:undefined;
    const stats=[
        [pt?"Perfil ativo":"Active profile",Number.isInteger(slot)?profileX98LocalLabel(slot,(pt?"Perfil ":"Profile ")+(slot+1)):(pt?"A confirmar":"Unconfirmed"),x98LayersPath,()=>openX98ProfilePage()],
        ["Polling Rate",rate===undefined?(pt?"A confirmar":"Unconfirmed"):formatX98Rate(rate,pt),x98NavPaths["x98-test"],openX98DeviceConnection],
        ["Firmware",Number.isInteger(firmware)&&firmware>0?"V"+firmware.toString(16).toUpperCase():(pt?"Indisponível":"Unavailable"),x98NavPaths["x98-chip"],()=>openX98DevicePage("x98-device-updates")],
        [pt?"Camada Fn":"Fn layer",pt?"Editar atalhos":"Edit shortcuts",x98LayersPath,openX98FnPage]
    ];
    const shortcuts=[
        [pt?"Personalizar teclas":"Map keys",pt?"Mapeamento, funções e camadas.":"Mapping, functions, and layers.",x98NavPaths["键盘设置"],()=>openX98KeyboardTab(vi.自定义按键),x98KeyboardPageIndex],
        [pt?"Ajustar atuação":"Adjust actuation",pt?"Ponto de acionamento, Rapid Trigger e sensibilidade.":"Actuation point, Rapid Trigger, and sensitivity.","M4 7h16M4 12h16M4 17h16M8 5v4m8 1v4m-5 1v4",()=>openX98KeyboardTab(vi.磁轴设置),device?.deviceType?.other?.noMagneticSwitch?-1:x98KeyboardPageIndex],
        [pt?"Iluminação RGB":"RGB lighting",pt?"Efeitos, cores e personalização por tecla.":"Effects, colors, and per-key customization.",x98NavPaths["x98-rgb"],openX98LightingPage,x98LightingPageIndex],
        [pt?"Macros":"Macros",pt?"Crie, grave e gerencie sequências de comandos.":"Record and manage key sequences.",x98NavPaths["x98-macro"],openX98MacroPage,x98MacroPageIndex]
    ];
    return d.jsxs("main",{className:"x98-home",children:[
        d.jsxs("section",{className:"x98-home-device","aria-labelledby":"x98-home-title",children:[
            d.jsxs("div",{className:"x98-home-device-copy",children:[
                d.jsx("span",{className:"x98-home-welcome",children:pt?"Bem-vindo ao Attack Shark":"Welcome to Attack Shark"}),
                d.jsx("h1",{id:"x98-home-title",children:"X98 HE"}),
                d.jsx("p",{children:pt?"Teclado Magnético (Hall Effect)":"Magnetic Keyboard (Hall Effect)"}),
                d.jsxs("span",{className:"x98-home-status","data-online":online&&!preview,children:[
                    d.jsx(X98Glyph,{path:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0m-13 0 3 3 5-6",size:19,icon:"check"}),preview?(pt?"Modo protegido":"Protected mode"):
                        online?(pt?"Conectado":"Connected")+(transport?" via "+transport:""):(pt?"Desconectado":"Disconnected")
                ]})
            ]}),
            d.jsx(X98ProductBoard,{})
        ]}),
        d.jsx("dl",{className:"x98-home-stats",children:stats.map(([name,value,icon,open],index)=>d.jsxs("div",{children:[
            d.jsx(X98Glyph,{path:icon,size:26,icon:["layers","waveform","chip","layers"][index]}),
            d.jsx("dt",{children:name}),
            d.jsx("dd",{children:open?d.jsx("button",{type:"button",onClick:open,children:value}):value})
        ]},name))}),
        d.jsxs("section",{className:"x98-home-links","aria-labelledby":"x98-home-links-title",children:[
            d.jsx("h2",{id:"x98-home-links-title",children:pt?"Acesso rápido":"Quick access"}),
            d.jsx("div",{className:"x98-home-shortcuts",children:shortcuts.map(([title,description,icon,action,page],index)=>page>=0&&
                d.jsxs("button",{type:"button",onClick:action,children:[
                    d.jsx(X98Glyph,{path:icon,size:25,icon:["keyboard","sliders","rgb","macro"][index]}),
                    d.jsxs("span",{children:[d.jsx("strong",{children:title}),d.jsx("small",{children:description})]}),
                    d.jsx(X98Glyph,{path:"m9 6 6 6-6 6",size:16})
                ]},title))})
        ]})
    ]});
}
function X98ResetKeyAction({fn=false}){
    ze(false,12);
    const pt=v.languageCode==="pt",selected=b.当前选中按键_单键;
    const editable=b.isDeviceConnected&&window.x98Preview?.transport!=="snapshot-only"&&selected!=null&&
        (fn?!b.系统按键.has(selected):v.isResetButtonEnabled());
    return d.jsx(ProfileX98Action,{disabled:!editable,onClick:()=>{
        const device=v.getCurrentDevice(),slot=device?.KB改键设置?.当前按键层;
        const target=b.keyCodeToDisplayText[selected]??selected;
        if(!window.confirm(pt?"Restaurar "+target+(fn?" na camada Fn":" no slot "+(slot+1))+"?":
            "Reset "+target+(fn?" on the Fn layer":" in slot "+(slot+1))+"?"))return;
        if(device!==v.getCurrentDevice()||slot!==device?.KB改键设置?.当前按键层||selected!==b.当前选中按键_单键)return;
        if(fn)b.恢复按键_Fn层设置页();
        else{b.恢复按键_键盘设置页();b.reset_键盘状态_UI层()}
    },children:pt?"Restaurar tecla":"Reset key"});
}
function X98KeyboardHeader({fn=false,mapping=false}){
    const pt=v.languageCode==="pt";
    const description=fn?(pt?"Configure os atalhos da camada Fn.":"Configure Fn layer shortcuts."):
        pt?"Personalize as teclas, atribua funções, crie atalhos e macros.":"Customize keys, assign functions, and create shortcuts and macros.";
    return d.jsx(X98SectionHeader,{pt:fn?"Camada Fn":"Teclado",en:fn?"Fn layer":"Keyboard",description,slot:!fn&&!mapping,
        actions:!mapping&&d.jsx(X98ResetKeyAction,{fn})});
}
function X98KeyboardCanvas({board,actuation=false,fn=false,mapping=false,layer}){
    const pt=v.languageCode==="pt";
    const legends=[
        ["modified",pt?"Tecla modificada":"Remapped key",""],
        !actuation&&!fn&&["disabled",pt?"Tecla desativada":"Disabled key",""],
        fn&&["system",pt?"Tecla do sistema":"System key",""],
        b.shouldSwitchBeDisplayed&&["switch",pt?"Tipo de switch":"Switch type",""],
        actuation&&["press",pt?"Acionamento":"Actuation","A"],
        actuation&&["release",pt?"Soltura":"Release","S"],
        actuation&&["rapid",pt?"Rapid Trigger":"Rapid Trigger","RT"]
    ].filter(Boolean);
    return d.jsxs("section",{className:"x98-keyboard-canvas","data-highlight":b.isHighlightKeyboard||undefined,"aria-label":pt?"Teclado X98 HE":"X98 HE keyboard",children:[
            d.jsx("div",{className:"x98-keyboard-visual",children:board}),
            !mapping&&d.jsxs("div",{className:"x98-keyboard-guide",children:[
                fn&&d.jsxs("div",{className:"x98-fn-guide",children:[
                    d.jsx("div",{className:"x98-section-nav x98-fn-toolbar",children:layer}),
                    d.jsx("p",{className:"x98-fn-scope",children:pt?
                        "O teclado compartilha a camada Fn entre slots. Em Perfis, a cópia do PC guarda os atalhos com o perfil.":
                        "The keyboard shares the Fn layer across slots. In Profiles, local copies keep the shortcuts with the profile."})
                ]}),
                d.jsx("ul",{className:"x98-keyboard-legend","aria-label":pt?"Legenda das teclas":"Key legend",
                    children:legends.map(([kind,label,mark])=>d.jsxs("li",{children:[
                        d.jsx("span",{className:"x98-legend-mark","data-kind":kind,"aria-hidden":true,children:mark}),label
                    ]},kind))})
            ]})
        ]});
}
function X98FnWorkspace({board,layer,mapping,overlays}){
    const pt=v.languageCode==="pt";
    return d.jsxs("main",{className:"x98-keyboard-workspace x98-fn-page",children:[
        d.jsx(X98KeyboardHeader,{fn:true}),
        d.jsx(X98KeyboardTabs,{fn:true}),
        d.jsx(X98KeyboardCanvas,{board,fn:true,layer}),
        d.jsxs("section",{className:"x98-keyboard-tools x98-fn-tools","aria-label":pt?"Mapeamento da camada Fn":"Fn layer mapping",children:[
            d.jsx(zQ,{children:d.jsx("div",{className:"x98-keyboard-tool-content",children:mapping})}),
            d.jsx(ProfileX98FnControls,{})
        ]}),
        overlays
    ]});
}
let x98LastKeyboardTab;
let x98FnComponent;
function loadX98Fn(){
    return import("./67e4ec02.js").then(module=>{
        x98FnComponent=module.Page_Fn设置页;
        return {default:x98FnComponent};
    });
}
function X98KeyboardWorkspace({pages,current,choose,board,overlays}){
    const pt=v.languageCode==="pt";
    const devicePage=current===vi.其他设置;
    h.useEffect(()=>{if(!devicePage)x98LastKeyboardTab=current},[current,devicePage]);
    h.useEffect(()=>{if(!x98FnComponent&&x98FnPageIndex>=0)void loadX98Fn().catch(()=>{})},[]);
    if(devicePage)return d.jsxs("main",{className:"x98-keyboard-workspace x98-page-surface x98-usb-workspace",children:[
        d.jsx(X98SectionHeader,{pt:"Conexão USB",en:"USB connection"}),
        d.jsxs("section",{className:"x98-keyboard-tools","aria-label":pt?"Configurações USB do teclado":"Keyboard USB settings",children:[
            d.jsx("p",{className:"x98-usb-scope",children:pt?
                "A taxa é global e vale para os quatro slots. A restauração de um perfil pode aplicar a taxa guardada na cópia.":
                "The rate applies to all four slots. A restored profile can apply the rate saved with its copy."}),
            d.jsx(zQ,{children:d.jsx("div",{className:"x98-keyboard-tool-content",children:pages[current]?.component})}),
            d.jsxs("div",{className:"x98-usb-actions",children:[
                d.jsx(ProfileX98Action,{disabled:!b.isDeviceConnected||window.x98Preview?.transport==="snapshot-only",onClick:()=>{
                    if(v.isInWirelessMode)v.isShowReadDeviceConfigPrompt=true;
                    else b.读取设备配置();
                },children:pt?"Ler configuração do teclado":"Read keyboard configuration"}),
                d.jsx(ProfileX98Action,{onClick:event=>openX98UsbDiagnostics(event.currentTarget),
                    children:pt?"Ver diagnóstico USB":"View USB diagnostics"})
            ]})
        ]}),
        overlays
    ]});
    const mapping=current===vi.自定义按键;
    const tools=d.jsx("section",{className:"x98-keyboard-tools","aria-label":pages[current]?.text,children:
        mapping?d.jsx("div",{className:"x98-keyboard-tool-content",children:pages[current]?.component}):
        d.jsx(zQ,{children:d.jsx("div",{className:"x98-keyboard-tool-content",children:pages[current]?.component},current)})});
    return d.jsxs("main",{className:"x98-keyboard-workspace x98-page-surface","data-keyboard-tab":current,children:[
        d.jsx(X98KeyboardHeader,{mapping}),
        d.jsx(X98KeyboardTabs,{pages,current,choose}),
        d.jsxs("div",{className:"x98-keyboard-editor","data-mapping":mapping,children:[
            d.jsxs("div",{className:"x98-keyboard-board-column",children:[
                d.jsx(X98KeyboardCanvas,{board,mapping,actuation:current===vi.磁轴设置}),
                mapping&&d.jsx(X98MappingSelection,{})
            ]}),
            tools
        ]}),
        overlays
    ]});
}
function X98ActuationPanels({items}){
    const [selected,select]=h.useState(0);
    const pt=v.languageCode==="pt";
    return d.jsxs("div",{className:"x98-actuation-panels",children:[
        d.jsx("nav",{className:"x98-section-nav","aria-label":pt?"Ajustes magnéticos":"Magnetic settings",
            children:items.map((item,index)=>d.jsx("button",{type:"button","aria-current":selected===index?"page":undefined,
                onClick:()=>{b.current磁轴设置SubpageIndex=index;select(index)},
                children:index===0?(pt?"Curso e Rapid Trigger":"Travel and Rapid Trigger"):(pt?"Tipo de switch":"Switch type")},index))}),
        d.jsx("div",{className:"x98-actuation-panel",children:items[selected]?.component},selected)
    ]});
}
function X98DisableKey({list,labels}){
    ze();
    const pt=v.languageCode==="pt",selected=b.当前选中按键_单键;
    const selectedName=b.keyCodeToDisplayText[selected]??selected;
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const alreadyDisabled=list.includes(selected);
    const canDisable=selected!=null&&!alreadyDisabled&&!b.系统按键.has(selected)&&b.isDeviceConnected&&!protectedMode;
    return d.jsxs("section",{className:"x98-disable-key",children:[
        d.jsxs("div",{className:"x98-disable-action",children:[
            d.jsx("h2",{children:pt?"Desativar tecla":"Disable key"}),
            d.jsx("p",{role:"status",children:selectedName?
                alreadyDisabled?selectedName+(pt?" já está desativada.":" is already disabled."):(pt?"Tecla selecionada · ":"Selected key · ")+selectedName:
                (pt?"Selecione uma tecla no teclado acima.":"Select a key on the keyboard above.")}),
            d.jsx("button",{type:"button",className:"x98-action primary",disabled:!canDisable,
                onClick:()=>{if(canDisable){b.禁用按键();b.reset_键盘状态_UI层()}},
                children:selectedName&&!alreadyDisabled?(pt?"Desativar ":"Disable ")+selectedName:(pt?"Desativar tecla":"Disable key")}),
            protectedMode&&d.jsx("small",{children:pt?"Gravação USB bloqueada na prévia.":"USB writes blocked in this preview."})
        ]}),
        d.jsxs("details",{className:"x98-disabled-keys",children:[
            d.jsx("summary",{children:(pt?"Teclas desativadas":"Disabled keys")+" · "+list.length}),
            list.length?d.jsx("div",{className:"x98-disabled-list",children:list.map(key=>d.jsx(X98KeyChoice,{
                keyCode:key,text:labels[key],isSelected:selected===key,onClick:()=>{
                    b.当前选中按键_单键=key;b.更新键盘_选中状态(key);b.改键_显示高亮=false;
                }
            },key))}):d.jsx("p",{children:pt?"Nenhuma tecla desativada.":"No disabled keys."})
        ]})
    ]});
}
const x98MappingGroups=[
    ["Básico","Basic",0],["Combinação","Combination",0],["Macro","Macro",1],["Mídia","Media",2],["Sistema","System",2]
];
function X98MappingSelection(){
    ze();
    const pt=v.languageCode==="pt",mode=b.按键选择方式;
    const multi=["多选","全选"].includes(mode),key=b.当前选中按键_单键;
    const label=multi?String(b.当前选中按键_多键.length):(b.keyCodeToDisplayText[key]??key??"—");
    const setMode=value=>{b.取消选择();b.按键选择方式=value};
    const control=(icon,text,props)=>d.jsxs("button",{type:"button",...props,children:[
        d.jsx(X98Glyph,{icon,size:15}),text
    ]});
    return d.jsxs("div",{className:"x98-mapping-selection",children:[
        d.jsx("span",{children:pt?"Seleção:":"Selection:"}),
        control("one",pt?"Individual":"Single",{"aria-pressed":!multi,onClick:()=>setMode("单选")}),
        control("multiple",pt?"Múltipla":"Multiple",{"aria-pressed":multi,onClick:()=>setMode("多选")}),
        control("selectAll",pt?"Selecionar tudo":"Select all",{onClick:()=>{b.按键选择方式="全选";b.selectAll()}}),
        control("clear",pt?"Limpar seleção":"Clear selection",{onClick:()=>{b.取消选择();if(mode==="全选")b.按键选择方式="多选"}}),
        d.jsxs("span",{className:"x98-mapping-selection-label",role:"status",children:[
            multi?(pt?"Teclas selecionadas: ":"Selected keys: "):(pt?"Tecla selecionada: ":"Selected key: "),d.jsx("strong",{children:label})
        ]})
    ]});
}
function X98MappingFunctions({media,onApplied,canEdit}){
    const strings=Fe(),pt=v.languageCode==="pt";
    const [choice,setChoice]=h.useState(null);
    const mediaKeys=new Set(["上一曲","下一曲","停止","播放暂停","静音","音量加","音量减","播放器","麦克风开关"]);
    const options=EB.filter(key=>mediaKeys.has(key)===media).map(key=>({label:strings[key]??key,key,type:"function"}));
    if(!media)options.push(...Object.entries(TB).map(([label,key])=>({label:strings[label]??label,key,type:"mouse"})));
    return d.jsxs("div",{className:"x98-mapping-function-picker",children:[
        d.jsx("div",{className:"x98-mapping-function-options",children:options.map(option=>
            d.jsx("button",{type:"button","aria-pressed":choice===option.key,onClick:()=>setChoice(option.key),
                children:option.label},option.type+option.key))}),
        d.jsx(ProfileX98Action,{disabled:choice==null||!canEdit,onClick:()=>{
            const option=options.find(item=>item.key===choice);
            if(!option||!canEdit)return;
            b.改键_选中的特殊按键=option.type==="function"?option.key:null;
            b.改键_选中的鼠标按键=option.type==="mouse"?option.key:null;
            b.设置改键(option.type==="function"?"功能键":"鼠标按键");
            onApplied();
        },children:pt?"Aplicar função":"Apply function"})
    ]});
}
function X98BasicRemapping({canEdit,source,onApplied}){
    const pt=v.languageCode==="pt", {multilingualKeyCodeCellText:keys}=px();
    const [target,setTarget]=h.useState("");
    const options={...keys.basic,...keys.extended};
    return d.jsxs("form",{className:"x98-basic-remapping",onSubmit:event=>{
        event.preventDefault();
        if(!canEdit||!target||target===source)return;
        b.改键_组合键列表_全局=[target];
        b.设置改键("组合键");
        onApplied();
    },children:[
        d.jsxs("label",{children:[pt?"Tecla de destino":"Destination key",
            d.jsxs("select",{required:true,value:target,onChange:event=>setTarget(event.currentTarget.value),children:[
                d.jsx("option",{value:"",children:pt?"Selecione uma tecla":"Choose a key"}),
                ...Object.entries(options).filter(([code])=>code!==source).map(([code,label])=>d.jsx("option",{value:code,children:label||code},code))
            ]})
        ]}),
        d.jsx("button",{className:"x98-action primary",type:"submit",disabled:!canEdit||!target,children:pt?"Aplicar mapeamento":"Apply mapping"})
    ]});
}
function X98MappingPanels({items,selected,choose}){
    ze();
    const pt=v.languageCode==="pt",key=b.当前选中按键_单键;
    const [group,setGroup]=h.useState(0),[explicit,setExplicit]=h.useState(false);
    const dialog=h.useRef(null),origin=h.useRef(null);
    const label=b.keyCodeToDisplayText[key]??key;
    const disabled=key!=null&&b.getIs禁用(key);
    const changed=key!=null&&b.getIs改键(key);
    const profile=v.getCurrentDevice()?.KB改键设置?.当前按键层;
    const code=key&&ue.htmlCodeMapHIDCode(key);
    const binding=code&&v.getCurrentDevice()?.KB改键设置?.所有改键信息
        ?.find(slot=>slot.profile===profile&&slot.sonProfile===v.getCurrentSonProfile()&&slot.isFn===false)
        ?.configs?.find(config=>config.original===code&&config.index===b.getKeyIndex(key));
    const assignment=disabled?(pt?"Desativada":"Disabled"):changed?
        (binding?.type==="ConfigMacro"?(pt?"Macro atribuída":"Assigned macro"):
            (pt?"Remapeada":"Remapped")):(pt?"Padrão":"Default")+(label?" ("+label+")":"");
    const individual=b.按键选择方式==="单选";
    const canEdit=individual&&key!=null&&!b.系统按键.has(key)&&b.isDeviceConnected&&window.x98Preview?.transport!=="snapshot-only";
    const groupName=x98MappingGroups[group][pt?0:1];
    function open(next,event){
        if(!individual||key==null||dialog.current.open)return;
        origin.current=event?.currentTarget??document.activeElement;
        const category=next===5?3:x98MappingGroups[next][2];
        if(next===1)b.改键_组合键列表_全局=[];
        choose(category);
        if(next!==5)setGroup(next);
        setExplicit(true);
        dialog.current.showModal();
    }
    h.useEffect(()=>{
        if(!x98OpenMacroMapping)return;
        x98OpenMacroMapping=false;
        choose(1);setGroup(2);
        if(key!=null&&!dialog.current.open){setExplicit(true);dialog.current.showModal()}
    },[choose,key]);
    h.useEffect(()=>{if((!individual||key==null)&&dialog.current?.open)dialog.current.close()},[individual,key]);
    return d.jsxs("div",{className:"x98-mapping-panels",children:[
        d.jsxs("header",{className:"x98-mapping-inspector",children:[
            d.jsx("h2",{children:pt?"Configuração da tecla":"Key configuration"}),
            d.jsxs("div",{className:"x98-mapping-key",children:[
                d.jsx("kbd",{children:label??"—"}),
                d.jsxs("div",{children:[d.jsx("span",{children:pt?"Função atribuída":"Assigned function"}),d.jsx("output",{className:"x98-mapping-assignment",children:assignment})]})
            ]})
        ]}),
        d.jsx("nav",{className:"x98-section-nav x98-mapping-categories","aria-label":pt?"Opções de mapeamento":"Mapping options",
            children:x98MappingGroups.map((item,index)=>d.jsx("button",{type:"button",disabled:!individual||key==null,
                "aria-current":group===index?"page":undefined,"aria-haspopup":"dialog","data-mapping-option":index,
                onClick:event=>open(index,event),children:item[pt?0:1]},index))}),
        !individual&&d.jsx("p",{className:"x98-mapping-scope",children:pt?
            "Para alterar uma atribuição, volte à seleção Individual e escolha uma tecla.":
            "To change an assignment, return to Single selection and choose a key."}),
        individual&&key==null&&group===2&&d.jsx("p",{className:"x98-mapping-scope",children:pt?
            "Selecione uma tecla e abra Macro para atribuir uma sequência.":
            "Select a key and open Macro to assign a sequence."}),
        d.jsxs("div",{className:"x98-mapping-disable",children:[
            d.jsx("span",{children:pt?"Desativar tecla":"Disable key"}),
            d.jsx("button",{type:"button",className:"x98-mapping-toggle",role:"switch","aria-checked":disabled,
                "aria-label":pt?"Desativar tecla":"Disable key",disabled:!canEdit,onClick:event=>{
                    if(disabled){if(v.isResetButtonEnabled())b.恢复按键_键盘设置页()}
                    else open(5,event);
                }})
        ]}),
        d.jsx("div",{className:"x98-mapping-restore",children:d.jsx(X98ResetKeyAction,{})}),
        d.jsxs("dialog",{ref:dialog,className:"x98-lab-dialog x98-mapping-dialog","aria-labelledby":"x98-mapping-dialog-title",onClose:()=>{
            setExplicit(false);origin.current?.focus?.();
        },children:[
            d.jsxs("header",{children:[
                d.jsx("h2",{id:"x98-mapping-dialog-title",children:selected===3?(pt?"Desativar tecla":"Disable key"):groupName}),
                d.jsx("button",{type:"button",autoFocus:true,onClick:()=>dialog.current.close(),children:pt?"Fechar":"Close"})
            ]}),
            explicit&&d.jsxs("div",{className:"x98-mapping-content",children:[
                d.jsx("p",{className:"x98-mapping-source",children:(pt?"Tecla selecionada: ":"Selected key: ")+label}),
                selected===1&&x98MacroPageIndex>=0&&d.jsx(ProfileX98Action,{onClick:()=>{dialog.current.close();openX98MacroPage()},children:pt?"Gerenciar macros":"Manage macros"}),
                selected===2?d.jsx(X98MappingFunctions,{media:group===3,canEdit,onApplied:()=>dialog.current.close()},group):
                    selected===0&&group===0?d.jsx(X98BasicRemapping,{source:key,canEdit,onApplied:()=>dialog.current.close()},key):
                    d.jsx(_9,{children:items[selected]?.component},selected)
            ]})
        ]})
    ]});
}
function X98AdvancedPanels({items,selected,choose}){
    const pt=v.languageCode==="pt",hasKey=b.当前选中按键_单键!=null;
    const show=hasKey||items[selected]?.abbreviation==="Snap Key";
    const labels=["DKS","Mod Tap",pt?"Alternância":"Toggle","Snap Key"];
    const help=pt?["Atribua ações a diferentes profundidades da mesma tecla.","Configure uma ação para toque e outra para manter pressionado.",
        "Use a tecla para ligar ou desligar uma ação contínua.","Defina qual tecla prevalece quando as duas são pressionadas."]:
        ["Bind actions to different travel depths.","Set separate tap and hold actions.","Use the key to toggle a continuous action.",
        "Choose which key takes priority when both are pressed."];
    return d.jsxs("div",{className:"x98-mapping-panels",children:[
        d.jsx("nav",{className:"x98-section-nav","aria-label":pt?"Funções avançadas":"Advanced functions",
            children:items.map((item,index)=>!item.disabled&&d.jsx("button",{type:"button",
                "aria-current":selected===index?"page":undefined,"data-x98-tip":help[index],"aria-description":help[index],
                onClick:()=>choose(index),children:labels[index]??item.text},index))}),
        d.jsx("div",{className:"x98-advanced-content",hidden:!show,children:items[selected]?.component},selected),
        !show&&d.jsx("p",{className:"x98-travel-empty",children:[help[selected],pt?" Selecione uma tecla para configurar.":" Select a key to configure."]})
    ]});
}
function X98AdvancedEditor({title,description,activeLabel,keys,onPick,onApply,canApply=keys.length>0,children}){
    const pt=v.languageCode==="pt",{multilingualKeyCodeCellText:catalog}=px();
    const [search,setSearch]=h.useState(""),[showAll,setShowAll]=h.useState(false);
    const [recent,setRecent]=h.useState([]),[staged,setStaged]=h.useState(null);
    const chosen=staged??keys;
    const dialog=h.useRef(null),trigger=h.useRef(null),searchInput=h.useRef(null),titleId=h.useId();
    const filter=search.trim().toLocaleLowerCase();
    const catalogEntries=Object.entries(catalog.all);
    const shortlist=new Set([...chosen,...recent,...catalogEntries.slice(0,12).map(([code])=>code)]);
    const options=filter?catalogEntries.filter(([code,name])=>[code,name].some(value=>String(value).toLocaleLowerCase().includes(filter))):
        showAll?catalogEntries:catalogEntries.filter(([code])=>shortlist.has(code));
    const pick=code=>{
        if(!chosen.includes(code))setRecent(current=>[code,...current.filter(key=>key!==code)].slice(0,6));
        setStaged(chosen.includes(code)?chosen.filter(key=>key!==code):[...chosen,code].slice(0,3));
    };
    const done=()=>{
        for(const key of keys)if(!chosen.includes(key))onPick(key);
        for(const key of chosen)if(!keys.includes(key))onPick(key);
        dialog.current.close();
    };
    const openPicker=event=>{
        const button=event.target.closest?.(".x98-advanced-combo");
        if(!button||dialog.current.open)return;
        trigger.current=button;
        setSearch("");
        setShowAll(false);
        setStaged(null);
        dialog.current.showModal();
        requestAnimationFrame(()=>{if(dialog.current?.open)searchInput.current?.focus({preventScroll:true})});
    };
    const source=b.当前选中按键_单键;
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const locked=protectedMode||!b.isDeviceConnected||!v.getCurrentDevice()?.isOnline;
    const sourceName=b.keyCodeToDisplayText[source]??source;
    const handleKeys=event=>{
        if(!event.target.closest?.(".x98-advanced-combo")||event.repeat||
            ["Tab","Enter","Space","Escape"].includes(event.code))return;
        const key=event.code==="Backspace"?keys.at(-1):event.code;
        if(!key||!Object.hasOwn(catalog.all,key))return;
        event.preventDefault();
        if(keys.includes(key)||keys.length<3)onPick(key);
    };
    return d.jsxs("section",{className:"x98-advanced-editor","aria-label":title,onKeyDown:handleKeys,onClick:openPicker,children:[
        d.jsxs("header",{className:"x98-advanced-header",children:[
            d.jsxs("div",{children:[
                d.jsxs("div",{className:"x98-advanced-title",children:[
                    d.jsx("h2",{children:title}),
                    d.jsxs("span",{className:"x98-advanced-source",children:[pt?"Tecla":"Key",d.jsx("kbd",{children:sourceName})]})
                ]}),
                d.jsx("p",{children:description})
            ]}),
            d.jsxs("div",{className:"x98-advanced-submit",children:[
                protectedMode&&d.jsx("small",{children:pt?"USB bloqueado":"USB blocked"}),
                d.jsx("button",{type:"button",className:"x98-action primary",disabled:locked||!canApply||!source,
                    onClick:()=>{if(!locked&&canApply&&source)onApply()},children:pt?"Aplicar à tecla":"Apply to key"})
            ]})
        ]}),
        d.jsx("div",{className:"x98-advanced-settings",children}),
        d.jsxs("dialog",{className:"x98-lab-dialog x98-output-dialog",ref:dialog,"aria-labelledby":titleId,
            onClose:()=>trigger.current?.focus({preventScroll:true}),children:[
                d.jsxs("div",{className:"x98-lab-dialog-head",children:[
                    d.jsx("h3",{id:titleId,children:(pt?"Teclas de saída · ":"Output keys · ")+activeLabel}),
                    d.jsx("button",{type:"button",className:"x98-action",onClick:done,
                        children:pt?"Concluir seleção":"Done selecting"}),
                    d.jsx("button",{type:"button",className:"x98-action",onClick:()=>dialog.current.close(),children:pt?"Cancelar":"Cancel"})
                ]}),
                d.jsx("p",{role:"status",children:chosen.length+" / 3"}),
                chosen.length>0&&d.jsx("div",{className:"x98-output-selected",children:chosen.map(code=>d.jsx("button",{
                    type:"button",className:"x98-action",onClick:()=>pick(code),
                    "aria-label":(pt?"Remover ":"Remove ")+(b.keyCodeToDisplayText[code]??code),
                    children:(b.keyCodeToDisplayText[code]??code)+" ×"},code))}),
                d.jsx("input",{type:"search",ref:searchInput,autoFocus:true,value:search,onChange:event=>setSearch(event.target.value),
                    "aria-label":pt?"Buscar tecla de saída":"Search output keys",placeholder:pt?"Buscar tecla…":"Search keys…"}),
                d.jsx("div",{className:"x98-advanced-keylist",role:"group","aria-label":pt?"Teclas disponíveis":"Available keys",
                    children:options.length?options.map(([code,name])=>d.jsx("button",{type:"button",className:"x98-action",
                        disabled:!chosen.includes(code)&&chosen.length>=3,"aria-label":String(name).replace(/\s+/g," ")+" · "+code,
                        "aria-pressed":chosen.includes(code),onClick:()=>pick(code),children:String(name).replace(/\s+/g," ")},code)):
                        d.jsx("p",{role:"status",children:pt?"Nenhuma tecla encontrada.":"No keys found."})}),
                !filter&&!showAll&&d.jsx("button",{type:"button",className:"x98-action",onClick:()=>setShowAll(true),
                    children:pt?"Ver todas as teclas":"See all keys"})
        ]})
    ]});
}
function X98AdvancedCombo({label,keys,active,onFocus}){
    const pt=v.languageCode==="pt";
    const value=keys.map(key=>b.keyCodeToDisplayText[key]??key).join(" + ");
    return d.jsxs("button",{type:"button",className:"x98-action x98-advanced-combo","aria-pressed":active,"aria-haspopup":"dialog",
        onFocus,onClick:onFocus,children:[d.jsx("span",{children:label}),d.jsx("strong",{children:value||(pt?"Escolher teclas":"Choose keys")})]});
}
function X98ModTapEditor({onConfirm}){
    ze();
    const pt=v.languageCode==="pt",source=b.当前选中按键_单键;
    const [active,setActive]=h.useState("tap");
    const [draft,setDraft]=h.useState({hold:[],tap:[],time:200});
    const state=b.state_高级键_按住单击;
    h.useEffect(()=>{
        b.同步到界面_高级键_按住单击();
        setDraft({hold:[...state.按住组合键],tap:[...state.单击组合键],time:state.按键时间});
        setActive("tap");
    },[source]);
    const fields=pt?{tap:"Toque",hold:"Segurar"}:{tap:"Tap",hold:"Hold"};
    const remember=code=>setDraft(current=>{
        const keys=current[active];
        return {...current,[active]:keys.includes(code)?keys.filter(key=>key!==code):[...keys,code].slice(0,3)};
    });
    return d.jsxs(X98AdvancedEditor,{title:"Mod Tap",
        description:pt?"Atribua ações diferentes para tocar e segurar a mesma tecla.":"Assign different actions to tapping and holding the same key.",
        activeLabel:fields[active],keys:draft[active],onPick:remember,onApply:()=>onConfirm(draft),
        canApply:draft.hold.length>0||draft.tap.length>0,children:[
            d.jsx("div",{className:"x98-advanced-fields",children:Object.entries(fields).map(([mode,label])=>
                d.jsx(X98AdvancedCombo,{label,keys:draft[mode],active:mode===active,onFocus:()=>setActive(mode)},mode))}),
            d.jsxs("label",{className:"x98-advanced-range",children:[
                d.jsxs("span",{children:[pt?"Tempo para segurar":"Hold threshold",d.jsx("output",{children:draft.time+" ms"})]}),
                d.jsx("input",{type:"range",min:state.按键时间最小值,max:state.按键时间最大值,step:state.按键时间步进,
                    value:draft.time,"aria-label":pt?"Tempo para segurar":"Hold threshold","aria-valuetext":draft.time+" ms",onChange:event=>setDraft({...draft,time:event.target.valueAsNumber})})
            ]})
        ]});
}
function X98ToggleEditor({onConfirm}){
    ze();
    const pt=v.languageCode==="pt",source=b.当前选中按键_单键;
    const state=b.state_高级键_切换开关;
    h.useEffect(()=>{b.同步到界面_高级键_切换开关()},[source]);
    return d.jsxs(X98AdvancedEditor,{title:pt?"Alternância":"Toggle",
        description:pt?"Toque para ligar ou desligar a ação. Se segurar a tecla, ela funciona normalmente.":"Tap to turn the action on or off. Hold the key for normal operation.",
        activeLabel:pt?"Combinação de saída":"Output combination",keys:state.组合键,
        onPick:b.handleClick_高级键_切换开关_组合键,onApply:onConfirm,children:[
            d.jsxs("div",{className:"x98-advanced-toggle",children:[
                d.jsx("span",{children:pt?"Comportamento":"Behavior"}),
                d.jsx("div",{className:"x98-advanced-fields",children:[["长按",pt?"Manter pressionado":"Hold"],["连点",pt?"Disparo rápido":"Rapid fire"]].map(([type,label])=>
                    d.jsx(X98TravelAction,{text:label,isCurrent:type===state.类型,onClick:()=>{state.类型=type}},type))})
            ]}),
            d.jsx(X98AdvancedCombo,{label:pt?"Combinação de saída":"Output combination",keys:state.组合键,active:true})
        ]});
}
function X98DksEditor({onConfirm}){
    ze();
    const pt=v.languageCode==="pt",state=b.state_高级键_动态键程;
    const row=state.currentRow;
    const pointLabels=pt?["Início","Fundo na descida","Fundo na subida","Retorno"]:["Start","Bottom on press","Bottom on release","Return"];
    const rowLabel=index=>(pt?"Ação ":"Action ")+(index+1);
    const selected=b.comboKeysAtRow(row);
    return d.jsxs(X98AdvancedEditor,{title:"DKS",
        description:pt?"Atribua ações a pontos diferentes do curso da tecla.":"Assign actions to different points in a key’s travel.",
        activeLabel:rowLabel(row),keys:selected,onPick:b.handleClick_组合键_动态行程,onApply:onConfirm,
        canApply:state.array_组合键.some(keys=>keys.length>0),children:[
            d.jsxs("label",{className:"x98-advanced-range",children:[
                d.jsxs("span",{children:[pt?"Ponto de início e retorno":"Start and return point",
                    d.jsx("output",{children:new Intl.NumberFormat(pt?"pt-BR":"en",{minimumFractionDigits:2,maximumFractionDigits:2}).format(state.触发行程)+" mm"})]}),
                d.jsx("input",{type:"range",min:state.触发行程最小值,max:state.触发行程最大值,step:.01,value:state.触发行程,
                    "aria-label":pt?"Ponto de início e retorno":"Start and return point","aria-valuetext":state.触发行程.toFixed(2)+" mm",
                    onChange:event=>{state.触发行程=event.target.valueAsNumber}})
            ]}),
            d.jsxs("div",{className:"x98-dks-matrix",children:[
                d.jsxs("div",{className:"x98-dks-row x98-dks-points",children:[d.jsx("span",{children:pt?"Ações":"Actions"}),
                    d.jsx("div",{children:pointLabels.map((label,index)=>d.jsxs("span",{children:[index<2?"↓ ":"↑ ",label]},label))})]}),
                state.array_动态行程.map((track,index)=>d.jsxs("div",{className:"x98-dks-row",children:[
                    d.jsx(X98AdvancedCombo,{label:rowLabel(index),keys:b.comboKeysAtRow(index),active:index===row,onFocus:()=>{state.currentRow=index}}),
                    d.jsx(z9,{triggerMode:track,pointLabels,setTriggerMode:value=>{state.array_动态行程[index]=value}})
                ]},index))
            ]})
        ]});
}
function X98SnapKeyEditor(){
    ze();
    const pt=v.languageCode==="pt",{multilingualKeyCodeDisplayText:labels}=Ja();
    const [pair,setPair]=h.useState([null,null]);
    const [active,setActive]=h.useState(0);
    const [error,setError]=h.useState("");
    const root=h.useRef(null),fields=h.useRef([]);
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const online=b.isDeviceConnected&&v.getCurrentDevice()?.isOnline;
    const keyLabel=key=>labels[key]??b.keyCodeToDisplayText?.[key]??key;
    const conflict=key=>key&&v.getIsSnapKey(key);
    const conflictMessage=key=>pt?`${keyLabel(key)} já faz parte de outro par. Restaure essa tecla antes de alterar a combinação.`:
        `${keyLabel(key)} already belongs to a pair. Reset that key before changing the combination.`;
    const existing=pair.find(conflict),complete=pair.every(Boolean);
    h.useEffect(()=>{
        b.initialize_高级键_SnapKey();
        return ()=>{b.reset_高级键_SnapKey();v.isHighlightKeyCells=false};
    },[]);
    const assign=(index,key,moveFocus=false)=>{
        if(!Object.hasOwn(b.keyboardState.keys,key)||key==="Fn"||key==="r_Fn"){
            setError(pt?"Escolha uma tecla disponível no desenho do teclado.":"Choose an available key on the keyboard.");
            return;
        }
        if(pair[1-index]===key){
            setError(pt?"Escolha duas teclas diferentes.":"Choose two different keys.");
            return;
        }
        if(conflict(key)){setError(conflictMessage(key));return}
        setPair(pair.map((value,slot)=>slot===index?key:value));
        setError("");
        if(index===0&&!pair[1]){
            setActive(1);
            if(moveFocus)fields.current[1]?.focus({preventScroll:true});
        }
    };
    h.useEffect(()=>{
        const workspace=root.current?.closest(".x98-keyboard-workspace");
        if(!workspace)return;
        const pick=event=>{
            if(event.type==="keydown"&&(event.repeat||!["Enter"," "].includes(event.key)))return;
            const element=event.target.closest?.("[data-x98-key-target],[data-x98-key-navigation]");
            if(!element?.closest(".x98-keyboard-visual"))return;
            assign(active,element.dataset.x98KeyTarget??element.id.slice(1));
        };
        workspace.addEventListener("click",pick);
        workspace.addEventListener("keydown",pick);
        return ()=>{workspace.removeEventListener("click",pick);workspace.removeEventListener("keydown",pick)};
    },[active,pair,pt,labels]);
    h.useEffect(()=>{
        const workspace=root.current?.closest(".x98-keyboard-workspace");
        const marked=pair.flatMap((code,index)=>{
            if(!code)return [];
            const key=workspace?.querySelector(`.x98-keyboard-visual g[id="#${CSS.escape(code)}"]`);
            if(!key)return [];
            key.dataset.x98SnapMember=String(index+1);
            return [key];
        });
        return ()=>marked.forEach(key=>delete key.dataset.x98SnapMember);
    },[pair]);
    const apply=()=>{
        if(protectedMode||!online||!complete||existing||conflict(pair[0])||conflict(pair[1]))return;
        Object.assign(b.state_高级键_SnapKey,{按键1:pair[0],按键2:pair[1]});
        if(!b.同步到设备_高级键_SnapKey())return;
        b.reset_键盘状态_UI层();
        setPair([null,null]);
        setActive(0);
        setError("");
    };
    return d.jsxs("section",{className:"x98-snap-editor",ref:root,"aria-label":"Snap Key",children:[
        d.jsxs("header",{children:[
            d.jsx("h2",{children:pt?"Par de teclas":"Key pair"}),
            d.jsx("p",{children:pt?"Ao segurar as duas teclas, vale a que você pressionou por último.":"When you hold both keys, the last key you pressed takes priority."})
        ]}),
        d.jsx("div",{className:"x98-snap-pair",children:pair.map((key,index)=>{
            const label=(pt?"Tecla ":"Key ")+(index+1);
            const value=key?keyLabel(key):pt?"Escolher tecla":"Choose a key";
            return d.jsxs("button",{type:"button",className:"x98-action x98-snap-key","aria-pressed":active===index,
                "aria-label":label+" · "+value,ref:button=>{fields.current[index]=button},
                onFocus:()=>setActive(index),onClick:()=>{setActive(index);setError("")},
                onKeyDown:event=>{
                    if(event.repeat||event.altKey||event.ctrlKey||event.metaKey||["Tab","Escape","Enter","Space"].includes(event.code))return;
                    if(event.code==="Backspace"||Object.hasOwn(b.keyboardState.keys,event.code)){
                        event.preventDefault();
                        assign(index,event.code,true);
                    }
                },
                children:[d.jsx("span",{children:label}),d.jsx("strong",{children:value}),
                    d.jsx(X98Glyph,{size:17,path:"M3 5h18v14H3zM7 9h.01M11 9h.01M15 9h.01M17 13H7"})]},index);
        })}),
        d.jsxs("footer",{children:[
            d.jsx("p",{className:"x98-snap-status","aria-live":"polite","data-error":Boolean(error||existing),
                children:error||(existing?conflictMessage(existing):complete?
                    (protectedMode?(pt?"Par pronto. USB bloqueado nesta prévia.":"Pair ready. USB is blocked in this preview."):
                        !online?(pt?"Conecte o teclado para aplicar o par.":"Connect the keyboard to apply the pair."):
                            (pt?"Par pronto para aplicar.":"Pair ready to apply.")):
                    (pt?"Clique no teclado acima ou pressione uma tecla com o campo em foco.":"Click the keys above or press a key while a field is focused."))}),
            d.jsx("button",{type:"button",className:"x98-action primary",disabled:protectedMode||!online||!complete||Boolean(existing),
                onClick:apply,children:pt?"Aplicar par":"Apply pair"})
        ]})
    ]});
}
function X98CourseTrace({depth,range,point,displayKey,source,pt,format}){
    const [samples,setSamples]=h.useState([]);
    h.useEffect(()=>setSamples([]),[displayKey,source]);
    h.useEffect(()=>{
        if(!displayKey||depth===null)return;
        const now=performance.now();
        setSamples(previous=>{
            const last=previous.at(-1);
            if(last?.depth===depth)return previous;
            if(!last&&depth===0)return previous;
            const recent=previous.filter(sample=>sample.time>=now-4000);
            if(!recent.length)recent.push({time:now-35,depth:0});
            else if(now-last.time>60)recent.push({time:now-30,depth:last.depth});
            return [...recent,{time:now,depth}].slice(-248);
        });
    },[depth,displayKey,source]);
    const first=samples[0]?.time??0,end=samples.at(-1)?.time??0;
    const start=Math.max(first,end-4000), span=Math.max(750,end-start);
    const y=value=>80-74*Math.min(1,Math.max(0,value/range));
    const line=samples.map(({time,depth})=>((time-start)/span*600).toFixed(2)+","+y(depth).toFixed(2)).join(" ");
    const peak=Math.max(0,...samples.map(sample=>sample.depth));
    const showPoint=Number.isFinite(point);
    return d.jsxs("section",{className:"x98-test-trace","aria-labelledby":"x98-trace-title",children:[
        d.jsxs("div",{className:"x98-bench-heading",children:[
            d.jsx("h2",{id:"x98-trace-title",children:pt?"Traçado do curso":"Travel trace"}),
            samples.length>0&&d.jsx("span",{className:"x98-source-state",children:(pt?"Pico ":"Peak ")+format(peak)})
        ]}),
        d.jsxs("div",{className:"x98-trace-plot",children:[
            d.jsxs("div",{className:"x98-trace-scale","aria-hidden":true,children:[
                d.jsx("span",{children:format(range)}),d.jsx("span",{children:format(0)})
            ]}),
            d.jsxs("div",{className:"x98-trace-field",children:[
                d.jsxs("svg",{viewBox:"0 0 600 86",preserveAspectRatio:"none","aria-hidden":true,children:[
                    [6,43,80].map(offset=>d.jsx("line",{x1:0,y1:offset,x2:600,y2:offset,className:"x98-trace-grid",vectorEffect:"non-scaling-stroke"},offset)),
                    showPoint&&d.jsx("line",{x1:0,y1:y(point),x2:600,y2:y(point),className:"x98-trace-point",vectorEffect:"non-scaling-stroke"}),
                    samples.length>0&&d.jsx("polyline",{points:line,className:"x98-trace-line",vectorEffect:"non-scaling-stroke"})
                ]}),
                !samples.length&&d.jsx("p",{children:source==="keys"?
                    (pt?"O traçado aparece com a leitura do sensor":"The trace appears when the sensor is reading"):
                    (pt?"Pressione uma tecla para ver o movimento":"Press a key to see its travel")})
            ]})
        ]}),
        d.jsxs("div",{className:"x98-trace-legend",children:[
            d.jsx("span",{children:source==="sensor"?(pt?"Curso medido":"Measured travel"):
                source==="replay"?(pt?"Amostra de teste":"Test sample"):(pt?"Curso do sensor":"Sensor travel")}),
            showPoint&&d.jsx("span",{children:pt?"Ponto de acionamento":"Actuation point"})
        ]})
    ]});
}
function X98NativeCourseInput({device,slot,perKey,onReading,onStop}){
    ze(true);
    const hasReading=h.useRef(false);
    const active=device===v.getCurrentDevice()&&device.isOnline&&device.KB改键设置.当前按键层===slot;
    const depth=active?b.state_模拟测试.模拟测试数值:null;
    h.useEffect(()=>{
        if(!active){onStop();return}
        const session=v.state_模拟测试;
        const state=device.磁轴;
        const ownsStream=!session.模拟测试_已开启;
        if(ownsStream)session.模拟测试_已开启=true;
        const visibility=()=>{if(document.hidden)onStop()};
        document.addEventListener("visibilitychange",visibility);
        return ()=>{
            document.removeEventListener("visibilitychange",visibility);
            if(!ownsStream)return;
            if(device===v.getCurrentDevice())session.模拟测试_已开启=false;
            else{state.模拟测试_是否开始=false;state.模拟测试数值=0}
        };
    },[active,device,onStop]);
    h.useEffect(()=>{
        if(perKey||!Number.isFinite(depth)||depth<0||depth>10)return;
        if(depth>0)hasReading.current=true;
        if(hasReading.current)onReading(depth);
    },[depth,onReading,perKey]);
    h.useEffect(()=>{
        if(!active||!perKey)return;
        let tracker;
        const time=()=>performance.now();
        const send=frame=>window.dispatchEvent(new CustomEvent("x98-passive-key-travel",{detail:frame}));
        const isCurrent=()=>!document.hidden&&document.hasFocus()&&device.isOnline&&device===v.getCurrentDevice()&&
            device.KB改键设置.当前按键层===slot;
        const accept=(position,mm)=>{
            if(!isCurrent())return;
            if(!tracker){
                const positions=x98TravelMaps.get(device);
                const magneticKeys=device.磁轴.所有按键;
                if(!positions||!Array.isArray(magneticKeys)||!magneticKeys.length)return;
                const points=new Map(magneticKeys.map(item=>[item.按键,x98TestActuation(item.行程设置)?.mm]));
                tracker=x98NativeCourseFrames(positions,points,slot);
            }
            tracker.accept(position,mm,time());
        };
        x98NativeTravelListeners.set(device,accept);
        const timer=setInterval(()=>{
            if(!isCurrent()||!tracker)return;
            const frame=tracker.flush(time());
            if(frame)send(frame);
        },16);
        return ()=>{
            clearInterval(timer);
            if(x98NativeTravelListeners.get(device)===accept)x98NativeTravelListeners.delete(device);
            send(null);
        };
    },[active,device,slot,perKey]);
    return null;
}
const x98WindowsTestScript="__X98_WINDOWS_TEST_KEYS__";
let x98WindowsTestKeys;
function x98SetTestWindowsCapture(active){
    if(typeof window.require!=="function")return;
    const req=window.require,process=req("process");
    if(process.platform!=="win32")return;
    if(!x98WindowsTestKeys&&active){
        try{
            const electron=req("electron"),{Buffer}=req("buffer");
            const bytes=(electron.remote??req("@electron/remote")).getCurrentWindow().getNativeWindowHandle();
            const handle=bytes.length===8?bytes.readBigUInt64LE():BigInt(bytes.readUInt32LE());
            if(handle===0n)return;
            const exe=req("path").join(process.env.SystemRoot,"System32","WindowsPowerShell","v1.0","powershell.exe");
            const script=Buffer.from(x98WindowsTestScript,"base64").toString("utf16le")+
                "\n[X98TestWindowsKeys]::Run("+handle.toString()+")";
            const child=req("child_process").spawn(exe,["-NoLogo","-NoProfile","-NonInteractive","-STA","-EncodedCommand",
                Buffer.from(script,"utf16le").toString("base64")],{windowsHide:true,stdio:["pipe","pipe","ignore"]});
            child.stdin.on("error",()=>{});
            const release=()=>{if(x98WindowsTestKeys===child)x98WindowsTestKeys=undefined};
            child.on("close",release);
            child.on("error",release);
            req("readline").createInterface({input:child.stdout}).on("line",line=>{
                const input=/^(MetaLeft|MetaRight) (down|up)$/.exec(line);
                if(input)window.dispatchEvent(new CustomEvent("x98-test-windows-key",{detail:{key:input[1],down:input[2]==="down"}}));
            });
            window.addEventListener("pagehide",()=>child.stdin.destroy(),{once:true});
            x98WindowsTestKeys=child;
        }catch{return}
    }
    x98WindowsTestKeys?.stdin.write(active?"1\n":"0\n");
}
const x98QuickCombinations=[
    {id:"movement",pt:"Movimento",en:"Movement",keys:["KeyW","KeyA","KeyS","KeyD"]},
    {id:"sprint",pt:"Corrida e salto",en:"Sprint and jump",keys:["ShiftLeft","KeyW","Space"]},
    {id:"arrows",pt:"Direcionais",en:"Arrow keys",keys:["ArrowUp","ArrowLeft","ArrowDown","ArrowRight"]}
];
const x98CalibrationSessions=new WeakMap();
function x98CanCalibrate(device){
    return window.x98Preview?.transport!=="snapshot-only"&&Number(device?.deviceType?.id)===2964&&
        device.deviceType.connect==="usb"&&device.isOnline&&Boolean(device.磁轴)&&!device.deviceType.other?.noMagneticSwitch;
}
function x98CalibrationFrame(entries,previous,physicalKeys){
    const motion=new Map(),completed=new Set(previous.completed);
    let latest=previous.latest,change=0,readings=previous.readings;
    for(const item of entries){
        const code=ue.hidCodeMapHtmlCode(item.original,item.index||undefined);
        const value=item.行程值;
        if(!physicalKeys.has(code)||!Number.isInteger(value)||value<0||value>1200)continue;
        // The OEM marks a key complete at 300 units on X98 HE V502.
        const fraction=Math.min(1,value/300);
        if(fraction>0)motion.set(code,{fraction,keycap:fraction*3.3});
        if(fraction===1)completed.add(code);
        const prior=readings.get(code);
        // An omitted entry can clear the animation, but only an explicit zero confirms rest.
        if((value>0||prior)&&value!==prior?.last){
            if(readings===previous.readings)readings=new Map(readings);
            readings.set(code,{peak:Math.max(value,prior?.peak??0),last:value});
        }
        const delta=Math.abs(fraction-(previous.motion.get(code)?.fraction??0));
        if(delta>change){latest=code;change=delta}
    }
    return {motion,completed,latest,readings,total:physicalKeys.size};
}
function x98CalibrationResult({frame,physicalKeys,startedAt,endedAt}){
    const short=[],withoutRest=[],unseen=[];
    let rested=0;
    for(const code of physicalKeys){
        const reading=frame.readings.get(code);
        if(!reading)unseen.push(code);
        else if(!frame.completed.has(code))short.push({code,percent:Math.floor(reading.peak/3)});
        else if(reading.last===0)rested++;
        else withoutRest.push(code);
    }
    const seconds=Number.isFinite(startedAt)&&Number.isFinite(endedAt)?
        Math.max(0,Math.round((endedAt-startedAt)/1000)):null;
    return {total:physicalKeys.size,completed:frame.completed.size,rested,short,withoutRest,unseen,seconds};
}
function startX98Calibration(device,physicalKeys){
    if(!physicalKeys?.size||!x98CanCalibrate(device)||x98CalibrationSessions.has(device)||device.磁轴.磁轴按键校准页面是否开启)return;
    const session={device,physicalKeys,phase:"starting",stop:false,
        frame:{motion:new Map(),completed:new Set(),latest:"",readings:new Map(),total:physicalKeys.size}};
    x98CalibrationSessions.set(device,session);
    return session;
}
async function processX98Calibration(driver){
    const device=driver.dj,session=x98CalibrationSessions.get(device);
    if(!session||session.working)return;
    if(!x98CanCalibrate(device)){
        session.phase="interrupted";
        x98CalibrationSessions.delete(device);
        return;
    }
    if(session.phase==="blocked")return;
    if(device!==v.getCurrentDevice())session.stop=true;
    if(session.phase==="starting"&&!session.stop&&(driver.prev模拟测试开关||device.磁轴.模拟测试_是否开始))return;
    session.working=true;
    try{
        if(session.phase==="starting"&&!session.stop){
            await Me.stopLight(device.deviceType);
            session.lightStopped=true;
            if(!session.stop&&x98CanCalibrate(device)&&device===v.getCurrentDevice()){
                session.started=true;
                session.startedAt=performance.now();
                await driver.dev.setJiaoZhunKaiGuan(true,entries=>{
                    if(!session.stop&&Array.isArray(entries)&&entries.length){
                        session.frame=x98CalibrationFrame(entries,session.frame,session.physicalKeys);
                    }
                });
                session.phase="running";
            }
        }
        if(!session.stop&&session.phase==="running")return;
        session.phase="finishing";
        if(session.started&&device.isOnline)await driver.dev.setJiaoZhunKaiGuan(false);
        session.ended=true;
        session.endedAt=performance.now();
        if(session.lightStopped&&device.isOnline)await Me.startLight(device.light.lightType,0,device.deviceType);
        session.phase=session.started&&device.isOnline?"done":"interrupted";
        x98CalibrationSessions.delete(device);
    }catch{
        // Keep telemetry off if the OEM did not reliably exit calibration.
        session.phase=session.started&&!session.ended?"blocked":"interrupted";
        if(session.phase!=="blocked")x98CalibrationSessions.delete(device);
    }finally{session.working=false}
}
function ProfileX98QuickTest(){
    const pt=v.languageCode==="pt";
    const [section,setSection]=h.useState(()=>x98QuickTestEntry);
    h.useLayoutEffect(()=>{
        const open=({detail})=>setSection(detail);
        window.addEventListener("x98-quick-test-section",open);
        return()=>window.removeEventListener("x98-quick-test-section",open);
    },[]);
    const calibration=section==="calibration";
    return d.jsxs("main",{className:"x98-test-page x98-rt-lab x98-workbench x98-live-test","data-test-section":section,children:[
        d.jsx("header",{className:"x98-workbench-head",children:
            d.jsx("h1",{children:calibration?(pt?"Calibração":"Calibration"):(pt?"Teste rápido":"Quick test")})
        }),
        calibration?d.jsx(ProfileX98Calibration,{}):d.jsx(ProfileX98TestKeys,{})
    ]});
}
function X98CalibrationResult({session,pt}){
    const {total,completed,rested,short,withoutRest,unseen,seconds}=x98CalibrationResult(session);
    const flagged=short.length+withoutRest.length+unseen.length;
    const name=code=>b.keyCodeToDisplayText?.[code]||code.replace(/^(Key|Digit)/,"");
    const duration=seconds===null?"—":seconds<60?seconds+" s":
        Math.floor(seconds/60)+" min "+String(seconds%60).padStart(2,"0")+" s";
    const groups=[
        [pt?"Curso abaixo do esperado":"Below full travel",short.map(({code,percent})=>name(code)+" · "+percent+"%")],
        [pt?"Repouso sem confirmação":"Rest unconfirmed",withoutRest.map(name)],
        [pt?"Sem movimento registrado":"No movement observed",unseen.map(name)]
    ];
    const stats=[
        [pt?"Curso concluído":"Full travel",completed+" / "+total],
        [pt?"Retorno a zero":"Returned to zero",rested+" / "+total],
        [pt?"Duração":"Duration",duration]
    ];
    return d.jsxs("div",{className:"x98-calibration-result","data-result":flagged?"review":"ok",children:[
        d.jsxs("p",{role:"status",className:"x98-calibration-verdict",children:[
            d.jsx(X98Glyph,{size:18,path:flagged?"M12 3 2 20h20ZM12 9v4m0 3v.1":"M20 6 9 17l-5-5"}),
            flagged?(pt?(flagged===1?"1 tecla para conferir":flagged+" teclas para conferir"):
                (flagged===1?"1 key to check":flagged+" keys to check")):
                (pt?"Tudo ok na calibração":"Calibration checks passed")
        ]}),
        d.jsx("dl",{children:stats.map(([label,value])=>d.jsxs("div",{children:[
            d.jsx("dt",{children:label}),d.jsx("dd",{children:value})
        ]},label))}),
        flagged?
            d.jsxs("details",{children:[
                d.jsx("summary",{children:pt?"Ver teclas e motivos":"Review keys and reasons"}),
                ...groups.filter(([,keys])=>keys.length).map(([title,keys])=>d.jsxs("div",{className:"x98-calibration-findings",children:[
                    d.jsx("h3",{children:title+" · "+keys.length}),
                    d.jsx("ul",{children:keys.map((key,index)=>d.jsx("li",{children:key},index))})
                ]},title)),
                d.jsx("small",{children:pt?"Reteste essas teclas para distinguir uma leitura perdida de uma falha persistente.":
                    "Retest these keys to distinguish a missed reading from a persistent fault."})
            ]}):
            d.jsx("small",{children:pt?"Todas as teclas atingiram o curso esperado e voltaram a zero nesta sessão.":
                "All keys reached the expected travel and returned to zero during this session."})
    ]});
}
function X98CourseBench({pt,source,depth,range,point,deadZone,lastReading=null,status}){
    const title=h.useId();
    const mm=value=>Number.isFinite(value)?new Intl.NumberFormat(pt?"pt-BR":"en",{minimumFractionDigits:2,maximumFractionDigits:3}).format(value)+" mm":"—";
    return d.jsxs("section",{className:"x98-course-bench","aria-labelledby":title,children:[
        d.jsxs("div",{className:"x98-bench-heading",children:[
            d.jsx("h2",{id:title,children:pt?"Curso do switch":"Switch travel"}),
            d.jsx("span",{className:"x98-source-state",children:source})
        ]}),
        d.jsxs("div",{className:"x98-course-instrument",children:[
            d.jsx("div",{className:"x98-course-switch","aria-hidden":true,children:
                d.jsx(E9,{x98Travel:depth??0,x98Range:range})}),
            d.jsx("div",{className:"x98-native-gauge","data-travel-mm":depth,"aria-hidden":true,children:
                d.jsx(T9,{x98Travel:depth??0,x98Range:range,x98DeadZone:deadZone})})
        ]}),
        d.jsxs("dl",{className:"x98-course-readout",children:[
            d.jsxs("div",{children:[d.jsx("dt",{children:lastReading!==null?(pt?"Última leitura":"Last reading"):(pt?"Curso":"Travel")}),d.jsx("dd",{children:mm(depth??lastReading)})]}),
            d.jsxs("div",{children:[d.jsx("dt",{children:pt?"Acionamento":"Actuation"}),d.jsx("dd",{children:mm(point)})]})
        ]}),
        d.jsx("small",{className:"x98-course-status",role:"status",children:status})
    ]});
}
function ProfileX98Calibration(){
    const pt=v.languageCode==="pt",board=h.useRef(null),apply=h.useRef(null),sessionRef=h.useRef(null);
    const pad=h.useRef(null),action=h.useRef(null),result=h.useRef(null);
    const [session,setSession]=h.useState(null);
    const [physicalKeys,setPhysicalKeys]=h.useState(null);
    const device=v.getCurrentDevice();
    const connected=device?.isOnline;
    const phase=session?.phase??"ready",frame=session?.frame;
    const busy=phase==="starting"||phase==="running"||phase==="finishing";
    ze(busy,24);
    const visibleFrame=phase==="running"?frame:null;
    const boardFrame=h.useMemo(()=>phase==="done"&&frame?{completed:frame.completed}:visibleFrame,[phase,frame,visibleFrame]);
    const frameRef=h.useRef(boardFrame);
    frameRef.current=boardFrame;
    const draw=frame=>apply.current?.({pressed:[],testing:Boolean(frame),actuation:frame?.motion,completed:frame?.completed});
    h.useEffect(()=>{
        let active=true;
        import("./perfis-x98he.mjs").then(({mountX98Activity,x98KeyLayout})=>{
            if(!active||!board.current)return;
            apply.current=mountX98Activity(board.current);
            setPhysicalKeys(new Set(x98KeyLayout().map(([code])=>code)));
            draw(frameRef.current);
        }).catch(()=>{});
        return()=>{active=false;apply.current=null};
    },[]);
    h.useEffect(()=>{draw(boardFrame)},[boardFrame]);
    h.useEffect(()=>{if(phase==="done")result.current?.focus({preventScroll:true})},[phase]);
    h.useEffect(()=>()=>{if(sessionRef.current)sessionRef.current.stop=true},[]);
    h.useEffect(()=>{
        if(session&&(!connected||session.device!==device)&&["starting","running","finishing"].includes(session.phase)){
            session.stop=true;
            session.phase="interrupted";
        }
    },[session,device,connected]);
    h.useEffect(()=>{
        if(!busy)return;
        pad.current?.focus({preventScroll:true});
        const capture=event=>{
            if(document.activeElement!==pad.current)return;
            event.preventDefault();
            event.stopImmediatePropagation();
            if(event.type==="keydown"&&event.shiftKey&&event.key==="Escape")action.current?.focus();
        };
        window.addEventListener("keydown",capture,true);
        window.addEventListener("keyup",capture,true);
        return()=>{
            window.removeEventListener("keydown",capture,true);
            window.removeEventListener("keyup",capture,true);
        };
    },[busy]);
    const key=visibleFrame?.latest;
    const reading=key?visibleFrame.readings.get(key):null;
    const depth=visibleFrame?.motion.get(key)?.keycap??(reading?.last===0?0:null);
    const settings=key?device?.磁轴?.所有按键?.find(item=>item.按键===key)?.行程设置:null;
    const completed=frame?.completed.size??0;
    const done=phase==="done";
    const count=phase==="running";
    const status=({
        starting:pt?"Preparando a calibração…":"Preparing calibration…",
        running:pt?"Pressione cada tecla até o fundo e solte. Shift+Esc volta para os botões.":"Press each key fully and release it. Shift+Esc returns to the controls.",
        finishing:pt?"Encerrando no teclado…":"Finishing on the keyboard…",
        interrupted:pt?"A sessão foi interrompida. Confira a conexão USB.":"The session was interrupted. Check the USB connection.",
        blocked:pt?"O teclado não confirmou o encerramento. Reconecte-o antes de testar novamente.":"The keyboard did not confirm that calibration ended. Reconnect it before testing again."
    })[phase];
    const allowed=x98CanCalibrate(device)&&!x98CalibrationSessions.has(device);
    const control=d.jsx("button",{type:"button","data-slot":"button","data-variant":done?"outline":"default",ref:action,
        disabled:busy?phase==="finishing"||session.stop:!allowed||!physicalKeys,
        onClick:()=>{
            if(busy){
                if(frame?.total&&completed<frame.total&&!window.confirm(pt?"Ainda há teclas sem concluir. Encerrar a calibração?":"Some keys are unfinished. End calibration?"))return;
                session.stop=true;
            }else{
                const requested=startX98Calibration(device,physicalKeys);
                if(requested){sessionRef.current=requested;setSession(requested)}
            }
        },children:phase==="starting"?(pt?"Cancelar":"Cancel"):busy?(pt?"Encerrar calibração":"End calibration"):
            done?(pt?"Calibrar novamente":"Calibrate again"):(pt?"Iniciar calibração":"Start calibration")});
    return d.jsxs("div",{className:"x98-test-bench",children:[
        d.jsxs("section",{className:"x98-key-bench","aria-label":pt?"Teclas da calibração":"Calibration keys",children:[
            d.jsx("div",{className:"x98-test-pad",ref:pad,tabIndex:-1,
                children:d.jsx("div",{className:"x98-live-board x98-calibration-board",ref:board})}),
            done?d.jsx("div",{className:"x98-calibration-actions x98-calibration-finished",children:control}):
            d.jsxs("div",{className:"x98-rollover x98-calibration-panel",children:[
                d.jsx("h2",{children:pt?"Calibrar curso":"Calibrate travel"}),
                d.jsx("p",{role:"status",children:status??(!allowed?
                    (window.x98Preview?.transport==="snapshot-only"?(pt?"Calibração indisponível no modo protegido.":"Calibration unavailable in protected mode."):
                        (pt?"Conecte o X98 HE por USB para calibrar.":"Connect the X98 HE by USB to calibrate.")):
                    (pt?"Solte todas as teclas antes de iniciar. A calibração ajusta os sensores do teclado.":"Release all keys before starting. Calibration adjusts the keyboard sensors."))}),
                d.jsxs("div",{className:"x98-calibration-actions",children:[
                    count&&d.jsxs("div",{className:"x98-calibration-progress",children:[
                        d.jsx("span",{children:completed+" / "+frame.total+" "+(pt?"teclas concluídas":"keys completed")}),
                        completed>0&&d.jsx("small",{children:pt?"Contorno verde indica tecla calibrada.":"A green outline marks a calibrated key."})
                    ]}),
                    control
                ]})
            ]})
        ]}),
        done?d.jsxs("section",{ref:result,tabIndex:-1,className:"x98-course-bench x98-calibration-summary","aria-labelledby":"x98-calibration-result-title",children:[
            d.jsx("div",{className:"x98-bench-heading",children:d.jsx("h2",{id:"x98-calibration-result-title",
                children:pt?"Resultado da calibração":"Calibration result"})}),
            d.jsx(X98CalibrationResult,{session,pt})
        ]}):d.jsx(X98CourseBench,{pt,depth,range:Math.max(3.5,Number(b.选中按键行程最大值)||0),
            point:settings?.行程按下,deadZone:settings?.死区,
            source:depth===null?(pt?"Aguardando sensor":"Waiting for sensor"):"Sensor",
            status:pt?"Curso estimado durante a calibração.":"Estimated travel during calibration."})
    ]});
}
function ProfileX98TestKeys(){
    const pt=v.languageCode==="pt",ref=h.useRef(null),pad=h.useRef(null);
    const soundControl=h.useRef(null),testInput=h.useRef(null);
    const [capture,setCapture]=h.useState(true),[inFront,setInFront]=h.useState(()=>document.hasFocus());
    const live=h.useRef(null),updateLive=h.useRef(null),held=h.useRef(new Map());
    const inputs=h.useRef(new Map()),pointers=h.useRef(new Map());
    const protectedTravel=window.x98ProtectedTravel===true;
    const [observed,setObserved]=h.useState({});
    const [nativeSession,setNativeSession]=h.useState(null);
    const stream=Boolean(nativeSession);
    const device=v.getCurrentDevice();
    const [waitingForCalibration,setWaitingForCalibration]=h.useState(()=>x98CalibrationSessions.has(device));
    h.useEffect(()=>{
        if(!waitingForCalibration)return;
        const timer=setInterval(()=>{
            if(!x98CalibrationSessions.has(device))setWaitingForCalibration(false);
        },150);
        return()=>clearInterval(timer);
    },[device,waitingForCalibration]);
    const activeSlot=device?.KB改键设置?.当前按键层;
    const canUseNative=Boolean(device?.isOnline&&device.磁轴&&device.deviceType.connect==="usb"&&Number.isInteger(activeSlot));
    const nativePerKey=stream&&device?.deviceType?.id===2964&&device.deviceType.version?.usb===0x0502;
    const [pressed,setPressed]=h.useState([]);
    const [liveReading,setLiveReading]=h.useState(null);
    const [nativeFnDepth,setNativeFnDepth]=h.useState(null);
    const stopNative=h.useCallback(()=>{setNativeSession(null);setLiveReading(null);setNativeFnDepth(null)},[]);
    const simulated=window.x98Preview?.transport==="snapshot-only";
    const [sample,setSample]=h.useState(null);
    const [travelStatus,setTravelStatus]=h.useState(null);
    const [sound,setSound]=h.useState(()=>localStorage.getItem("x98-test-muted")!=="true");
    const [combination,setCombination]=h.useState("");
    const [combinationPassed,setCombinationPassed]=h.useState(false);
    const physical=h.useRef(new Set());
    const [currentKeys,setCurrentKeys]=h.useState([]);
    const [peak,setPeak]=h.useState(0);
    const [tested,setTested]=h.useState(false);
    const [audioMessage,setAudioMessage]=h.useState("");
    const [recentKey,setRecentKey]=h.useState("");
    const impacts=h.useRef(null),audioCapture=h.useRef(false);
    if(!impacts.current)impacts.current=x98TravelImpacts((key,kind,strength)=>void playKey(key,1,kind,strength));
    audioCapture.current=capture&&inFront;
    const usingLiveTravel=travelStatus?.kind==="active"||nativePerKey;
    const usingSensor=usingLiveTravel||Boolean(sample);
    const nativeFnMotion=stream&&nativeFnDepth>0?{keycap:Math.min(4,nativeFnDepth)}:null;
    const lastMotion=usingSensor?sample?.held.get(recentKey):
        recentKey==="Fn"&&nativeFnMotion?nativeFnMotion:held.current.get(recentKey);
    const lastObserved=observed[recentKey];
    const byKey=usingSensor?sample?.held:
        nativeFnMotion?new Map([...held.current,["Fn",nativeFnMotion]]):held.current;
    const courseLimit=Math.max(3.5,Number(b.选中按键行程最大值)||0);
    const courseSource=usingLiveTravel||sample?.source==="physical"||stream?"sensor":
        sample?.source==="synthetic"?"replay":"keys";
    const liveState=h.useRef(null);
    const fnMeasured=Boolean(nativeFnMotion||sample?.held.has("Fn"));
    liveState.current={pressed:fnMeasured?[...pressed,"Fn"]:pressed,testing:tested,actuation:byKey};
    const challenge=x98QuickCombinations.find(item=>item.id===combination);
    function release(){
        impacts.current.reset();
        if(physical.current.size){
            physical.current.clear();
            setCurrentKeys([]);
        }
        if(!held.current.size)return;
        inputs.current.clear();
        pointers.current.clear();
        held.current.clear();
        setPressed([]);
    }
    async function playKey(key,pitch=1,kind="bottom",strength=1){
        try{await x98PlayKeySound(key,pitch,kind,strength)}
        catch{if(ref.current?.isConnected)setAudioMessage(pt?"Som indisponível nesta sessão.":"Sound is unavailable in this session.")}
    }
    function toggleSound(){
        setSound(!sound);
        localStorage.setItem("x98-test-muted",String(sound));
    }
    h.useEffect(()=>{pad.current?.focus({preventScroll:true})},[]);
    h.useEffect(()=>{
        const down=event=>testInput.current?.handle(event,true);
        const up=event=>testInput.current?.handle(event,false);
        const blur=()=>{setInFront(false);testInput.current?.reset()};
        const focus=()=>setInFront(true);
        window.addEventListener("keydown",down,true);
        window.addEventListener("keyup",up,true);
        window.addEventListener("blur",blur);
        window.addEventListener("focus",focus);
        return ()=>{
            window.removeEventListener("keydown",down,true);
            window.removeEventListener("keyup",up,true);
            window.removeEventListener("blur",blur);
            window.removeEventListener("focus",focus);
        };
    },[]);
    h.useEffect(()=>{
        let expires, previous;
        const reset=()=>{clearTimeout(expires);previous=undefined;impacts.current.reset();setSample(null)};
        const receive=event=>{
            if(!ref.current?.isConnected||document.hidden||device!==v.getCurrentDevice())return;
            if(event.detail===null){reset();return}
            const frame=x98LiveTravel(event.detail,x98TravelMaps.get(device));
            if(!frame||previous&&(previous.slot!==frame.slot||previous.source!==frame.source||frame.ms<=previous.ms))return;
            if(!previous&&!frame.held.size)return;
            const moved=x98KeyInMotion(frame,previous);
            if(audioCapture.current){
                for(const code of frame.withoutRecent)impacts.current.forget(code);
                for(const code of new Set([...frame.held.keys(),...(previous?.held.keys()??[])])){
                    if(frame.withoutRecent.has(code))continue;
                    const motion=frame.held.get(code);
                    if(code==="Fn"&&motion&&!previous?.held.has(code))void playKey(code,1,"actuation");
                    impacts.current.observe(code,motion?.mm??0,frame.ms,courseLimit);
                }
            }
            if(moved)setRecentKey(moved);
            if(moved&&frame.held.has(moved)){
                setTested(true);
                setObserved(old=>{
                    const point=frame.held.get(moved).point;
                    return old[moved]===point?old:{...old,[moved]:point};
                });
            }
            previous=frame;
            setSample(frame);
            clearTimeout(expires);
            expires=setTimeout(reset,["stream","native"].includes(event.detail.acquisition)?2400:1000);
        };
        window.addEventListener("x98-passive-key-travel",receive);
        document.addEventListener("visibilitychange",reset);
        return ()=>{clearTimeout(expires);window.removeEventListener("x98-passive-key-travel",receive);
            document.removeEventListener("visibilitychange",reset)};
    },[device,courseLimit]);
    h.useEffect(()=>{
        const receive=event=>{
            const status=event.detail;
            if(!ref.current?.isConnected||!["starting","active","stopping","closed"].includes(status?.kind))return;
            if(status.kind==="active"&&(!Number.isInteger(status.slot)||status.slot<0||status.slot>3))return;
            if(status.kind==="starting"){
                setRecentKey("");setSample(null);
                setObserved({});
            }
            if(status.kind!=="closed")stopNative();
            setTravelStatus(status);
        };
        window.addEventListener("x98-travel-session",receive);
        return ()=>window.removeEventListener("x98-travel-session",receive);
    },[stopNative]);
    h.useEffect(()=>{
        if(!inFront)return;
        if(protectedTravel){
            window.dispatchEvent(new Event("x98-start-travel"));
            return ()=>window.dispatchEvent(new Event("x98-stop-travel"));
        }
        if(simulated||!canUseNative||waitingForCalibration||x98CalibrationSessions.has(device))return;
        setNativeSession({device,slot:activeSlot});
        return stopNative;
    },[inFront,protectedTravel,simulated,canUseNative,waitingForCalibration,device,activeSlot,stopNative]);
    h.useEffect(()=>{
        const board=live.current;
        if(!board)return;
        let current=true;
        import("./perfis-x98he.mjs").then(({mountX98Activity})=>{
            if(!current)return;
            updateLive.current=mountX98Activity(board);
            updateLive.current(liveState.current);
        }).catch(()=>{});
        return()=>{current=false;updateLive.current=null};
    },[]);
    h.useEffect(()=>{updateLive.current?.(liveState.current)},[pressed,sample,usingSensor,nativeFnDepth,tested]);
    h.useEffect(()=>{
        if(!nativeSession||simulated||protectedTravel||nativePerKey)return;
        const {device,slot}=nativeSession;
        let mapping,keysByPosition;
        let fnDown=false;
        const update=(position,depth)=>{
            if(device!==v.getCurrentDevice()||device.KB改键设置?.当前按键层!==slot)return;
            const current=x98TravelMaps.get(device);
            if(current!==mapping){
                mapping=current;
                keysByPosition=new Map(Array.from(current??[],([key,index])=>[index,key]));
            }
            const key=keysByPosition?.get(position);
            if(!key)return;
            if(audioCapture.current)impacts.current.observe(key,depth,performance.now(),courseLimit);
            if(key!=="Fn")return;
            setNativeFnDepth(depth);
            // The modifier stays inside the keyboard on the standard input path.
            if(depth>0){
                setRecentKey("Fn");
                setTested(true);
                if(audioCapture.current&&!fnDown)void playKey("Fn",1,"actuation");
            }
            fnDown=depth>0;
        };
        x98NativeTravelListeners.set(device,update);
        return ()=>{
            if(x98NativeTravelListeners.get(device)===update)x98NativeTravelListeners.delete(device);
            impacts.current.reset();
        };
    },[nativeSession,simulated,protectedTravel,nativePerKey,courseLimit]);
    function press(key,down,source){
        if((source==="keyboard"||source==="windows-test")&&key!=="Fn"){
            const keys=physical.current;
            const changed=down?!keys.has(key)&&!!live.current?.querySelector('[data-key="'+CSS.escape(key)+'"]'):keys.delete(key);
            if(changed){
                if(down)keys.add(key);
                setCurrentKeys([...keys]);
                if(down){
                    const count=keys.size;
                    setPeak(value=>Math.max(value,count));
                    if(challenge?.keys.every(code=>keys.has(code)))setCombinationPassed(true);
                }
            }
        }
        if(down){
            if(!inputs.current.has(key))inputs.current.set(key,new Set());
            const sources=inputs.current.get(key);
            sources.add(source);
            if(held.current.has(key))return;
        }else{
            const sources=inputs.current.get(key);
            if(!sources?.delete(source)||sources.size)return;
            inputs.current.delete(key);
        }
        const item=down&&device?.磁轴?.所有按键?.find(entry=>entry.按键===key);
        const motion=item?x98TestActuation(item.行程设置):null;
        const measured=(usingSensor||stream)&&typeof source!=="number";
        if(down)held.current.set(key,{...motion,keycap:2.65});else held.current.delete(key);
        setPressed(Array.from(held.current.keys()));
        if(down){
            setTested(true);
            if(!usingSensor)setRecentKey(key);
            void playKey(key,motion?.pitch,measured?"actuation":"bottom");
        }else{
            if(!measured)void playKey(key,1,"release",.65);
            if(!usingSensor&&key===recentKey&&held.current.size){
                setRecentKey(Array.from(held.current.keys()).at(-1));
            }
        }
    }
    function handle(event,down){
        const key=event.key==="Fn"?"Fn":event.code;
        if(!capture||!inFront||!ref.current?.isConnected||event.isComposing||!key)return;
        if(!pad.current?.contains(event.target)&&event.target.closest?.("button,input,select,textarea,a[href]")){
            if(!down&&inputs.current.get(key)?.has("keyboard"))press(key,false,"keyboard");
            return;
        }
        event.preventDefault();
        event.stopImmediatePropagation();
        if(key==="Escape"&&event.shiftKey&&down){
            setCapture(false);
            testInput.current.reset();
            soundControl.current?.focus({preventScroll:true});
            return;
        }
        if(!event.repeat)press(key,down,"keyboard");
    }
    testInput.current={handle,reset:release,press};
    h.useEffect(()=>{
        const receive=({detail})=>{
            if(!capture||!inFront||!ref.current?.isConnected||document.hidden||
                !["MetaLeft","MetaRight"].includes(detail?.key)||typeof detail.down!=="boolean")return;
            testInput.current.press(detail.key,detail.down,"windows-test");
        };
        window.addEventListener("x98-test-windows-key",receive);
        x98SetTestWindowsCapture(capture&&inFront);
        return ()=>{
            window.removeEventListener("x98-test-windows-key",receive);
            x98SetTestWindowsCapture(false);
        };
    },[capture,inFront]);
    function pressPointer(event){
        const key=event.target.closest?.("[data-key]")?.dataset.key;
        if(!key||event.button!==0)return;
        event.preventDefault();
        setCapture(true);
        pad.current?.focus();
        event.currentTarget.setPointerCapture(event.pointerId);
        pointers.current.set(event.pointerId,key);
        press(key,true,event.pointerId);
    }
    function releasePointer(event){
        const key=pointers.current.get(event.pointerId);
        if(!key)return;
        pointers.current.delete(event.pointerId);
        press(key,false,event.pointerId);
    }
    // Fall back to editor values during the digital preview.
    const last=recentKey&&device?.磁轴?.所有按键?.find(key=>key.按键===recentKey);
    const mm=value=>Number.isFinite(value)?new Intl.NumberFormat(pt?"pt-BR":"en",{minimumFractionDigits:2,maximumFractionDigits:3}).format(value)+" mm":"—";
    const lastName=recentKey&&(b.keyCodeToDisplayText?.[recentKey]||recentKey.replace(/^(Key|Digit)/,""));
    const depth=x98MeasuredDepth(sample,recentKey,stream?(recentKey==="Fn"?nativeFnDepth:liveReading):null);
    const lastValid=h.useRef(null);
    const readingKey=stream?(recentKey||"native"):recentKey;
    const readingSlot=travelStatus?.slot??nativeSession?.slot??device?.KB改键设置?.当前按键层;
    h.useEffect(()=>{
        if(depth!==null)lastValid.current={device,slot:readingSlot,key:readingKey,source:courseSource,depth};
    },[depth,device,readingSlot,readingKey,courseSource]);
    const previous=lastValid.current;
    const lastReading=courseSource!=="keys"&&depth===null&&previous?.device===device&&
        previous?.slot===readingSlot&&previous?.key===readingKey&&previous?.source===courseSource?previous.depth:null;
    const deadZone=last?.行程设置?.死区??0;
    const actuationPoint=usingSensor?lastObserved:last?.行程设置?.行程按下;
    const preparingTravel=travelStatus?.kind==="starting";
    const stoppingTravel=travelStatus?.kind==="stopping";
    const canStartTravel=travelStatus?.canStart!==false;
    const withoutRecent=usingLiveTravel&&recentKey&&(!sample||sample.withoutRecent.has(recentKey));
    const reportedInput=pressed.includes(recentKey);
    const fnInMotion=recentKey==="Fn"&&Boolean(lastMotion);
    const lastLabel=lastName?lastName+(reportedInput||fnInMotion?(pt?" pressionada":" pressed"):
        withoutRecent?(usingLiveTravel?(pt?" · Sem leitura recente":" · No recent sample"):(pt?" · Última leitura":" · Last reading")):
        lastMotion?(pt?" · Em movimento":" · Moving"):(pt?" solta":" released")):(pt?"Aguardando tecla":"Waiting for a key");
    const travelLabel=usingLiveTravel?(pt?"Telemetria ao vivo · Slot ativo ":"Live travel · Active slot ")+
        ((nativePerKey?nativeSession.slot:travelStatus.slot)+1):
        preparingTravel?(pt?"Conferindo acionamento do slot ativo…":"Checking active slot actuation…"):
        stoppingTravel?(pt?"Encerrando telemetria…":"Stopping live travel…"):
        !canStartTravel?(pt?"Não foi possível confirmar o desligamento da telemetria":"Could not confirm that telemetry stopped"):
        travelStatus?.kind==="closed"?(travelStatus.ok?(pt?"Telemetria encerrada":"Travel session ended"):
        travelStatus.error||(pt?"Telemetria interrompida":"Travel session interrupted")):null;
    const soundLabel=pt?"Som das teclas":"Key sounds";
    const showKey=code=>code==="ShiftLeft"?"Shift":code==="Space"?(pt?"Espaço":"Space"):
        ({ArrowUp:"↑",ArrowLeft:"←",ArrowDown:"↓",ArrowRight:"→"})[code]??code.replace(/^Key/,"");
    return d.jsxs("div",{ref,children:[
        d.jsxs("div",{className:"x98-test-bench",children:[
            d.jsxs("section",{className:"x98-key-bench","aria-label":pt?"Teste de teclas":"Key test",children:[
                d.jsx("div",{className:"x98-test-pad","data-capturing":capture&&inFront,"data-sensor-active":inFront,id:"x98-key-input",tabIndex:0,ref:pad,role:"group",
                    onPointerDown:()=>{try{x98PrimeKeyAudio()}catch{}},
                    "aria-label":pt?"Área de teste de teclas":"Key test zone","aria-describedby":"x98-key-test-help",
                    onFocus:()=>setCapture(true),children:
                        d.jsx("div",{className:"x98-live-board",ref:live,onPointerDown:pressPointer,
                            onPointerUp:releasePointer,onPointerCancel:releasePointer,onLostPointerCapture:releasePointer})
                }),
                d.jsxs("footer",{className:"x98-test-info",children:[
                    d.jsx("span",{role:"status",children:lastLabel}),
                    d.jsx("span",{id:"x98-key-test-help",
                        children:capture&&inFront?(pt?"Shift+Esc libera a navegação":"Shift+Esc releases keyboard navigation"):
                            (pt?"Foque o teclado virtual para testar as teclas.":"Focus the virtual keyboard to test keys.")}),
                    d.jsx("button",{type:"button",ref:soundControl,className:"x98-icon-action","aria-pressed":sound,"aria-label":soundLabel,"data-x98-tip":soundLabel,
                onClick:toggleSound,children:d.jsx(X98Glyph,{path:sound?
                    "M11 5 6 9H3v6h3l5 4V5Zm4 4a4 4 0 0 1 0 6m2-8a7 7 0 0 1 0 10":
                    "M11 5 6 9H3v6h3l5 4V5Zm4 5 5 5m0-5-5 5",size:18})}),
                    audioMessage&&d.jsx("span",{role:"status",children:audioMessage})
                ]}),
                d.jsxs("section",{className:"x98-rollover","aria-labelledby":"x98-rollover-title",children:[
                    d.jsx("h2",{id:"x98-rollover-title",children:"Anti-ghosting"}),
                    d.jsxs("div",{className:"x98-rollover-controls",children:[
                        d.jsxs("dl",{className:"x98-rollover-stats",children:[
                            d.jsxs("div",{children:[d.jsx("dt",{children:pt?"Teclas agora":"Keys held"}),d.jsx("dd",{children:currentKeys.length})]}),
                            d.jsxs("div",{children:[d.jsx("dt",{children:pt?"Máx. simultâneas":"Peak simultaneous"}),d.jsx("dd",{children:peak})]})
                        ]}),
                        d.jsxs("label",{className:"x98-rollover-select",children:[
                            pt?"Combinação":"Combination",
                            d.jsxs("select",{value:combination,onChange:event=>{
                                setCombination(event.target.value);setCombinationPassed(false);
                            },children:[
                                d.jsx("option",{value:"",children:pt?"Teste livre":"Free test"}),
                                ...x98QuickCombinations.map(item=>d.jsx("option",{value:item.id,children:pt?item.pt:item.en},item.id))
                            ]})
                        ]}),
                        d.jsx("button",{type:"button",className:"x98-secondary",onClick:()=>{
                            pad.current?.focus({preventScroll:true});
                            setPeak(physical.current.size);
                            setCombinationPassed(false);
                            setTested(held.current.size>0);
                        },children:pt?"Reiniciar teste":"Reset test"})
                    ]}),
                    challenge&&d.jsxs("div",{className:"x98-rollover-combination",children:[
                        d.jsx("span",{role:"status",children:combinationPassed?(pt?"Combinação registrada":"Combination detected"):
                            (pt?"Segure as teclas juntas":"Hold the keys together")}),
                        ...challenge.keys.map(code=>d.jsx("kbd",{"data-held":currentKeys.includes(code),children:showKey(code)},code))
                    ]})
                ]})
            ]}),
            d.jsx(X98CourseBench,{pt,depth,range:courseLimit,point:actuationPoint,deadZone,lastReading,
                source:courseSource==="sensor"?(depth===null?(pt?"Aguardando sensor":"Waiting for sensor"):"Sensor"):
                    courseSource==="replay"?(pt?"Amostra gravada":"Recorded sample"):(pt?"Somente teclas":"Keys only"),
                status:travelLabel??(courseSource==="keys"?
                    (simulated&&!protectedTravel?(pt?"USB bloqueado nesta prévia.":"USB is blocked in this preview."):
                    waitingForCalibration?(pt?"Aguardando o fim da calibração.":"Waiting for calibration to end."):
                    !simulated&&!canUseNative?(pt?"Conecte o X98 HE por USB para medir o curso.":"Connect the X98 HE by USB to measure travel."):null):null)}),
            d.jsx(X98CourseTrace,{depth,range:courseLimit,point:actuationPoint,displayKey:stream?(recentKey||"native"):recentKey,source:courseSource,pt,format:mm}),
            stream&&!simulated&&!protectedTravel&&d.jsx(X98NativeCourseInput,{...nativeSession,perKey:nativePerKey,onReading:setLiveReading,onStop:stopNative})
        ]})
    ]});
}

function ProfileX98Tab({text,isCurrent,onClick,vertical,abbreviation}){
    if(v.languageCode==="pt")text=({"Compartilhamento de efeito de luz":"Efeitos de luz","Compartilhamento de configuração":"Configurações do teclado","Participação macro":"Macros"})[text]||text;
    return d.jsxs("button",{type:"button",className:vertical?"x98-category":"x98-tab","data-slot":"button","aria-pressed":!!isCurrent,onClick,
        children:[text,abbreviation&&String(abbreviation).replaceAll(" ","")!==String(text).replaceAll(" ","")&&d.jsx("small",{children:abbreviation})]})
}
function ProfileX98Language({disabled}){
    const items=v.languageOptions.map(item=>({name:item.languageCode==="pt"?"Português (Brasil)":item.displayText,value:item.languageCode}));
    return d.jsx(X98Picker,{kind:"language",title:v.languageCode==="pt"?"Idioma":"Language",items,current:v.languageCode,
        disabled:disabled||v.宏编辑.isRecord!=="stop",onSelect:code=>{
            if(code===undefined)localStorage.removeItem("currentLanguage");
            else localStorage.setItem("currentLanguage",code);
            v.languageCode=code;
            document.documentElement.lang=code==="pt"?"pt-BR":code||"en";
        }})
}
function watchX98CommunityPage(state,request,isCurrent,apply){
    state.x98PageStatus="loading";
    request.then(rows=>{
        if(!isCurrent())return;
        apply(rows);
        state.x98PageStatus="ready";
    }).catch(()=>{
        if(isCurrent())state.x98PageStatus="failed";
    });
}
function X98CommunityShell({tabs,currentTab,onTabChange,children}){
    const pt=v.languageCode==="pt";
    const names=pt?{"配置分享":"Perfis","灯效分享":"Iluminação","宏分享":"Macros","动画分享":"Animações"}:{};
    const sections=tabs.map((tab,index)=>({tab,index})).sort((a,b)=>Number(b.tab.category==="配置分享")-Number(a.tab.category==="配置分享"));
    return d.jsxs("main",{className:"x98-community-workspace",children:[
        d.jsxs("header",{className:"x98-community-heading",children:[
            d.jsxs("div",{children:[
                d.jsx("h1",{children:pt?"Comunidade":"Community"}),
                d.jsx("p",{children:pt?"Perfis, iluminação e macros compartilhados.":"Shared profiles, lighting and macros."})
            ]}),
            window.x98Preview?.transport!=="snapshot-only"&&d.jsx("button",{type:"button",className:"x98-action",
                onClick:openX98ProfileDownloads,children:pt?"Importar perfil":"Import profile"})
        ]}),
        d.jsx("nav",{className:"x98-community-sections","aria-label":pt?"Seções da Comunidade":"Community sections",
            children:sections.map(({tab,index})=>d.jsx("button",{type:"button","aria-current":index===currentTab?"page":undefined,
                onClick:()=>onTabChange(index),children:names[tab.category]??tab.title},tab.key))}),
        d.jsx("section",{className:"x98-community-results","aria-label":tabs[currentTab]?.title,children})
    ]});
}
function X98CommunityPageState({page,status,retry,model}){
    const pt=v.languageCode==="pt";
    const offlinePreview=window.x98Preview?.transport==="snapshot-only";
    if(offlinePreview)return d.jsxs("div",{className:"x98-community-page-state x98-community-offline",children:[
        d.jsx("p",{role:"status",children:pt?"Comunidade offline na prévia protegida.":"Community offline in the protected preview."}),
        d.jsx("button",{type:"button",className:"x98-action",onClick:openX98ProfileDownloads,
            children:pt?"Importar arquivo deste PC":"Import a file from this PC"})
    ]});
    const message=status==="loading"?(pt?`Carregando página ${page}…`:`Loading page ${page}…`):
        status==="failed"?(pt?"Não foi possível carregar as publicações. Verifique a conexão e tente novamente.":"Could not load posts. Check the connection and try again."):
        model ? (pt?"Nenhum perfil compatível com o X98 HE.":"No compatible X98 HE profiles.") :
        (pt?"Nenhuma publicação nesta página.":"No posts on this page.");
    return d.jsxs("div",{className:"x98-community-page-state",children:[
        d.jsx("span",{role:"status",children:message}),
        status==="failed"&&d.jsx("button",{type:"button",className:"x98-action",onClick:retry,children:pt?"Tentar novamente":"Retry"})
    ]});
}
function X98Pager({items,page,total,seek,skip,compatible}){
    const pt=v.languageCode==="pt",[entry,setEntry]=h.useState("");
    const move=next=>{if(next!==page&&next>=1&&next<=total)seek(next);setEntry("")};
    h.useEffect(()=>setEntry(""),[page,total]);
    const step=delta=>d.jsx("button",{type:"button","aria-label":delta<0?(pt?"Página anterior":"Previous page"):(pt?"Próxima página":"Next page"),
        disabled:delta<0?page<=1:page>=total,onClick:()=>move(page+delta),children:d.jsx(X98Glyph,{path:delta<0?"m15 6-6 6 6 6":"m9 6 6 6-6 6"})});
    if(compatible)return d.jsxs("nav",{className:"x98-pages","aria-label":pt?"Páginas de perfis compatíveis":"Compatible profile pages",children:[
        step(-1),d.jsx("span",{"aria-current":"page",children:(pt?"Página ":"Page ")+page}),step(1)
    ]});
    return d.jsxs("nav",{className:"x98-pages","aria-label":pt?"Paginação":"Pagination",children:[
        step(-1),...items.map((item,i)=>item.type==="page"?
            d.jsx("button",{type:"button","aria-current":item.page===page?"page":undefined,onClick:()=>move(item.page),children:item.page},"p"+item.page):
            d.jsx("button",{type:"button","aria-label":(pt?"Pular para o intervalo ":"Skip to range ")+item.range.join("–"),onClick:()=>skip(item.range),children:"…"},"gap"+i)),step(1),
        d.jsxs("form",{onSubmit:event=>{event.preventDefault();move(Number(entry))},children:[
            d.jsxs("label",{children:[pt?"Ir para":"Go to",d.jsx("input",{type:"text",inputMode:"numeric",value:entry,placeholder:String(page),
                maxLength:String(total).length,onChange:event=>{if(/^\d*$/.test(event.target.value))setEntry(event.target.value)}})]}),
            d.jsx("span",{children:(pt?"de ":"of ")+total}),
            d.jsx("button",{type:"submit","aria-label":pt?"Ir para a página":"Go to page",disabled:!(Number(entry)>0&&Number(entry)<=total),children:d.jsx(X98Glyph,{path:"M4 12h16m-6-6 6 6-6 6"})})
        ]})
    ]})
}
function X98Block({id,title,icon,children,extra=""}){
    return d.jsxs("section",{id,tabIndex:id?-1:undefined,className:"x98-block "+extra,children:[
        d.jsxs("h2",{children:[d.jsx(X98Glyph,{path:icon,size:20}),title]}),children
    ]})
}
function checkpointX98(){
    const key="x98-local-checkpoint-2964";
    try{
        const raw=localStorage.getItem("attackshark-x98he-profiles-v3");
        if(!raw)return true;
        const slots=JSON.parse(raw);
        if(!Array.isArray(slots)||slots.length!==4)throw Error();
        const previous=localStorage.getItem(key);
        if(previous && JSON.stringify(JSON.parse(previous).slots)===raw)return true;
        localStorage.setItem(key,JSON.stringify({slots,at:Date.now()}));
        return true;
    }catch{
        xe.error("Não foi possível guardar as cópias locais antes da mudança. Exporte seus perfis e confira o espaço livre.",v.toastOptions);
        return false;
    }
}
function X98Prefs({strings:t,version,firmware,update,upgrade,checking,start,setStart,hide}){
    const pt=v.languageCode==="pt";
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const preferences=v.currentHomePageIndex===x98SettingsPageIndex;
    h.useEffect(()=>{
        if(preferences||!x98DeviceSection)return;
        const target=document.getElementById(x98DeviceSection);
        x98DeviceSection=undefined;
        if(!target)return;
        target.scrollIntoView({block:"start"});
        target.focus({preventScroll:true});
    },[preferences]);
    if(preferences)return d.jsx(X98WindowPreferences,{strings:t,start,setStart,hide});
    let checkpoint;
    try{
        const saved=JSON.parse(localStorage.getItem("x98-local-checkpoint-2964"));
        if(Number.isFinite(saved?.at)&&saved?.slots?.length===4)checkpoint=new Intl.DateTimeFormat(pt?"pt-BR":"en",{dateStyle:"short",timeStyle:"short"}).format(saved.at);
    }catch{}
    const updatePrompt=(fn,isFirmware=false)=>()=>{
        const prompt=isFirmware?
            (pt?"Atualizar o firmware? Confira suas cópias em Perfis e mantenha o teclado conectado até o fim.":
                "Update firmware? Check your backups in Profiles and keep the keyboard connected until it finishes."):
            (pt?"Verificar atualizações do driver? Se instalar uma atualização, ela pode substituir esta versão do app.":
                "Check for driver updates? Installing an update can replace this version of the app.");
        if(!protectedMode&&window.confirm(prompt)&&checkpointX98())fn();
    };
    const row=(key,value,label,onClick,disabled)=>d.jsxs("div",{className:"x98-version",children:[
        d.jsx("span",{children:key}),d.jsx("strong",{children:value||"—"}),
        label&&d.jsx(ProfileX98Action,{className:"x98-version-action",onClick,disabled,children:label})
    ]});
    return d.jsxs("div",{className:"x98-workspace",children:[d.jsxs("div",{className:"x98-page-body x98-device-page",children:[
        d.jsx("h1",{children:pt?"Dispositivo":"Device"}),
        d.jsxs(X98Block,{title:pt?"Conexão e testes":"Connection and tests",icon:"M3 5h18v14H3zM6 10h.1m3 0h.1m3 0h.1M8 15h8",children:[
            row(pt?"Conexão do teclado":"Keyboard connection",v.getCurrentDevice()?.deviceType?.connect==="usb"?"USB":(pt?"Verificar cabo":"Check cable")),
            row(pt?"Teclas e sensores":"Keys and sensors",pt?"Curso e calibração":"Travel and calibration")
        ]}),
        d.jsxs(X98Block,{id:"x98-device-updates",title:pt?"Versões e atualizações":t.更新,icon:"M12 3v12m-5-5 5 5 5-5M4 15v4a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-4",children:[
            row(t.驱动版本,version,t.检查更新,updatePrompt(update),protectedMode),
            row(t.固件版本,firmware,checking?t.获取中:pt?"Atualizar firmware":t.固件升级,updatePrompt(upgrade,true),checking||protectedMode),
            row("X98 HE Profiles","__X98_RELEASE__ · Driver __X98_OEM__"),
            row(pt?"Cópia de segurança":"Recovery checkpoint",checkpoint,pt?"Cópias e histórico":"Copies and history",
                ()=>openX98ProfilePage(undefined,checkpoint?"history":"backups"))
        ]}),
        d.jsxs("section",{className:"x98-reset-row",children:[
            d.jsxs("div",{children:[d.jsx("h2",{children:pt?"Restaurar teclado":"Reset keyboard"}),
                d.jsx("p",{children:pt?"Redefine os quatro slots. Crie um backup em Perfis antes de continuar.":"Resets all four slots. Create a backup in Profiles before continuing."})]}),
            d.jsx(ProfileX98Reset,{})
        ]})
    ]})]})
}
function X98WindowPreferences({strings:t,start,setStart,hide}){
    const pt=v.languageCode==="pt";
    const [tray,setTray]=h.useState(()=>localStorage.getItem("isAutoHide")==="true");
    const rowCopy=(title,description)=>d.jsxs("span",{className:"x98-preference-copy",children:[
        d.jsx("strong",{children:title}),description&&d.jsx("small",{children:description})
    ]});
    const toggle=(title,description,checked,onChange)=>d.jsxs("label",{className:"x98-preference-row x98-preference-toggle",children:[
        rowCopy(title,description),
        d.jsx("input",{type:"checkbox",role:"switch","aria-label":title,checked:Boolean(checked),disabled:!Ct,
            onChange:event=>onChange(event.currentTarget.checked)})
    ]});
    const assistant=v.宏编辑.isRecord==="stop"&&!v.isNoAIAssistant();
    return d.jsx("main",{className:"x98-workspace",children:d.jsxs("div",{className:"x98-page-body x98-window-preferences",children:[
        d.jsx(X98SectionHeader,{pt:"Configurações",en:"Settings"}),
        d.jsx(X98Block,{title:pt?"Preferências do aplicativo":"App preferences",icon:"M4 4h16v12H4zM8 20h8M12 16v4",children:
            d.jsxs("div",{className:"x98-preference-list",children:[
                d.jsxs("div",{className:"x98-preference-row",children:[
                    rowCopy(pt?"Idioma da interface":"Display language"),
                    d.jsx(ProfileX98Language,{disabled:v.宏编辑.isRecord!=="stop"})
                ]}),
                toggle(pt?"Iniciar com o Windows":t.开机启动,
                    pt?"Inicia na bandeja ao entrar no Windows.":"Starts in the notification area when you sign in to Windows.",start,setStart),
                toggle(pt?"Minimizar para a bandeja ao fechar":t.关闭时最小化到托盘不退出程序,
                    pt?"Mantém o driver na área de notificação.":"Keeps the driver in the notification area.",
                    tray,next=>{hide(next);setTray(next)})
            ]})
        }),
        d.jsx(X98Block,{title:pt?"Sobre o aplicativo":"About the app",icon:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M12 11v5m0-8h.01",children:
            d.jsxs("div",{className:"x98-preference-list",children:[
                assistant&&d.jsxs("div",{className:"x98-preference-row",children:[
                    rowCopy(pt?"Assistente de IA":"AI assistant"),d.jsx(ProfileX98Assistant,{})
                ]}),
                d.jsxs("div",{className:"x98-preference-row",children:[
                    rowCopy(pt?"Desenvolvimento":"Development"),d.jsx(ProfileX98Credit,{compact:true})
                ]})
            ]})
        })
    ]})});
}
function X98Account({strings:t,user,fields,setters,waiting,login,logout,submit}){
    const pt=v.languageCode==="pt",[visible,setVisible]=h.useState([false,false,false]),[busy,setBusy]=h.useState(false);
    const names=pt?["Senha atual","Nova senha","Confirmar nova senha"]:[t.原密码,t.新密码,t.确认密码];
    const rule=pt?"Use de 6 a 25 caracteres, sem espaços.":t.密码长度应在6至25个字符之间且不允许有空格;
    const mismatch=fields[2]&&fields[2]!==fields[1],invalid=fields[1].length<6||fields[1].length>25||/\s/.test(fields[1]);
    const locked=busy||waiting;
    const valid=!locked&&!invalid&&!mismatch&&fields.every(Boolean);
    const run=async action=>{
        if(locked)return;
        setBusy(true);
        try{await action()}catch{xe.error(pt?"Não foi possível concluir. Tente novamente.":"Please try again.",v.toastOptions)}
        finally{setBusy(false)}
    };
    h.useEffect(()=>{if(!user){setters.forEach(set=>set(""));setVisible([false,false,false])}},[user?.email]);
    h.useEffect(()=>{
        if(user && window.x98AfterLogin>Date.now()){
            window.x98AfterLogin=0;
            try{
                const resume=window.x98LoginImport;
                window.x98LoginImport=undefined;
                if(resume)openX98ProfilePage(undefined,resume);
                else openX98Community("arts");
            }catch(err){xe.error(err.message,v.toastOptions)}
        }
    },[user]);
    const person="M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0M4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2";
    const view=(i)=>d.jsxs("div",{className:"x98-field",children:[
        d.jsx("label",{htmlFor:"x98-pw-"+i,children:names[i]}),
        d.jsxs("div",{className:"x98-entry",children:[
            d.jsx("input",{id:"x98-pw-"+i,type:visible[i]?"text":"password",autoComplete:i?"new-password":"current-password",required:true,disabled:locked,
                "aria-describedby":i?"x98-help-"+i:undefined,"aria-invalid":Boolean(i===1?fields[1]&&invalid:i===2&&mismatch),
                value:fields[i],onChange:e=>setters[i](e.target.value)}),
            d.jsx("button",{type:"button","aria-label":(visible[i]?(pt?"Ocultar ":"Hide "):(pt?"Mostrar ":"Show "))+names[i],
                "aria-pressed":visible[i],onClick:()=>setVisible(visible.map((s,k)=>i===k?!s:s)),
                children:d.jsx(X98Glyph,{path:"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0"+(visible[i]?"M3 3l18 18":"")})})
        ]}),
        i>0&&d.jsx("small",{id:"x98-help-"+i,"aria-live":"polite",children:i===1?rule:mismatch?(pt?"As senhas não coincidem.":t.密码不一致):""})
    ]},i);
    return d.jsx("main",{className:"x98-workspace",children:d.jsxs("div",{className:"x98-page-body x98-account-page",children:[
        d.jsx("h1",{children:pt?"Minha conta":"Account"}),
        user?d.jsxs("div",{className:"x98-account-grid",children:[
            d.jsxs(X98Block,{title:pt?"Dados da conta":t.个人信息,icon:person,children:[
                d.jsxs("dl",{children:[d.jsx("dt",{children:pt?"Apelido":t.账户昵称}),d.jsx("dd",{children:user.name||"—"}),
                    d.jsx("dt",{children:pt?"E-mail":t.当前登陆邮箱}),d.jsx("dd",{children:user.email||"—"})]}),
                d.jsxs("div",{className:"x98-account-actions",children:[
                    d.jsx("button",{type:"button",className:"x98-action",disabled:locked,onClick:()=>openX98Community("arts"),
                        children:pt?"Minhas publicações":"My posts"}),
                    d.jsx("button",{type:"button",className:"x98-action",disabled:locked,onClick:()=>run(logout),children:pt?"Sair da conta":t.退出登录})
                ]})
            ]}),
            d.jsx(X98Block,{title:t.修改密码,icon:"M5 10h14v11H5zM8 10V7a4 4 0 0 1 8 0v3M12 14v3",children:[
                d.jsxs("form",{key:"password",autoComplete:"off",onSubmit:event=>{event.preventDefault();if(valid)run(submit)},children:[
                    ...names.map((_,i)=>view(i)),d.jsx("button",{type:"submit",className:"x98-action primary",disabled:!valid,children:pt?"Salvar nova senha":t.确认修改}),
                    d.jsx("p",{children:pt?"Após a troca, entre novamente com a nova senha.":"Sign in again after changing your password."})
                ]})
            ]})
        ]}):d.jsxs(X98Block,{title:t.暂未登录,icon:person,children:[
            d.jsx("button",{className:"x98-action primary",type:"button",onClick:login,children:pt?"Entrar":"Sign in"})
        ]})
    ]})})
}
function X98SignIn({onClose}){
    const labels=Fe(),pt=v.languageCode==="pt",id=h.useId();
    const [page,setPage]=h.useState(()=>v.logInOrRegisterPopUpInitialPage||"login");
    const [email,setEmail]=h.useState(""),[notice,setNotice]=h.useState(null),[busy,setBusy]=h.useState(false);
    const [terms,showTerms]=h.useState(false),[agreed,setAgreed]=h.useState(false),[codeSentAt,setCodeSentAt]=h.useState(0);
    const [visible,setVisible]=h.useState({});
    const modal=h.useRef(null),form=h.useRef(null);
    const registration=page==="register",reset=page==="forgotPassword",login=!registration&&!reset;
    const title=registration?(pt?"Criar conta":"Create account"):reset?(pt?"Redefinir senha":"Reset password"):(pt?"Entrar":"Sign in");
    h.useEffect(()=>{
        const dialog=modal.current;
        dialog.showModal();
        return()=>{dialog.close();v.logInOrRegisterPopUpInitialPage="login"};
    },[]);
    h.useEffect(()=>{form.current?.elements.email?.focus()},[page]);
    function go(next,success=null){
        if(form.current){
            for(const field of form.current.elements){
                if(field.name==="password"||field.name==="confirm"||field.name==="code")field.value="";
            }
        }
        showTerms(false);setAgreed(false);setVisible({});setPage(next);setNotice(success);
    }
    async function submit(event,sendCode=false){
        event.preventDefault();
        if(busy||!form.current)return;
        if(sendCode){
            if(!form.current.elements.email.reportValidity())return;
            if(Date.now()-codeSentAt<60000){
                setNotice({text:pt?"Aguarde um minuto entre os envios.":"Wait a minute between requests.",error:true});
                return;
            }
        }else if(!form.current.reportValidity())return;
        const data=new FormData(form.current),password=data.get("password");
        const fail=text=>setNotice({text,error:true});
        if(!sendCode&&!login&&password!==data.get("confirm")){
            form.current.elements.confirm.focus();
            return fail(pt?"As senhas precisam ser iguais.":"Passwords must match.");
        }
        setBusy(true);setNotice(null);
        try{
            const answer=await (sendCode?m2.reqFindPassVerifyCode(Sr,email.trim()):
                registration?m2.userRegister(Sr,data.get("username"),"male",email.trim(),password):
                reset?m2.findPassword(Sr,email.trim(),data.get("code"),password):m2.userLogin(Sr,email.trim(),password));
            if(answer.errCode!==0){
                const err=answer.errMsg,cause=typeof err==="object"&&err?Object.values(err)[0]:err;
                return fail(labels[cause]||(typeof cause==="string"&&cause)||
                    (pt?"A solicitação foi recusada. Confira os dados.":"Request refused. Check your details."));
            }
            if(sendCode){
                setCodeSentAt(Date.now());
                setNotice({text:pt?"Código enviado. Confira seu e-mail.":"Code sent. Check your email."});
            }
            else if(login){v.currentUser=answer.data;onClose()}
            else go("login",{text:registration?(pt?"Conta criada. Entre para continuar.":"Account created. Sign in to continue."):
                (pt?"Senha atualizada. Entre com a nova senha.":"Password updated. Sign in with your new password.")});
        }catch{
            fail(pt?"Sem resposta do servidor. Tente de novo.":"The server did not respond. Try again.");
        }finally{setBusy(false)}
    }
    function field(name,label,props){
        const password=props.type==="password";
        return d.jsxs("div",{className:"x98-sign-field",children:[
            d.jsx("label",{htmlFor:id+name,children:label}),
            d.jsxs("div",{className:"x98-sign-entry",children:[
                d.jsx("input",{id:id+name,name,required:true,...props,type:visible[name]?"text":props.type}),
                password&&d.jsx("button",{type:"button",className:"x98-action","aria-pressed":Boolean(visible[name]),
                    "aria-label":(pt?"Mostrar ":"Show ")+label.toLowerCase(),
                    onClick:()=>setVisible({...visible,[name]:!visible[name]}),
                    children:d.jsx(X98Glyph,{size:16,path:"M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0"+(visible[name]?"M3 3l18 18":"")})})
            ]})
        ]});
    }
    return d.jsxs("dialog",{ref:modal,className:"x98-sign-dialog","aria-labelledby":id,
        onCancel:event=>{event.preventDefault();if(!busy)onClose()},children:[
            d.jsxs("header",{children:[
                d.jsx("h2",{id,children:title}),
                d.jsx("button",{type:"button",className:"x98-action",disabled:busy,onClick:onClose,
                    "aria-label":pt?"Fechar":"Close",children:d.jsx(X98Glyph,{path:"m6 6 12 12M6 18 18 6",size:16})})
            ]}),
            d.jsxs("form",{ref:form,onSubmit:submit,"aria-busy":busy,children:[
                field("email",pt?"E-mail":"Email",{type:"email",autoComplete:"email",value:email,onChange:event=>setEmail(event.currentTarget.value)}),
                registration&&field("username",pt?"Nome de usuário":"Username",{autoComplete:"username",minLength:4,maxLength:20,pattern:"\\S{4,20}"}),
                reset&&d.jsxs("div",{className:"x98-sign-code",children:[
                    field("code",pt?"Código recebido por e-mail":"Code from your email",{autoComplete:"one-time-code"}),
                    d.jsx("button",{type:"button",className:"x98-action",disabled:busy,onClick:event=>void submit(event,true),
                        children:pt?"Enviar código":"Send code"})
                ]}),
                field("password",reset?(pt?"Nova senha":"New password"):(pt?"Senha":"Password"),{
                    type:"password",autoComplete:login?"current-password":"new-password",minLength:login?undefined:6,maxLength:25,pattern:login?undefined:"\\S{6,25}"}),
                !login&&field("confirm",pt?"Confirmar senha":"Confirm password",{type:"password",autoComplete:"new-password",maxLength:25}),
                !login&&d.jsx("small",{children:pt?"Use de 6 a 25 caracteres, sem espaços.":"Use 6 to 25 characters with no spaces."}),
                registration&&d.jsxs("div",{className:"x98-sign-terms",children:[
                    d.jsxs("label",{children:[d.jsx("input",{type:"checkbox",required:true,checked:agreed,
                        onChange:event=>setAgreed(event.currentTarget.checked)}),pt?"Aceito os termos":"I agree to the terms"]}),
                    d.jsx("button",{type:"button",className:"x98-action",disabled:busy,onClick:()=>showTerms(!terms),
                        "aria-expanded":terms,"aria-controls":id+"terms",children:pt?"Ler termos":"Read terms"}),
                    d.jsx("p",{id:id+"terms",hidden:!terms,tabIndex:terms?0:undefined,children:labels.用户协议内容})
                ]}),
                notice&&d.jsx("p",{role:notice.error?"alert":"status",className:notice.error?"x98-sign-error":undefined,children:notice.text}),
                d.jsx("button",{type:"submit",className:"x98-action primary",disabled:busy,
                    children:busy?(pt?"Aguarde…":"Please wait…"):title})
            ]}),
            d.jsxs("footer",{children:[
                d.jsx("button",{type:"button",className:"x98-action",disabled:busy,onClick:()=>go(login?"register":"login"),
                    children:login?(pt?"Criar conta":"Create account"):(pt?"Voltar para entrar":"Back to sign-in")}),
                login&&d.jsx("button",{type:"button",className:"x98-action",disabled:busy,onClick:()=>go("forgotPassword"),
                    children:pt?"Esqueci a senha":"Forgot password"})
            ]})
        ]});
}
function X98MacroAction({type,onClick,disabled,stopMouseDownEventPropagation}){
    const pt=v.languageCode==="pt";
    const [name,alt,path]=({
        "热门":["Explorar macros na Comunidade","Browse community macros","M3 4h18v13H9l-6 4ZM8 9h8M8 12h5"],
        "添加宏":["Nova macro","New macro","M5 12h14M12 5v14"],
        "开始录制":["Gravar","Record","M20 12A8 8 0 1 1 4 12a8 8 0 1 1 16 0M14 12a2 2 0 1 1-4 0 2 2 0 1 1 4 0"],
        "停止录制":["Parar","Stop","M6 6h12v12H6Z"],
        "添加":["Adicionar","Add","M5 12h14M12 5v14"],
        "清空":["Limpar","Clear","M4 7h16M9 4h6M6 7l1 14h10l1-14m-8 4v6m4-6v6"],
        "保存":["Salvar","Save","M4 4h13l4 4v12H4ZM8 4v6h8V4M8 20v-6h9v6"]
    })[type]||[type,type,""];
    return d.jsxs("button",{type:"button",className:"x98-action"+(["保存","添加宏"].includes(type)?" primary":type==="停止录制"?" stop":""),
        disabled:disabled||type==="保存"&&!b.currentSelectMacro?.event?.some(event=>event.type!=="editing"),onMouseDown:stopMouseDownEventPropagation?e=>e.stopPropagation():undefined,onClick,
        children:[d.jsx(X98Glyph,{path:path,size:17}),pt?name:alt]})
}
function X98Playback({text,isSelected,onClick,disabled}){
    const mode={"循环次数":["Repetições","Repeats"],"使用指派按键切换开关播放":["Alternar com a tecla","Toggle on press"],"按下播放":["Ao pressionar","On press"]}[text];
    return d.jsx("button",{type:"button",className:"x98-playback","aria-pressed":isSelected,disabled,onClick,children:mode?.[v.languageCode==="pt"?0:1]||text})
}
function X98MacroEmpty(){
    const pt=v.languageCode==="pt";
    return d.jsxs("div",{className:"x98-macro-empty",children:[d.jsx(X98Glyph,{size:30,path:"M2 12h4l3-8 5 16 4-8h4"}),
        d.jsx("strong",{children:pt?"Nenhuma macro salva":"No saved macros"}),
        d.jsx("p",{children:pt?"Use Nova macro para gravar a primeira sequência. Após salvar, atribua-a em Teclado → Mapeamento.":"Use New macro to record your first sequence. After saving it, assign it in Keyboard → Key mapping."})]})
}
const x98Drafts=new WeakMap();
function X98MacroHint({count,recording,macro}){
    const dev=v.getCurrentDevice(), ref=h.useRef(null);
    const [,refresh]=h.useReducer(n=>n+1,0);
    const account=v.currentUser;
    const saved=dev&&x98Drafts.get(dev);
    const draft=saved?.account===account?saved?.draft:null;
    const events=macro?.event??[];
    const duration=events.reduce((sum,e)=>sum+(e.type==="delay"?(Number(e.delay)||0):0),0);
    const longPauses=events.filter(item=>item.type==="delay"&&Number(item.delay)>=1000).length;
    let elapsed=0;
    const stash=()=>{
        if(!dev||!macro?.event?.length)return;
        const copy=JSON.parse(JSON.stringify(macro));
        copy.event=copy.event.filter(e=>e.type!=="editing");
        if(copy.event.length)x98Drafts.set(dev,{account,draft:copy});
    };
    const latest=h.useRef(stash);
    h.useEffect(()=>{latest.current=stash});
    h.useEffect(()=>()=>latest.current(),[dev,macro?.id]);
    const restore=()=>{
        if(!draft||!macro||recording)return;
        if(!window.confirm("Carregar o rascunho de “"+draft.name+"” no editor atual? Salve a macro para confirmar."))return;
        macro.event=JSON.parse(JSON.stringify(draft.event));
        for(const field of ["loopTime","type","delay"])if(draft[field]!=null)macro[field]=draft[field];
        refresh();
    };
    const action=(text,click,disabled=false)=>d.jsx("button",{type:"button",className:"x98-action",disabled,onClick:click,children:text},text);
    return d.jsxs("div",{className:"x98-macro-hint",children:[
        d.jsx("strong",{children:recording?"Gravando…":count+" eventos · "+duration+" ms em pausas"}),
        action("Revisar",()=>ref.current.showModal(),recording||!count),
        action("Guardar rascunho",()=>{stash();refresh()},!count||recording),
        draft&&action("Recuperar rascunho",restore,recording||!macro),
        action(macro?.id&&count?"Atribuir no Mapeamento":"Abrir mapeamento",()=>{
            if(!(x98KeyboardPageIndex>=0))return;
            x98OpenMacroMapping=true;
            b.current键盘设置页SubpageIndex=vi.自定义按键;
            v.currentHomePageIndex=x98KeyboardPageIndex;
        },recording),
        d.jsxs("dialog",{ref,className:"x98-lab-dialog","aria-label":"Prévia da macro",children:[
            d.jsxs("div",{className:"x98-lab-dialog-head",children:[d.jsx("h2",{children:macro?.name||"Macro"}),action("Fechar",()=>ref.current.close())]}),
            d.jsx("p",{children:count+" eventos · "+duration+" ms de pausas por ciclo · "+((macro?.loopTime??1)===1?"1 repetição configurada":macro.loopTime+" repetições configuradas")}),
            d.jsx("p",{children:"Prévia sem execução. Salve a macro para manter as mudanças."}),
            longPauses>0&&d.jsx("p",{className:"x98-macro-long",children:"Pausas de 1 segundo ou mais · "+longPauses}),
            d.jsx("div",{className:"x98-event-list",tabIndex:0,"aria-label":"Sequência da macro",children:
                d.jsxs("table",{children:[
                    d.jsx("thead",{children:d.jsxs("tr",{children:["Etapa","Ação","Tecla ou pausa","Tempo acumulado"].map(label=>d.jsx("th",{scope:"col",children:label},label))})}),
                    d.jsx("tbody",{children:events.map((item,i)=>{
                        const delay=item.type==="delay",ms=delay?Number(item.delay)||0:0;
                        elapsed+=ms;
                        return d.jsxs("tr",{className:ms>=1000?"x98-macro-long":"",children:[
                            d.jsx("td",{children:i+1}),
                            d.jsx("td",{children:delay?"Aguardar":typeof item.isDown==="boolean"?(item.isDown?"Pressionar":"Soltar"):String(item.type??"Evento")}),
                            d.jsx("td",{children:delay?ms+" ms":String(item.keyCode??item.button??item.type).replace(/^(Key|Digit)/,"")}),
                            d.jsx("td",{children:elapsed+" ms"})
                        ]},i);
                    })})
                ]})
            })
        ]})
    ]});
}

function ProfileX98Reset(){
    const ref=h.useRef(null),pending=h.useRef(null),pt=v.languageCode==="pt";
    const title=pt?"Restaurar teclado de fábrica":"Factory-reset keyboard";
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const open=()=>{
        if(protectedMode||v.宏编辑.isRecord!=="stop"||!v.getCurrentDevice()?.isOnline)return;
        pending.current=v.getCurrentDevice();
        ref.current.showModal();
        ref.current.querySelector("button").focus()
    };
    const reset=()=>{
        const original=pending.current;
        ref.current.close();
        if(protectedMode||!original?.isOnline||original!==v.getCurrentDevice()||v.宏编辑.isRecord!=="stop"){
            xe.error(pt?"O teclado mudou. A restauração foi cancelada.":"Keyboard changed. Reset canceled.",v.toastOptions);return
        }
        if(checkpointX98())v.恢复出厂设置()
    };
    h.useEffect(()=>bindX98Backdrop(ref.current,()=>ref.current.close()),[]);
    return d.jsxs(h.Fragment,{children:[
        d.jsx("button",{type:"button",className:"x98-reset",disabled:protectedMode||!v.getCurrentDevice()?.isOnline||v.宏编辑.isRecord!=="stop",onClick:open,children:title}),
        d.jsxs("dialog",{className:"x98-warning",ref,role:"alertdialog","aria-labelledby":"x98-reset-title","aria-describedby":"x98-reset-info",children:[
            d.jsx("h2",{id:"x98-reset-title",children:title+"?"}),
            d.jsx("p",{id:"x98-reset-info",children:pt?"Este reset afeta os quatro slots e os ajustes gerais do teclado. Para restaurar um único slot, use o menu dele em Perfis.":"This resets all four slots and the keyboard's global settings. To reset one slot, use its menu in Keyboard profiles."}),
            d.jsxs("div",{children:[d.jsx("button",{type:"button",onClick:()=>ref.current.close(),children:pt?"Cancelar":"Cancel"}),d.jsx("button",{type:"button",onClick:reset,children:pt?"Restaurar teclado":"Reset keyboard"})]})
        ]})
    ]})
}
const x98LayersPath="m12 3 10 5-10 5L2 8l10-5ZM2 12l10 5 10-5M2 16l10 5 10-5";
const x98Icons={
    home:"m3 10 9-7 9 7v10h-6v-6H9v6H3z",
    keyboard:"M4 5h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2zm2 4h1m3 0h1m3 0h1m3 0h1M6 12h1m3 0h1m3 0h1m3 0h1M7 16h10",
    actuation:"M5 13a7 7 0 1 1 14 0v3H5zm7 0 3-4m-6 9h6m-3 0v2",
    bulb:"M9 18h6m-5 3h4M8 15a6 6 0 1 1 8 0l-1 2H9z",
    macro:"M4 5h16a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1zm3-3h10m-7 7 5 3.5-5 3.5z",
    profiles:"M12 11c0-6-8-9-9-4-.6 4 4 5 9 5 5 0 10-1 9-5-1-5-9-2-9 4zm0 2c0 6-8 9-9 4-.6-4 4-5 9-5 5 0 10 1 9 5-1 5-9 2-9-4z",
    community:"M20.5 11.8a7.8 7.8 0 0 1-8 7.6H9l-5.5 2.1 1.7-4.4a7.1 7.1 0 0 1-1.7-5.3 8.5 8.5 0 0 1 17 0Z",
    device:"M12 2 4 6v4c0 5 3.3 9 8 12 4.7-3 8-7 8-12V6zm0 6v8m0-4h3",
    settings:"M12 3h2l1 3 3 1 3-1 1 3-2 2v3l2 2-1 3-3-1-3 1-1 3h-3l-1-3-3-1-3 1-1-3 2-2v-3L3 9l1-3 3 1 3-1 1-3zm3 9a3 3 0 1 0-6 0 3 3 0 0 0 6 0",
    account:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0ZM15 9a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm-8 9v-1a5 5 0 0 1 10 0v1",
    layers:x98LayersPath,
    waveform:"M2 12h4l2-3 3 7 2-12 3 16 2-8h4",
    chip:"M6 6h12v12H6zM9 9h6v6H9zM8 3v3m4-3v3m4-3v3M8 18v3m4-3v3m4-3v3M3 8h3m-3 4h3m-3 4h3m12-8h3m-3 4h3m-3 4h3",
    sliders:"M3 6h7m4 0h7M3 12h12m4 0h2M3 18h3m4 0h11M10 6a2 2 0 1 0 4 0 2 2 0 0 0-4 0Zm5 6a2 2 0 1 0 4 0 2 2 0 0 0-4 0ZM6 18a2 2 0 1 0 4 0 2 2 0 0 0-4 0Z",
    rgb:"M12 3a5.5 5.5 0 1 1 0 11 5.5 5.5 0 0 1 0-11ZM7.4 11a5.5 5.5 0 1 1 0 11 5.5 5.5 0 0 1 0-11Zm9.2 0a5.5 5.5 0 1 1 0 11 5.5 5.5 0 0 1 0-11Z",
    bell:"M5 17h14l-2-4V9a5 5 0 0 0-10 0v4zm5 3a2 2 0 0 0 4 0",
    check:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0m-13 0 3 3 5-6",
    advanced:"M4 4h6v6H4zm10 0h6v6h-6zM4 14h6v6H4zm10 0h6v6h-6z",
    fn:"M5 5h8M5 5v14m0-8h6m3 8v-8m0 3c0-4 5-4 5 0v5",
    download:"M12 3v12m-4-4 4 4 4-4M4 16v4h16v-4",
    restore:"M4 10h8a5 5 0 1 1 0 10H7M4 10l4-4M4 10l4 4",
    calibration:"M20 12a8 8 0 1 1-16 0 8 8 0 0 1 16 0M12 2v5m0 10v5M2 12h5m10 0h5",
    help:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0M9.5 9a2.5 2.5 0 1 1 3 2.5v2m0 3.25h.01",
    swap:"M3 7h17l-4-4m4 14H3l4 4",
    combination:"M3 3h7v7H3zm11 3h7m-3.5-3v7M3 14h7v7H3zm11 0h7v7h-7z",
    media:"M3 9h4l6-5v16l-6-5H3zm13-1a6 6 0 0 1 0 8m2-11a10 10 0 0 1 0 14",
    blocked:"M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18M6 6l12 12",
    refresh:"M20 9a8 8 0 1 0 .3 7M20 4v5h-5",
    plus:"M12 3v18M3 12h18",
    guide:"M12 6c-3-3-7-3-10-1v14c3-2 7-2 10 1 3-3 7-3 10-1V5c-3-2-7-2-10 1v14",
    wifi:"M3 9a13 13 0 0 1 18 0M6 12a9 9 0 0 1 12 0m-9 3a5 5 0 0 1 6 0m-3 4h.01",
    external:"M13 4h7v7m0-7-9 9m7 0v7H4V6h7",
    one:"M7 11V8a5 5 0 0 1 10 0v3M5 11h14v9H5zm7 3v3",
    multiple:"M4 5h7v6H4zm10 0h6v6h-6zM4 14h7v6H4zm10 0h6v6h-6z",
    selectAll:"M8 3H3v5m13-5h5v5m0 8v5h-5M3 16v5h5m0-9 3 3 5-5",
    clear:"m4 14 9-9a2 2 0 0 1 3 0l4 4a2 2 0 0 1 0 3l-8 8H9zm4-4 8 8m-4 2h8",
    info:"M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0m-9-1v6m0-10h.01",
    down:"m6 9 6 6 6-6"
};
function X98Glyph({path,size=18,icon,className}){
    return d.jsx("svg",{className,width:size,height:size,viewBox:"0 0 24 24",stroke:"currentColor",fill:"none",
        strokeWidth:1.75,strokeLinecap:"round",strokeLinejoin:"round","aria-hidden":true,
        "data-x98-icon":icon,children:d.jsx("path",{d:x98Icons[icon]??path})});
}
function x98PublicationColumns(columns,own,remove,actions){
    const pt=v.languageCode==="pt";
    const format=new Intl.DateTimeFormat(pt?"pt-BR":"en",{day:"2-digit",month:"2-digit",year:"numeric",hour:"2-digit",minute:"2-digit"});
    const profile={key:"fileName",title:pt?"Perfil":"Profile",width:"minmax(165px,1fr)",render:(_,row)=>{
        const {title,description}=row.image.bit_image;
        return d.jsxs("div",{className:"x98-publication-name",children:[
            d.jsx("strong",{title,children:title}),
            description&&d.jsx("small",{title:description,children:description})
        ]});
    }};
    const time={key:"time",title:pt?"Publicado em":"Published",width:"156px",render:(_,row)=>{
        const timestamp=Number(row.image.bit_image.create_at?.secs_since_epoch)*1000;
        return Number.isFinite(+new Date(timestamp))?format.format(timestamp):"—";
    }};
    const apply={key:"x98apply",title:pt?"Teclado":"Keyboard",width:"156px",
        render:(_,row)=>d.jsx(X98CommunityImportButton,{row})};
    const metadata=columns.filter(c=>c.key==="downloads"||(!own&&c.key==="author"));
    return [profile,time,...metadata,apply,...(own?remove:actions)];
}
function X98CommunityImportButton({row}){
    const pt=v.languageCode==="pt",label=pt?"Usar no slot ativo":"Use in active slot";
    const name=row.image.bit_image.title;
    return d.jsx("button",{type:"button",className:"x98-community-action x98-apply-profile",
        "aria-label":label+" · "+name,children:label,onClick:()=>{
            try{openX98Publication(row)}
            catch(error){xe.error(error.message,v.toastOptions)}
        }
    });
}
function X98CommunityDownloadButton({name,download}){
    const [busy,setBusy]=h.useState(false),pt=v.languageCode==="pt";
    const label=pt?"Baixar":"Download";
    return d.jsx("button",{type:"button",className:"x98-community-action",disabled:busy,"aria-label":label+" "+name,children:busy?(pt?"Baixando…":"Downloading…"):label,onClick:async()=>{
        setBusy(true);
        try{await download()}catch{xe.error(pt?"Falha ao baixar. Tente novamente.":"Download failed. Try again.",v.toastOptions)}
        finally{setBusy(false)}
    }});
}
function X98LightStudio({current,items,effects,disabled,labels,onApply,warning}){
    const pt=v.languageCode==="pt",example=window.x98Preview?.transport==="snapshot-only";
    const [selection,select]=h.useState(null),[group,chooseGroup]=h.useState("all");
    const [query,search]=h.useState(""),[page,setPage]=h.useState(0);
    const [categorize,setCategorize]=h.useState(null);
    const [pending,setPending]=h.useState(false),[message,setMessage]=h.useState("");
    const [,refreshPreview]=h.useReducer(value=>value+1,0);
    h.useEffect(()=>{
        let active=true;
        import("./perfis-x98he.mjs").then(({x98LightingGroup})=>{if(active)setCategorize(()=>x98LightingGroup)}).catch(()=>{});
        return ()=>{active=false};
    },[]);
    const item=items.find(row=>row.value===(selection?.value??current))??items[0];
    const isCurrent=item?.value===current;
    const draft=selection?.value===item?.value?selection?.settings:null;
    const [activeDraft,setActiveDraft]=h.useState(null);
    const base=effects[current];
    h.useEffect(()=>{setActiveDraft(base?{effect:current,settings:{...base},changed:false}:null)},[current,base]);
    const markChanged=()=>{
        if(isCurrent)setActiveDraft(found=>found&&{...found,changed:true});
        else refreshPreview();
    };
    const data=draft??(isCurrent&&activeDraft?.effect===current?activeDraft.settings:effects[item?.value]);
    const readyDraft=draft??(isCurrent&&activeDraft?.effect===current&&activeDraft.changed?activeDraft.settings:null);
    async function apply(){
        if(pending||example||disabled||!readyDraft)return;
        setPending(true);
        setMessage("");
        try{
            const confirmed=await onApply(item.value,{...readyDraft});
            if(confirmed!==undefined){
                select(null);
                setActiveDraft(isCurrent?{effect:current,settings:{...readyDraft},changed:false}:null);
                setMessage(confirmed?(pt?"Efeito confirmado no teclado.":"Effect confirmed on the keyboard."):
                    (pt?"Efeito enviado ao driver.":"Effect sent to the driver."));
            }
        }catch(error){setMessage(error.message)}
        finally{setPending(false)}
    }
    const normalize=text=>text.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLocaleLowerCase();
    const term=normalize(query.trim());
    const renderList=items.filter(row=>(group==="all"||categorize?.(row.value)===group)&&normalize(row.name).includes(term));
    const pageSize=7,totalPages=Math.ceil(renderList.length/pageSize);
    const visiblePage=Math.min(page,Math.max(0,totalPages-1));
    const pageItems=renderList.slice(visiblePage*pageSize,(visiblePage+1)*pageSize);
    const groups=(pt?[["all","Todos"],["motion","Movimento"],["reactive","Reativos"],["color","Cor"],["external","Sincronização"]]:
        [["all","All"],["motion","Motion"],["reactive","Reactive"],["color","Color"],["external","Sync"]])
        .filter(([id])=>id==="all"||items.some(row=>categorize?.(row.value)===id));
    return d.jsxs("div",{className:"x98-light-workspace x98-workbench",children:[
        d.jsxs("aside",{className:"x98-effect-library","aria-label":pt?"Biblioteca de efeitos":"Effect library",children:[
            d.jsx("h2",{children:pt?"Efeitos":"Effects"}),
            d.jsxs("label",{className:"x98-effect-search",children:[
                d.jsx("span",{children:pt?"Buscar efeito":"Search effects"}),
                d.jsx("input",{type:"search",value:query,onChange:event=>{search(event.currentTarget.value);setPage(0)},
                    placeholder:pt?"Onda, Néon…":"Wave, Neon…"})
            ]}),
            d.jsx("div",{className:"x98-effect-filters",role:"group","aria-label":pt?"Filtrar efeitos":"Filter effects",
                children:groups.map(([id,label])=>d.jsx("button",{type:"button","aria-pressed":group===id,
                    onClick:()=>{chooseGroup(id);setPage(0)},children:label},id))}),
            !renderList.length&&d.jsx("p",{className:"x98-effect-empty",role:"status",children:pt?"Nenhum efeito encontrado.":"No effects found."}),
            d.jsx("ul",{className:"x98-effect-catalog",children:pageItems.map(row=>d.jsx("li",{children:
                d.jsxs("button",{type:"button","aria-pressed":row.value===item?.value,disabled:pending,onClick:()=>{
                    setMessage("");
                    if(row.value===current)select(null);
                    else select({value:row.value,settings:{...effects[row.value]}});
                },children:[d.jsx("span",{children:row.name}),row.value===current&&d.jsx("small",{children:pt?"Ativo":"Active"})]})
            },row.value))}),
            totalPages>1&&d.jsxs("div",{className:"x98-effect-pages",role:"group","aria-label":pt?"Páginas de efeitos":"Effect pages",children:[
                d.jsx("button",{type:"button",className:"x98-action",disabled:visiblePage===0,onClick:()=>setPage(visiblePage-1),
                    "aria-label":pt?"Página anterior":"Previous page",children:d.jsx(X98Glyph,{path:"m14 6-6 6 6 6"})}),
                d.jsx("span",{role:"status",children:(visiblePage+1)+" / "+totalPages}),
                d.jsx("button",{type:"button",className:"x98-action",disabled:visiblePage+1===totalPages,onClick:()=>setPage(visiblePage+1),
                    "aria-label":pt?"Próxima página":"Next page",children:d.jsx(X98Glyph,{path:"m10 6 6 6-6 6"})})
            ]})
        ]}),
        item&&d.jsxs("div",{className:"x98-effect-workbench",children:[
            d.jsxs("section",{className:"x98-effect-preview-panel",children:[
                d.jsxs("header",{className:"x98-bench-heading x98-effect-selected",children:[
                    d.jsx("h2",{children:item.name}),
                    d.jsxs("div",{className:"x98-effect-apply",children:[
                        example&&d.jsx("small",{children:pt?"USB bloqueado":"USB blocked"}),
                        isCurrent&&d.jsx("span",{className:"x98-source-state",children:pt?"Ativo":"Active"}),
                        d.jsx(ProfileX98Action,{variant:"default",disabled:example||disabled||pending||!readyDraft,
                            onClick:apply,children:pending?(pt?"Aplicando…":"Applying…"):(pt?"Aplicar efeito":"Apply effect")})
                    ]})
                ]}),
                d.jsx(X98EffectPreview,{effect:item.value,data}),
                message&&d.jsx("p",{className:"x98-effect-status",role:"status",children:message}),
                warning&&d.jsx("p",{className:"x98-effect-status",role:"status",children:warning})
            ]}),
            d.jsxs("section",{className:"x98-light-settings","aria-label":pt?"Ajustes de iluminação":"Lighting settings",children:[
                d.jsx("h3",{children:isCurrent?(pt?"Ajustes do efeito":"Effect settings"):(pt?"Ajustes da prévia":"Preview settings")}),
                d.jsxs("div",{className:"x98-light-parameters",children:[
                    d.jsx(X98EffectColor,{data:draft??(isCurrent?activeDraft?.settings:null)??data,disabled:disabled||pending,onEdit:markChanged},item.value),
                    d.jsx(ProfileX98LightParameters,{data:draft??(isCurrent?activeDraft?.settings:null)??data,labels,disabled:disabled||pending,onEdit:markChanged})
                ]})
            ]})
        ]})
    ]});
}
function X98EffectColor({data,disabled,onEdit}){
    const [,refresh]=h.useReducer(value=>value+1,0);
    const pt=v.languageCode==="pt";
    if(!data?.has_color)return null;
    const multicolor=data.color_type==="炫彩";
    const color="#"+(Number.isInteger(data.color_value)?data.color_value:0xffffff).toString(16).padStart(6,"0");
    return d.jsxs("fieldset",{className:"x98-effect-colors",disabled,children:[
        d.jsx("legend",{children:pt?"Cor do efeito":"Effect color"}),
        d.jsxs("div",{className:"x98-color-modes",children:[
            ["炫彩","单色"].map((mode,i)=>d.jsx(ProfileX98Action,{"aria-pressed":mode===data.color_type,
                onClick:()=>{data.color_type=mode;onEdit?.();refresh()},children:i?(pt?"Cor única":"Single color"):"Multicolor"},mode)),
            !multicolor&&d.jsxs("label",{className:"x98-effect-swatch",children:[
                d.jsx("input",{type:"color",value:color,"aria-label":pt?"Escolher cor do efeito":"Choose effect color",
                    onChange:event=>{data.color_value=parseInt(event.currentTarget.value.slice(1),16);onEdit?.();refresh()}}),
                d.jsx("span",{children:color.toUpperCase()})
            ]})
        ]})
    ]});
}
function useX98PreviewVisibility(target,enabled){
    h.useEffect(()=>{
        const board=target.current;
        if(!enabled||!board)return;
        const media=matchMedia("(prefers-reduced-motion: reduce)");
        let visible=true;
        const update=()=>{board.dataset.suspended=String(media.matches||!visible||document.hidden)};
        const observer=new IntersectionObserver(([entry])=>{visible=entry.isIntersecting;update()});
        observer.observe(board);
        update();
        media.addEventListener("change",update);
        document.addEventListener("visibilitychange",update);
        return()=>{
            observer.disconnect();
            media.removeEventListener("change",update);
            document.removeEventListener("visibilitychange",update);
        };
    },[target,enabled]);
}
function X98EffectPreview({effect,data}){
    const panel=h.useRef(null);
    const [status,setStatus]=h.useState("loading");
    const pt=v.languageCode==="pt",available=Boolean(data);
    const bright=data?.亮度_value??0,speed=data?.速度_value??0,option=data?.option_value??0;
    const dazzle=data?.color_type==="炫彩",rgb=data?.color_value??0xffffff;
    const slot=x98ConfirmedSlots.get(v.getCurrentDevice());
    h.useEffect(()=>{
        let active=true,frame=0;
        const fail=()=>{if(active)setStatus("failed")};
        import("./perfis-x98he.mjs").then(({previewX98Effect})=>{
            if(!active)return;
            frame=requestAnimationFrame(()=>{
                if(!panel.current)return;
                const settings={type:available?effect:"LightOff",bright,speed,option,dazzle,rgb};
                if(available&&effect==="LightUserPicture"){
                    const cached=readX98SlotLighting()[slot];
                    if(cached?.type===effect&&cached.option===option)settings.picture=cached.picture;
                }
                try{
                    previewX98Effect(panel.current,settings);
                    setStatus("ready");
                }catch{fail()}
            });
        }).catch(fail);
        return()=>{active=false;cancelAnimationFrame(frame)};
    },[effect,available,bright,speed,option,dazzle,rgb,slot]);
    useX98PreviewVisibility(panel,true);
    return d.jsxs("section",{className:"x98-stage-keyboard","aria-label":pt?"Prévia do efeito":"Effect preview",children:[
        status!=="ready"&&d.jsx("p",{className:"x98-effect-preview-note",role:"status",children:status==="loading"?
            (pt?"Preparando prévia…":"Preparing preview…"):(pt?"Prévia indisponível.":"Preview unavailable.")}),
        d.jsx("div",{className:"x98-inline-effect",ref:panel,hidden:status!=="ready","data-board":""}),
        status==="ready"&&d.jsx("p",{className:"x98-preview-key-hint",
            children:pt?"Pressione uma tecla ou clique nela para testar.":"Press a key or click it to test."})
    ]});
}
function ProfileX98LightParameters({data,labels,disabled,onEdit}){
    const [,render]=h.useReducer(value=>value+1,0);
    const id=h.useId(),pt=v.languageCode==="pt";
    if(!data)return null;
    const fields=[
        {key:"bright",label:labels.灯光亮度,maxKey:"亮度_max",valueKey:"亮度_value",low:labels.暗,high:labels.亮},
        {key:"speed",label:labels.灯光速度,maxKey:"速度_max",valueKey:"速度_value",low:labels.慢,high:labels.快}
    ];
    const choices=(data.option_arr??[]).flatMap((name,value)=>name?[{name:labels[name]||name,value}]:[]);
    const change=(field,value)=>{data[field]=value;onEdit?.();render()};
    return d.jsxs("div",{className:"x98-light-controls-fields",children:[
        ...fields.map(({key,label,maxKey,valueKey,low,high})=>{
            const max=data[maxKey]||0,value=Math.min(max,Math.max(0,data[valueKey]||0)),control=id+"-"+key;
            return d.jsxs("div",{className:"x98-light-range",children:[
                d.jsxs("div",{className:"x98-light-field-title",children:[
                    d.jsx("label",{htmlFor:control,children:label}),
                    d.jsx("span",{"aria-hidden":true,children:value+" / "+max})
                ]}),
                d.jsx("input",{type:"range",id:control,min:0,max,step:1,value,disabled:disabled||!max,
                    onChange:event=>change(valueKey,Number(event.currentTarget.value))}),
                d.jsxs("div",{className:"x98-light-range-ends","aria-hidden":true,children:[d.jsx("span",{children:low}),d.jsx("span",{children:high})]})
            ]},key);
        }),
        choices.length>0&&d.jsxs("div",{className:"x98-light-variation",children:[
            d.jsx("span",{className:"x98-light-field-title",children:pt?"Variação":labels.灯光播放模式}),
            d.jsx(X98Picker,{kind:"variation",title:pt?"Variação":labels.灯光播放模式,items:choices,
                current:data.option_value,disabled,onSelect:value=>change("option_value",value)})
        ]}),
    ]});
}
function mountX98Picker(host){
    const root=H_.createRoot(host);
    return {
        render:props=>root.render(d.jsx(X98Picker,props)),
        dispose:()=>queueMicrotask(()=>root.unmount())
    };
}
function X98RateSetting({device,title,current,options}){
    const wired=isX98RateDevice(device),online=device?.isOnline;
    const pt=v.languageCode==="pt";
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const sent=h.useSyncExternalStore(subscribeX98Rate,()=>wired&&online&&!protectedMode?
        x98ReportedRates.get(device)?.unconfirmed:undefined);
    const last=current===undefined&&wired&&online&&!protectedMode?readX98LastRateRequest():undefined;
    const status=sent?formatX98Rate(sent,pt)+(pt?" — solicitada":" — requested"):
        last?formatX98Rate(last,pt)+(pt?" — último pedido":" — last request"):
        pt?"Selecionar taxa":"Select rate";
    const [usb,setUsb]=h.useState(null);
    h.useEffect(()=>{
        if(protectedMode||!wired||!online)return;
        let active=true;
        setUsb(null);
        readX98UsbIntervals(device).then(intervals=>{if(active)setUsb({device,intervals})});
        return()=>{active=false};
    },[device,wired,online,protectedMode]);
    const picker=d.jsx(R,{className:"x98-rate",type:"左右",w:"full",children:d.jsx(X98Picker,{
        kind:"rate",title,current:protectedMode?undefined:current,
        placeholder:protectedMode?(pt?"Bloqueada no modo protegido":"Locked in protected mode"):
            wired?status:undefined,
        disabled:protectedMode||(wired&&!online),
        items:options.map(value=>({value:Number(value),name:wired?formatX98Rate(Number(value),pt):value+" Hz"})),
        onSelect:value=>{
            if(protectedMode)return;
            if(wired)requestX98RateChange(device,value);else if(device)device.其他设置.reportRate=value;
        }
    })});
    if(protectedMode||!wired)return picker;
    const intervals=online?(usb?.device===device?usb.intervals:null):[];
    return d.jsxs(h.Fragment,{children:[picker,d.jsxs("small",{className:"x98-usb-interval",children:[
        pt?"Intervalo USB":"USB interval",pt&&intervals?.length?" de ":" · ",
        intervals?formatX98UsbIntervals(intervals,pt,false):(pt?"Lendo…":"Reading…")
    ]})]});
}
function X98Picker({items,current,title,caption,disabled,onSelect,manage,kind,placeholder}){
    const trigger=h.useRef(null),list=h.useRef(null),id=h.useId(),[open,setOpen]=h.useState(false);
    const selected=items.find(i=>i.value===current);
    const close=(focus=false)=>{setOpen(false);if(focus)trigger.current?.focus({preventScroll:true})};
    h.useLayoutEffect(()=>{
        if(!open)return;
        const node=list.current,anchor=trigger.current;
        if(disabled||!node||!anchor){setOpen(false);return}
        const box=anchor.getBoundingClientRect();
        const width=Math.min(innerWidth-24,Math.max(box.width,kind==="profile"?320:245));
        const top=box.bottom+6,flip=innerHeight-top<218&&box.top>innerHeight-top;
        Object.assign(node.style,{width:width+"px",left:Math.max(12,Math.min(innerWidth-width-12,kind==="profile"?box.right-width:box.left))+"px",maxHeight:Math.min(kind==="language"?510:390,(flip?box.top:innerHeight-top)-14)+"px",...(flip?{bottom:(innerHeight-box.top+6)+"px"}:{top:top+"px"})});
        const start=node.querySelector('[aria-checked="true"]')||node.querySelector('button');
        start?.focus({preventScroll:true});start?.scrollIntoView({block:"center"});
        const outside=event=>{if(!node.contains(event.target)&&!anchor.contains(event.target))setOpen(false)};
        const dismiss=()=>setOpen(false);
        document.addEventListener("pointerdown",outside,true);document.addEventListener("focusin",outside);
        document.addEventListener("scroll",outside,true);window.addEventListener("resize",dismiss);window.addEventListener("blur",dismiss);
        return()=>{document.removeEventListener("pointerdown",outside,true);document.removeEventListener("focusin",outside);document.removeEventListener("scroll",outside,true);window.removeEventListener("resize",dismiss);window.removeEventListener("blur",dismiss)};
    },[open,disabled]);
    const navigate=event=>{
        if(event.key==="Escape"){event.preventDefault();close(true);return}
        if(event.key==="Tab"){close(true);return}
        const buttons=Array.from(list.current.querySelectorAll("button:not(:disabled)"));
        const i=buttons.indexOf(event.target),n=buttons.length;
        const index=({ArrowDown:(i+1)%n,ArrowUp:(i+n-1)%n,Home:0,End:n-1})[event.key];
        if(index!==undefined){event.preventDefault();buttons[index]?.focus()}
        else if(event.key.length===1&&event.key!==" "&&!event.ctrlKey&&!event.altKey){
            buttons.slice(i+1).concat(buttons.slice(0,i+1)).find(el=>el.dataset.label?.toLowerCase().startsWith(event.key.toLowerCase()))?.focus();
        }
    };
    return d.jsxs(h.Fragment,{children:[
        d.jsxs("button",{ref:trigger,type:"button",className:kind==="profile"?"x98-current":kind==="language"?"x98-language":"x98-effect-trigger","data-slot":"select-trigger",
            disabled,"aria-haspopup":"menu","aria-label":title+" · "+(selected?.name||placeholder||""),"aria-expanded":open,"aria-controls":open?id:undefined,
            onClick:()=>setOpen(!open),onKeyDown:e=>{if(["ArrowDown","ArrowUp"].includes(e.key)){e.preventDefault();setOpen(true)}},
            children:[kind==="language"&&d.jsx(X98Glyph,{size:17,path:"M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M3 12h18M12 3C6 8 6 16 12 21 18 16 18 8 12 3Z"}),kind==="profile"&&d.jsx(X98Glyph,{path:x98LayersPath,icon:"layers"}),caption&&d.jsx("span",{children:caption}),
                d.jsx("strong",{children:kind==="language"&&current==="pt"?"Português":selected?.name||placeholder||title}),d.jsx(X98Glyph,{size:16,path:"m6 9 6 6 6-6"})]}),
        open&&H_.createPortal(d.jsxs("div",{className:"x98-pop x98-"+kind+"-pop",ref:list,id,role:"menu","aria-label":title,onKeyDown:navigate,children:[
            ...items.map(item=>d.jsxs("button",{type:"button",role:"menuitemradio","aria-checked":item.value===current,"data-label":item.name,
                tabIndex:-1,onClick:()=>{close(true);if(item.value!==current)onSelect(item.value)},children:[
                    kind==="profile"&&d.jsx("small",{children:item.value+1}),d.jsx("span",{children:item.name}),
                    item.value===current&&d.jsx(X98Glyph,{path:"m5 12 4 4L19 6",size:16})]},item.value)),
            manage&&d.jsxs("button",{type:"button",role:"menuitem",className:"x98-manage",tabIndex:-1,onClick:()=>{close(true);manage()},children:[
                d.jsx(X98Glyph,{path:"M3 6h6m4 0h8M3 18h10m4 0h4M9 3v6h4V3zM13 15v6h4v-6z"}),v.languageCode==="pt"?"Gerenciar perfis":"Manage profiles"]})
        ]}),document.body)
    ]})
}

function bindX98Backdrop(dialog,dismiss){
    let pressedOutside=false;
    const outside=event=>{
        if(event.target!==dialog)return false;
        const box=dialog.getBoundingClientRect();
        return event.clientX<box.left||event.clientX>=box.right||event.clientY<box.top||event.clientY>=box.bottom;
    };
    const start=event=>{pressedOutside=event.isPrimary&&event.button===0&&outside(event)};
    const reset=()=>{pressedOutside=false};
    const click=event=>{
        const dismissOnClick=dialog.open&&pressedOutside&&outside(event);
        reset();
        if(dismissOnClick){
            event.preventDefault();
            dismiss();
        }
    };
    dialog.addEventListener("pointerdown",start);
    dialog.addEventListener("pointercancel",reset);
    dialog.addEventListener("close",reset);
    dialog.addEventListener("click",click);
    return()=>{
        dialog.removeEventListener("pointerdown",start);
        dialog.removeEventListener("pointercancel",reset);
        dialog.removeEventListener("close",reset);
        dialog.removeEventListener("click",click);
    };
}
function ProfileX98Current(){
    const [,refresh]=h.useReducer(n=>n+1,0);
    h.useEffect(()=>{
        const events=["x98-rules","attackshark-x98he-alias-change","attackshark-x98he-profile-confirmed","attackshark-x98he-reset"];

        for(const event of events)window.addEventListener(event,refresh);
        return()=>{for(const event of events)window.removeEventListener(event,refresh)};
    },[]);
    const device=v.getCurrentDevice(),index=device?.KB改键设置?.当前按键层,pt=v.languageCode==="pt";
    const [pending,setPending]=h.useState(false);
    const confirmed=device&&x98ConfirmedSlots.get(device);
    const ready=device?.isOnline&&Number.isInteger(confirmed)&&confirmed===index;
    const items=ready?Array.from({length:4},(_,i)=>({value:i,name:profileX98LocalLabel(i,(pt?"Perfil ":"Profile ")+(i+1))})):[];
    const change=async next=>{
        if(pending||v.宏编辑.isRecord!=="stop")return;
        if(device!==v.getCurrentDevice()||index!==device.KB改键设置.当前按键层||x98ConfirmedSlots.get(device)!==index){
            xe.error(pt?"O dispositivo ou perfil ativo mudou.":"Device or profile changed.",v.toastOptions);
            return;
        }
        const panel=document.querySelector(".attackshark-slots");
        if(panel){
            const event=new CustomEvent("x98-select-request",{detail:next,cancelable:true});
            if(panel.dispatchEvent(event)){
                xe.error(pt?"Aguarde o fim da operação em Perfis.":"Please wait for Profiles to finish.",v.toastOptions);
            }
            return;
        }
        setPending(true);
        try{
            const actions=await import("./perfis-x98he.mjs");
            if(device!==v.getCurrentDevice()||index!==device.KB改键设置.当前按键层||x98ConfirmedSlots.get(device)!==index)
                throw new Error(pt?"O dispositivo ou perfil ativo mudou.":"Device or profile changed.");
            await actions.activateSlot(next,index);
        }catch(err){xe.error(err.message,v.toastOptions)}
        finally{setPending(false)}
    };
    return d.jsx(X98Picker,{kind:"profile",title:pt?"Perfil ativo":"Active profile",caption:pending?(pt?"Ativando…":"Activating…"):(pt?"Perfil:":"Profile:"),items,current:index,
        placeholder:ready?undefined:(pt?"Aguardando perfil":"Waiting for profile"),
        disabled:!ready||pending||v.宏编辑.isRecord!=="stop"||device.deviceType.other?.isLayerSelectionDisabledOnDriver||v.isLoading,
        manage:v.currentHomePageIndex===x98LocalPageIndex?null:()=>openX98ProfilePage(),onSelect:change})
}
// Keep one element across React bootstrap, discovery and the first device read.
let x98Boot=document.getElementById("x98-boot");
const x98Entry=document.getElementById("app");
if(x98Boot)x98Entry.inert=true;
const bootLimit=setTimeout(finishX98Boot,5000);
function finishX98Boot(){
    clearTimeout(bootLimit);
    window.removeEventListener("keydown",skipX98Boot);
    x98Entry.inert=false;
    x98Boot?.remove();
    x98Boot=null;
}
function skipX98Boot(event){if(event.key==="Escape"||event.key==="Tab")finishX98Boot()}
window.addEventListener("keydown",skipX98Boot);
function useX98Boot(reading){
    const initializing=x98Boot&&(v.isLoading||v.isInitializingDevice||reading);
    const prompt=x98Boot&&(v.isShowDeviceRecoveryPage||v.isShowFirmwareUpgradeSuccessDialogBeforeWelcomePage||v.isShowLogInOrRegisterPopUp);
    h.useLayoutEffect(()=>{
        if(!x98Boot)return;
        if(prompt){finishX98Boot();return}
        if(initializing)return;
        const settle=setTimeout(()=>{
            if(document.querySelector(".x98-device-nav,.x98-welcome")||!isX98ProfileDevice())finishX98Boot();
        },90);
        return()=>clearTimeout(settle);
    },[initializing,prompt]);
}
function x98LoadingLabel(text){
    const language=v.languageCode;
    const localized=language==="pt"||language==="en";
    if(typeof text==="string"&&text.trim()&&(!localized||!/\p{Script=Han}/u.test(text)))return text;
    return language==="pt"?"Carregando…":language==="en"?"Loading…":text||"加载中...";
}
function X98Load({text,shouldLockScreen}){
    return d.jsxs("div",{className:"x98-load"+(shouldLockScreen?" x98-load-cover":""),role:"status",children:[
        d.jsx("div",{className:"x98-loading-track","aria-hidden":true}),
        d.jsx("span",{children:x98LoadingLabel(text)})
    ]})
}
function addProfileX98Locale(){
    if(!v.languageOptions.some(option=>option.languageCode==="pt")){
        v.languageOptions.push({configLanguageValue:"葡萄牙语",languageCode:"pt",displayText:ti("pt"),enabled:true,default:false});
    }
}
function compactX98EmptyLabel(labels){
    return v.languageCode==="pt"?"Sem seleção":labels.未选择按键;
}
const x98LightingRequests=new WeakMap();
const x98RestoreRequests=new WeakMap();
const x98SnapshotRequests=new WeakMap();
const x98ReportedRates=new WeakMap();
const x98RateListeners=new Set();
function subscribeX98Rate(notify){
    x98RateListeners.add(notify);
    return ()=>x98RateListeners.delete(notify);
}
function formatX98Rate(rate,pt){
    return rate.toLocaleString(pt?"pt-BR":"en-US")+" Hz";
}
const x98RequestedRates=new WeakMap();
const x98RateCodes=[8000,4000,2000,1000,500,250,125];
const x98LastRateKey="x98-last-usb-rate-2964";
function readX98LastRateRequest(){
    try{
        const rate=Number(localStorage.getItem(x98LastRateKey));
        if(x98RateCodes.includes(rate))return rate;
    }catch{/* A local preference is optional. */}
}
const x98UsbIntervalReads=new WeakMap();
async function readX98UsbIntervals(device){
    if(window.x98Preview?.transport==="snapshot-only"||!isX98RateDevice(device)||!device.isOnline)return [];
    const previous=x98UsbIntervalReads.get(device);
    if(previous)return previous;
    let pending;
    try{
        const process=window.require("process");
        if(process.platform!=="win32"||!process.env.SystemRoot)return [];
        const exe=window.require("path").join(process.env.SystemRoot,"System32","WindowsPowerShell","v1.0","powershell.exe");
        const command="__X98_USB_INTERVAL_PROBE__";
        pending=new Promise(resolve=>{
            window.require("child_process").execFile(exe,["-NoProfile","-NonInteractive","-EncodedCommand",command],
                {windowsHide:true,timeout:6500,maxBuffer:4096},(error,stdout)=>{
                    if(error||!device.isOnline)return resolve([]);
                    try{
                        const data=JSON.parse(stdout);
                        if(Array.isArray(data)&&data.length<=30&&data.every(n=>Number.isInteger(n)&&n>=1&&n<=16)){
                            return resolve([...new Set(data)].sort((a,b)=>a-b).map(n=>125*2**(n-1)));
                        }
                    }catch{}
                    resolve([]);
                });
        }).catch(()=>[]);
        x98UsbIntervalReads.set(device,pending);
        return await pending;
    }catch{return []}
    finally{if(pending)x98UsbIntervalReads.delete(device)}
}
function formatX98UsbIntervals(intervals,pt,details=true){
    const number=new Intl.NumberFormat(pt?"pt-BR":"en-US",{maximumFractionDigits:2});
    return intervals.map(us=>{
        const period=number.format(us)+" µs";
        return details?period+" ("+number.format(1000000/us)+(pt?" intervalos/s)":" intervals/s)"):period;
    }).join(" / ")||(pt?"Indisponível":"Unavailable");
}
function x98RateSummary(device){
    const confirmed=readX98ConfiguredRate(device);
    const sent=device?.isOnline?x98ReportedRates.get(device)?.unconfirmed:undefined;
    if(confirmed!==undefined)return {label:"Taxa confirmada pelo teclado",value:formatX98Rate(confirmed,true),hint:"Taxa USB global · Vale para todos os slots."};
    if(sent)return {label:"Taxa solicitada",value:formatX98Rate(sent,true),hint:"O teclado não confirmou se está usando essa taxa."};
    const last=device?.isOnline?readX98LastRateRequest():undefined;
    if(last)return {label:"Último pedido neste PC",value:formatX98Rate(last,true),hint:"Taxa atual sem confirmação do teclado."};
    return {label:"Taxa USB global",value:"Não confirmada",hint:"O teclado não informou qual taxa está usando."};
}
function formatX98RateDiagnostics(device,intervals){
    const confirmed=readX98ConfiguredRate(device);
    const sent=device?.isOnline?x98ReportedRates.get(device)?.unconfirmed:undefined;
    const last=device?.isOnline?readX98LastRateRequest():undefined;
    const lines=[];
    lines.push("Taxa USB global · Vale para todos os slots.");
    if(sent)lines.push("Taxa solicitada: "+formatX98Rate(sent,true));
    else if(last)lines.push("Último pedido neste PC: "+formatX98Rate(last,true));
    lines.push("Taxa confirmada pelo teclado: "+(confirmed===undefined?"sem confirmação":formatX98Rate(confirmed,true)));
    if(sent===8000)lines.push("O código de 8.000 Hz também aparece quando o teclado devolve a própria consulta.");
    lines.push("Intervalo USB: "+(intervals?formatX98UsbIntervals(intervals,true):"Lendo o hub…"));
    if(intervals?.length)lines.push("O intervalo indica a frequência das consultas USB. A taxa efetiva de envio das teclas não foi medida.");
    return lines;
}
function isX98RateDevice(device){
    return Number(device?.deviceType?.id)===2964&&device.deviceType.connect==="usb";
}
async function readX98ReportRate(dev,device=dev){
    const command=0x83;
    if(window.x98Preview?.transport==="snapshot-only"||dev.FEA_CMD_GET_REPORT!==command)return;
    try{
        if(isX98RateDevice(device)&&device.deviceType.version?.usb===0x0502){
            // V502 replaces the rate byte, leaving the request checksum intact.
            // Two distinct markers distinguish an 8,000 Hz reply from an echo or a stale reply.
            let rate;
            for(const marker of [0x5a,0xa5]){
                const packet=new Uint8Array([command,0,marker,0,0,0,0,0]);
                const reply=await dev.commonMsg(packet,xs.Bit7);
                const checksum=(0xff-command-marker)&0xff;
                if(reply?.length!==64||reply[0]!==command||reply[1]!==0||
                    reply[7]!==checksum||reply.slice(3,7).some(Boolean)||reply.slice(8).some(Boolean))return;
                const current=x98RateCodes[reply[2]];
                if(current===undefined||(rate!==undefined&&rate!==current))return;
                rate=current;
            }
            return rate;
        }
        const packet=new Uint8Array(8);
        packet[0]=command;
        const reply=await dev.commonMsg(packet,xs.Bit7);
        if(reply?.length!==64||reply[0]!==command)return;
        // Other firmware versions still use the original query, where 0 can be an echo.
        if(reply[2]===0)return;
        return x98RateCodes[reply[2]];
    }catch{/* Reading the rate is optional for this firmware. */}
}
function setX98ReportedRate(driver,rate,unconfirmed){
    // Only a verified readback can feed backups, restores and the selected option.
    x98ReportedRates.set(driver.dj,{confirmed:rate,unconfirmed});
    driver.prevReportRate=rate;
    driver.dj.其他设置.reportRate=rate;
    for(const notify of x98RateListeners)notify();
}
function readX98ConfiguredRate(device){
    const rate=device?.其他设置?.reportRate;
    return device?.isOnline&&x98ReportedRates.get(device)?.confirmed===rate?rate:undefined;
}
function requestX98RateChange(device,rate){
    if(window.x98Preview?.transport==="snapshot-only"||!isX98RateDevice(device)||!device.isOnline||rate===readX98ConfiguredRate(device)||
        !x98RateCodes.includes(rate))return;
    x98RequestedRates.set(device,rate);
}
async function applyX98RequestedRate(driver){
    const device=driver.dj,rate=x98RequestedRates.get(device);
    if(rate===undefined)return;
    x98RequestedRates.delete(device);
    if(window.x98Preview?.transport==="snapshot-only"||!device.isOnline||v.getCurrentDevice()!==device||
        rate===readX98ConfiguredRate(device))return;
    let sent=false,confirmed;
    try{
        sent=await driver.dev.setReportRate(rate);
        if(sent)try{localStorage.setItem(x98LastRateKey,String(rate))}catch{/* The hardware request already completed. */}
        if(sent&&device.isOnline&&v.getCurrentDevice()===device)confirmed=await readX98ReportRate(driver.dev,device);
    }catch{/* Leave the rate unconfirmed after a failed or interrupted request. */}
    if(!device.isOnline||v.getCurrentDevice()!==device||window.x98Preview?.transport==="snapshot-only"){
        setX98ReportedRate(driver,undefined);
        return;
    }
    setX98ReportedRate(driver,confirmed,sent&&confirmed===undefined?rate:undefined);
    if(confirmed===rate)return;
    const pt=v.languageCode==="pt",requested=formatX98Rate(rate,pt);
    if(!sent){
        xe.error(pt?"Falha ao enviar o pedido de "+requested+".":"Failed to send the "+requested+" request.",v.toastOptions);
    }else if(confirmed===undefined){
        xe.info(pt?"Pedido de "+requested+" enviado.":requested+" requested.",v.toastOptions);
    }else{
        const actual=formatX98Rate(confirmed,pt);
        xe.error(pt?"Você pediu "+requested+", mas o teclado informou "+actual+".":
            "Requested "+requested+", but the keyboard reported "+actual+".",v.toastOptions);
    }
}
function x98KeyLabel(identity){
    if(typeof identity!=="number")return String(identity);
    if(identity>=4&&identity<=29)return String.fromCharCode(65+identity-4);
    if(identity>=30&&identity<=39)return String((identity-29)%10);
    const common={40:"Enter",41:"Esc",42:"Backspace",43:"Tab",44:"Space",79:"→",80:"←",81:"↓",82:"↑"};
    if(common[identity])return common[identity];
    const name=rm[identity];
    return typeof name==="string"&&name!==String(identity)?name:"HID "+identity;
}
function requestX98Snapshot(device,index,progress){
    if(Number(device?.deviceType?.id)!==2964||device.deviceType.connect!=="usb"||!device.isOnline){
        return Promise.reject(new Error("Conecte o X98 HE por USB para ler o slot."));
    }
    if(x98SnapshotRequests.has(device)||x98RestoreRequests.has(device)||x98LightingRequests.has(device)){
        return Promise.reject(new Error("Aguarde a operação USB em andamento."));
    }
    return new Promise((resolve,reject)=>{
        const request={index,resolve,reject,progress,started:false,expired:false};
        request.timeout=setTimeout(()=>{
            request.expired=true;
            if(!request.started)x98SnapshotRequests.delete(device);
            reject(new Error("O X98 HE não confirmou a leitura do slot a tempo."));
        },16000);
        x98SnapshotRequests.set(device,request);
    });
}
function assertX98SnapshotSlot(device,request){
    if(request.expired||!device.isOnline||v.getCurrentDevice()!==device||device.KB改键设置.当前按键层!==request.index){
        throw new Error("O teclado ou o slot mudou durante a leitura.");
    }
}
// Some native readers fill missing USB packets with zeroes. Never archive those buffers.
async function readX98Packets(dev,command,minPackets,maxPackets,read){
    const native=dev.commonMsg;
    if(!Number.isInteger(command)||typeof native!=="function")throw new Error("O driver não expôs a leitura USB verificável.");
    let count=0,invalid=false;
    dev.commonMsg=async function(packet,...args){
        const matches=packet[0]===command;
        const reply=await native.call(this,packet,...args);
        if(matches){
            count++;
            if(reply?.length!==64)invalid=true;
        }
        return reply;
    };
    try{
        const value=await read();
        if(invalid||count<minPackets||count>maxPackets)throw new Error("O teclado não retornou todos os pacotes USB esperados.");
        return value;
    }finally{
        dev.commonMsg=native;
    }
}
function readX98Magnetic(dev){
    return readX98Packets(dev,dev.FEA_CMD_GET_MULTI_MAGNETISM,14,44,()=>dev.getMultiMagnetismInfo());
}
async function processX98Snapshot(driver){
    const device=driver.dj, request=x98SnapshotRequests.get(device);
    if(device.deviceType?.id===2964&&device.deviceType.version?.usb===0x0502&&
        driver.dev?.defaultMatrix?.length===512&&!x98TravelMaps.has(device)){
        const positions=new Map();
        for(let i=0;i<128;i++){
            const hid=Zi.matrixToHid(driver.dev.defaultMatrix.slice(i*4,i*4+4));
            const code=hid&&ue.hidCodeMapHtmlCode(hid);
            if(code)positions.set(code,i);
        }
        x98TravelMaps.set(device,positions);
    }
    if(!request||request.started||device.按键修改动作||
        device.读取设备状态事件!=="none_调用结束"||device.恢复默认状态事件!=="none_调用结束")return;
    request.started=true;
    const {index}=request, dev=driver.dev;
    try{
        await observeX98Step(request,"identify",async()=>{
            assertX98SnapshotSlot(device,request);
            if(await dev.getCurrentProfile()!==index)throw new Error("O teclado não confirmou o slot ativo.");
        });
        const layers=await observeX98Step(request,"mapping",async()=>{
            const result=[];
            for(let layer=0;layer<4;layer++){
                assertX98SnapshotSlot(device,request);
                const configs=await readX98Packets(dev,dev.FEA_CMD_GET_KEYMATRIX,8,8,()=>dev.getKeyConfig(index,layer));
                if(!Array.isArray(configs)||configs.length>102)throw new Error("Leitura incompleta na camada "+(layer+1)+".");
                result.push(configs);
            }
            return result;
        });
        assertX98SnapshotSlot(device,request);
        const magnetic=await observeX98Step(request,"magnetic",async()=>{
            const modes=await readX98Magnetic(dev);
            if(!Array.isArray(modes)||!modes.length||modes.length>128){
                throw new Error("O teclado não retornou a tabela magnética.");
            }
            return x98PhysicalModes(dev,modes);
        });
        const reportRate=await readX98ReportRate(dev,device);
        if(await dev.getCurrentProfile()!==index)throw new Error("O slot mudou durante a leitura.");
        assertX98SnapshotSlot(device,request);
        setX98ReportedRate(driver,reportRate);
        request.resolve({value:layers[0],configValuesForAllSonProfiles:layers,magnetismModes:magnetic,reportRate});
    }catch(error){
        request.reject(error);
    }finally{
        clearTimeout(request.timeout);
        x98SnapshotRequests.delete(device);
    }
}
async function observeX98Step(request,phase,action){
    const start=performance.now();
    try{
        const result=await action();
        request.progress?.(phase,phase==="mapping"&&request.mappingUnverified?"accepted":"ok",performance.now()-start);
        return result;
    }catch(error){
        request.progress?.(phase,request.mayHaveWritten?"unknown":"failed",performance.now()-start);
        throw error;
    }
}
function requestX98Restore(device,index,profile,progress,expect){
    if(Number(device?.deviceType?.id)!==2964||!Number.isInteger(index)||index<0||index>=4)return Promise.reject(new Error("Selecione um slot do X98 HE."));
    if(device.deviceType.connect!=="usb"||!device.isOnline)return Promise.reject(new Error("Conecte o X98 HE por USB para restaurar."));
    if(x98RestoreRequests.has(device)||x98SnapshotRequests.has(device)||x98LightingRequests.has(device))return Promise.reject(new Error("Aguarde a operação USB em andamento."));
    return new Promise((resolve,reject)=>{
        const request={index,profile,resolve,reject,progress,expect,started:false,expired:false,mayHaveWritten:false};
        request.timeout=setTimeout(()=>{
            request.expired=true;
            if(!request.started)x98RestoreRequests.delete(device);
            const message=request.started?"O teclado não confirmou a gravação a tempo. Leia o slot antes de repetir.":"O driver não iniciou a gravação a tempo.";
            reject(Object.assign(new Error(message),{outcomeUnknown:request.mayHaveWritten}));
        },30000);
        x98RestoreRequests.set(device,request);
    });
}
// The X98 transport includes reserved matrix entries (HID 0). They aren't keys:
// the last two top-dead-zone bytes, for example, change between reads.
function x98PhysicalModes(dev,modes){
    if(!Array.isArray(modes)||!dev.defaultMatrix?.length||dev.defaultMatrix.length%4)throw new Error("Matriz magnética indisponível.");
    const keys=modes.filter(key=>key.original!==0);
    const expected=new Set(),counts=new Map();
    for(let i=0;i<dev.defaultMatrix.length;i+=4){
        // Mirror getMultiMagnetismInfo (extended HIDs are packed 32-bit values).
        const [a,b,c,d]=dev.defaultMatrix.slice(i,i+4);
        const hid=a===0&&b===0&&d===0?c:(a<<24|b<<16|c<<8|d);
        if(hid===0)continue;
        const index=counts.get(hid)??0;
        expected.add(hid+":"+index);
        counts.set(hid,index+1);
    }
    if(!keys.length||keys.length!==expected.size||!keys.every(key=>expected.delete(key.original+":"+key.index))){
        throw new Error("A leitura magnética não identificou todas as teclas físicas do X98 HE.");
    }
    return keys;
}
function x98FactorySlotProfile(dev,modes){
    const keys=x98PhysicalModes(dev,modes);
    const base=Zi.matrixToConfigs(dev.defaultMatrix,dev.defaultMatrix);
    const empty=Zi.matrixToConfigs(dev.defaultMatrix,new Array(dev.defaultMatrix.length).fill(0));
    const travel=dev.deviceType.other?.travelSetting?.travel;
    const magnetismModes=keys.map(({original,index,轴体})=>({
        original,index,轴体,mode:"normal",option:"normal",travel:travel?.downDefault??2,liftTravel:travel?.default??2.8,
        deadZoneTravel:.3,topDeadZoneTravel:dev.get支持顶部死区?.()===false?undefined:.3,
        fire:false,firePressTravel:0,fireLiftTravel:0
    }));
    // Prefer a stable readback taken immediately after a confirmed hardware reset.
    const firmware=dev.deviceType.version?.usb;
    if(firmware){
        try{
            const ref=JSON.parse(localStorage.getItem("x98-factory-light-2964"));
            if(ref?.firmware===firmware && Array.isArray(ref.magnetic)){
                const recorded=x98PhysicalModes(dev,ref.magnetic);
                const fields=["travel","liftTravel","deadZoneTravel","topDeadZoneTravel"];
                const valid=recorded.every((key,i)=>key.option==="normal"&&key.fire===false&&
                    key.original===keys[i].original&&key.index===keys[i].index&&key.轴体===keys[i].轴体&&
                    fields.every(field=>magnetismModes[i][field]===undefined||
                        (Number.isFinite(key[field])&&key[field]>=0&&key[field]<=5)));
                if(valid)for(const [i,key] of recorded.entries()){
                    for(const field of fields)if(magnetismModes[i][field]!==undefined)magnetismModes[i][field]=key[field];
                }
            }
        }catch{/* Older installations have no factory capture. */}
    }
    return {value:base,configValuesForAllSonProfiles:[base,empty,empty,empty],magnetismModes};
}
function verifyX98Magnetic(dev,expected,readback){
    const actual=new Map(x98PhysicalModes(dev,readback).map(mode=>[mode.original+":"+mode.index,mode]));
    const fields={travel:"acionamento",liftTravel:"retorno",deadZoneTravel:"zona morta",
        topDeadZoneTravel:"zona morta superior",firePressTravel:"pressão RT",fireLiftTravel:"retorno RT"};
    for(const saved of expected){
        if(saved.original===0)continue;
        const got=actual.get(saved.original+":"+saved.index);
        const fail=field=>{throw new Error("Tecla "+x98KeyLabel(saved.original)+" (HID "+saved.original+") sem confirmação de "+field+".")};
        if(!got||got.option!==saved.option)fail("modo");
        if(typeof saved.fire==="boolean"&&Boolean(got.fire)!==saved.fire)fail("Rapid Trigger");
        for(const [field,label] of Object.entries(fields)){
            if(typeof saved[field]!=="number")continue;
            if(field==="topDeadZoneTravel"&&dev.get支持顶部死区?.()===false)continue;
            if(!Number.isFinite(got[field])||Math.abs(got[field]-saved[field])>.011)fail(label);
        }
    }
}
async function x98RestoreExpectation(dev,layers,modes){
    const expectedLayers=[];
    for(const {configs} of layers){
        const matrix=await dev._configsToMatrix?.(configs);
        if(!matrix?.length){
            expectedLayers.push(configs);
            continue;
        }
        const macros=new Map(configs.filter(key=>key.type==="ConfigMacro").map(key=>[key.macroIndex,key]));
        expectedLayers.push(Zi.matrixToConfigs(dev.defaultMatrix,matrix).map(key=>{
            if(key.type!=="ConfigMacro")return key;
            const macro=macros.get(key.macroIndex);
            if(!macro)throw new Error("O plano da gravação não identificou uma macro.");
            return {...key,macro:macro.macro.filter(event=>event.type!=="delay" || event.value!==0),
                repeatCount:macro.repeatCount&0xffff};
        }));
    }
    if(!modes)return {layers:expectedLayers};
    const scale=dev.get磁轴行程步进倍数?.();
    const travel=value=>scale>0?Math.trunc((value??0)*scale)/scale:value??0;
    const fireActive=modes.some(key=>key.fire);
    const magnetismModes=modes.filter(key=>key.original!==0).map(key=>{
        const {original,index,option}=key;
        const mode={original,index,mode:"normal",option,fire:!!key.fire,
            firePressTravel:fireActive?travel(key.firePressTravel):0,
            fireLiftTravel:fireActive?travel(key.fireLiftTravel):0,
            轴体:dev.支持更换轴体?key.轴体:undefined};
        if(option==="normal"||option==="snap"){
            Object.assign(mode,{travel:travel(key.travel),liftTravel:travel(key.liftTravel),deadZoneTravel:travel(key.deadZoneTravel),
                topDeadZoneTravel:dev.get支持顶部死区?.()?travel(key.topDeadZoneTravel):undefined});
        }
        if(option==="snap")Object.assign(mode,{bindKeyOriginal:key.bindKeyOriginal,bindKeyIndex:key.bindKeyIndex??0});
        if(option==="dks")Object.assign(mode,{dynamicTravel:travel(key.dynamicTravel),triggerModes:key.triggerModes??[0,0,0,0]});
        if(option==="mt")mode.mt_time=Math.trunc((key.mt_time??0)/10)*10;
        return mode;
    });
    return {layers:expectedLayers,magnetismModes};
}
async function processX98Restore(driver){
    const device=driver.dj;
    const request=x98RestoreRequests.get(device);
    if(!request||request.started||device.按键修改动作||
        device.读取设备状态事件!=="none_调用结束"||device.恢复默认状态事件!=="none_调用结束")return;
    request.started=true;
    const {index}=request;
    let {profile}=request, currentModes, currentRate;
    const dev=driver.dev;
    const checkSlot=()=>{
        if(request.expired||v.getCurrentDevice()!==device||!device.isOnline||device.KB改键设置.当前按键层!==index){
            throw new Error("O teclado ou o slot mudou durante a restauração.");
        }
    };
    try{
        await observeX98Step(request,"identify",async()=>{
            checkSlot();
            if(await dev.getCurrentProfile()!==index)throw new Error("O teclado não confirmou o slot selecionado.");
        });
        if(profile?.reportRate){
            if(!x98RateCodes.includes(profile.reportRate))throw new Error("A taxa USB salva neste perfil é incompatível com o X98 HE.");
            currentRate=await readX98ReportRate(dev,device);
            checkSlot();
            setX98ReportedRate(driver,currentRate);
            if(currentRate===undefined)throw new Error("O teclado não confirmou a taxa USB atual.");
        }
        if(profile===null){
            currentModes=await observeX98Step(request,"magneticPlan",()=>readX98Magnetic(dev));
            profile=x98FactorySlotProfile(dev,currentModes??[]);
        }
        const layers=[profile.value,...profile.configValuesForAllSonProfiles.slice(1,4)].map((configs,sonProfile)=>({
            profile:index,sonProfile,configs:structuredClone(configs)
        }));
        const occupied=new Set(driver.___getOtherCpMacroIDList(index,false));
        for(const {configs} of layers){
            for(const key of configs){
                if(key.type!=="ConfigMacro")continue;
                let id=0;
                while(occupied.has(id))id++;
                if(id>=driver.maxMacro)throw new Error("Não há espaço para todas as macros deste perfil.");
                key.macroIndex=id;
                occupied.add(id);
            }
        }
        let modes;
        if(profile.magnetismModes.length){
            modes=await observeX98Step(request,"magneticPlan",async()=>{
                checkSlot();
                const saved=new Map(profile.magnetismModes.filter(key=>key.original!==0).map(mode=>[mode.original+":"+mode.index,mode]));
                const current=currentModes??await readX98Magnetic(dev);
                if(!Array.isArray(current)||!current.length)throw new Error("Não foi possível ler os ajustes magnéticos do teclado.");
                const available=new Set(x98PhysicalModes(dev,current).map(mode=>mode.original+":"+mode.index));
                if([...saved.keys()].some(key=>!available.has(key)))throw new Error("O mapa magnético do backup não corresponde ao teclado conectado.");
                return current.map(mode=>saved.get(mode.original+":"+mode.index)??mode);
            });
        }
        if(request.expect)await request.expect(await x98RestoreExpectation(dev,layers,modes));
        await observeX98Step(request,"mapping",async()=>{
            for(const layer of layers){
                checkSlot();
                if(await dev.getCurrentProfile()!==index)throw new Error("O slot mudou antes de gravar a camada "+(layer.sonProfile+1)+".");
                checkSlot();
                request.mayHaveWritten=true;
                if(!await dev.setKeyConfig(layer.configs,index,layer.sonProfile)){
                    throw new Error("O teclado recusou a gravação de uma camada de teclas.");
                }
                request.progress?.("mapping"+(layer.sonProfile+1),"accepted",0);
            }
            request.mappingUnverified=typeof dev._getKeyMatrix!=="function"||typeof dev._configsToMatrix!=="function";
            if(!request.mappingUnverified){
                for(const layer of layers){
                    checkSlot();
                    const expected=await dev._configsToMatrix(layer.configs);
                    const actual=await readX98Packets(dev,dev.FEA_CMD_GET_KEYMATRIX,8,8,()=>dev._getKeyMatrix(index,layer.sonProfile));
                    if(!expected?.length||!actual||expected.some((value,i)=>value!==actual[i])){
                        throw new Error("O teclado devolveu mapeamentos diferentes na camada "+(layer.sonProfile+1)+".");
                    }
                    request.progress?.("mapping"+(layer.sonProfile+1),"ok",0);
                }
            }
        });
        if(modes){
            await observeX98Step(request,"magnetic",async()=>{
                checkSlot();
                if("上一笔的磁轴数据" in dev)dev.上一笔的磁轴数据={};
                if(await dev.getCurrentProfile()!==index)throw new Error("O teclado mudou de slot antes da gravação magnética.");
                checkSlot();
                if(!await dev.setMultiMagnetismInfo(modes))throw new Error("O teclado recusou os ajustes magnéticos.");
                const readback=await readX98Magnetic(dev);
                checkSlot();
                if(await dev.getCurrentProfile()!==index)throw new Error("O slot mudou durante a conferência magnética.");
                verifyX98Magnetic(dev,profile.magnetismModes,readback);
                modes=readback;
            });
        }
        checkSlot();
        if(profile.reportRate){
            await observeX98Step(request,"rate",async()=>{
                checkSlot();
                if(currentRate===profile.reportRate)return;
                request.mayHaveWritten=true;
                setX98ReportedRate(driver,undefined);
                if(!await dev.setReportRate(profile.reportRate)){
                    throw new Error("A taxa de atualização não foi confirmada.");
                }
                const confirmed=await readX98ReportRate(dev,device);
                checkSlot();
                setX98ReportedRate(driver,confirmed);
                if(confirmed!==profile.reportRate)throw new Error("A taxa de atualização não foi confirmada.");
            });
        }
        driver.___存储按键信息(layers,modes?[{profile:index,modes}]:[],[]);
        await driver.___获取所有按键信息(index);
        request.resolve();
    }catch(error){
        if(request.mayHaveWritten){
            request.reject(Object.assign(new Error(error.message+" Confira o slot por USB antes de repetir."),{outcomeUnknown:true}));
        }else request.reject(Object.assign(error,{outcomeUnknown:false}));
    }
    finally{
        clearTimeout(request.timeout);
        x98RestoreRequests.delete(device);
    }
}
function requestX98Lighting(device,index,lighting,layer){
    if(window.x98Preview?.transport==="snapshot-only")return Promise.reject(new Error("Iluminação bloqueada na prévia protegida."));
    if(Number(device?.deviceType?.id)!==2964||device.deviceType.connect!=="usb"||!device.isOnline){
        return Promise.reject(new Error("Conecte o X98 HE por USB para acessar a iluminação."));
    }
    if(x98LightingRequests.has(device)||x98SnapshotRequests.has(device)||x98RestoreRequests.has(device))return Promise.reject(new Error("Aguarde a operação USB em andamento."));
    return new Promise((resolve,reject)=>{
        const timeout=setTimeout(()=>{
            const request=x98LightingRequests.get(device);
            if(request&&!request.started)x98LightingRequests.delete(device);
            reject(new Error("O teclado não confirmou a operação de iluminação. Confira o efeito atual antes de repetir."));
        },12000);
        x98LightingRequests.set(device,{index,lighting,layer,resolve,reject,timeout,started:false});
    });
}
async function applyX98LightEffect(device,type,draft){
    if(window.x98Preview?.transport==="snapshot-only"||device!==v.getCurrentDevice()||!device?.isOnline||
        device.其他设置?.省电模式是否开启||!draft)throw new Error("O teclado está indisponível para aplicar o efeito.");
    if(device.deviceType.connect!=="usb"){
        const target=device.light.data[type];
        if(!target)throw new Error("O efeito selecionado não está disponível.");
        for(const key of ["亮度_value","速度_value","option_value"])target[key]=draft[key];
        device.light.lightType=type;
        return false;
    }
    const index=x98ConfirmedSlots.get(device);
    if(!Number.isInteger(index))throw new Error("Aguarde o teclado confirmar o slot ativo.");
    await requestX98Lighting(device,index,{type,bright:draft.亮度_value??0,speed:draft.速度_value??0,
        rgb:draft.color_value??0,dazzle:draft.color_type==="炫彩",option:draft.option_value??0});
    return true;
}
const x98SlotLightingKey="attackshark-x98he-slot-lighting-v1";
const x98FactoryPending=new WeakMap();
async function trackX98Reset(driver,send){
    x98FactoryPending.delete(driver.dj);
    const result=await driver.dev.reset(send);
    if(send&&result===true&&Number(driver.dj.deviceType.id)===2964)x98FactoryPending.set(driver.dj,Date.now()+20000);
    return result;
}
const x98ConfirmedSlots=new WeakMap();
const x98LightingSlots=new WeakMap();
const x98ProfileChangedAt=new WeakMap();
const x98LightFields=["type","bright","speed","rgb","dazzle","option"];
window.addEventListener("attackshark-x98he-reset",({detail:device})=>{
    x98LightingSlots.delete(device);
    localStorage.removeItem(x98SlotLightingKey);
});
function readX98SlotLighting(){
    try{
        const saved=JSON.parse(localStorage.getItem(x98SlotLightingKey));
        return Array.isArray(saved)&&saved.length===4?saved:[null,null,null,null];
    }catch{return [null,null,null,null]}
}
function saveX98SlotLighting(index,lighting,initialize=false){
    const slots=readX98SlotLighting();
    slots[index]=lighting;
    localStorage.setItem(x98SlotLightingKey,JSON.stringify(initialize?slots.map(entry=>entry??lighting):slots));
}
function isX98LightingSlot(device,index){
    return device===v.getCurrentDevice()&&device?.isOnline&&device.deviceType.connect==="usb"&&
        x98ConfirmedSlots.get(device)===index&&device.KB改键设置.当前按键层===index&&
        device.恢复默认状态事件==="none_调用结束"&&device.读取设备状态事件==="none_调用结束";
}
async function verifyX98LightingSlot(driver,index){
    if(!isX98LightingSlot(driver.dj,index)||await driver.dev.getCurrentProfile()!==index||!isX98LightingSlot(driver.dj,index)){
        const error=new Error("O teclado ou o slot ativo mudou durante a operação de iluminação.");
        error.code="X98_LIGHTING_CONTEXT_CHANGED";
        throw error;
    }
}
async function snapshotX98Lighting(dev,effect){
    if(!effect)throw new Error("O teclado não retornou o estado do RGB.");
    if(effect.type!=="LightUserPicture")return effect;
    const picture=await readX98LightPicture(dev,effect.option);
    const confirmation=await readX98LightPicture(dev,effect.option);
    if(JSON.stringify(picture)!==JSON.stringify(confirmation))throw new Error("As duas leituras da pintura retornaram cores diferentes.");
    return {...effect,picture};
}
async function writeX98Lighting(driver,index,settings){
    const {dev,dj:device}=driver;
    await verifyX98LightingSlot(driver,index);
    if(settings.type!=="LightOff"&&!device.deviceType.lightLayout.types.some(mode=>mode.type===settings.type)){
        throw new Error("O firmware não reconhece o efeito RGB deste perfil.");
    }
    const {picture,...effect}=settings;
    if(picture){
        const before=await readX98LightPicture(dev,effect.option);
        if(before.length!==picture.length||before.some((key,i)=>key.hid!==picture[i].hid||key.index!==picture[i].index)){
            throw new Error("A pintura por tecla não corresponde ao layout conectado.");
        }
        if(before.some((key,i)=>key.rgb!==picture[i].rgb)){
            await verifyX98LightingSlot(driver,index);
            const accepted=await dev.setLightPic(picture,effect.option);
            await verifyX98LightingSlot(driver,index);
            if(!accepted)throw new Error("O teclado recusou a gravação da pintura.");
            if(JSON.stringify(await readX98LightPicture(dev,effect.option))!==JSON.stringify(picture)){
                throw new Error("As cores retornadas pelo teclado diferem da pintura salva.");
            }
        }
    }
    const fields=effect.type==="LightOff"?["type"]:x98LightFields;
    const actual=await dev.getLightSetting();
    if(!actual)throw new Error("O teclado não retornou o estado do RGB.");
    let confirmed=actual;
    if(fields.some(key=>actual[key]!==effect[key])){
        await verifyX98LightingSlot(driver,index);
        let accepted=false;
        await driver.___checkChanges(actual,effect,async()=>{
            accepted=isX98LightingSlot(device,index)&&Boolean(await dev.setLightSetting(effect));
            if(accepted)await driver.getLight();
        });
        if(!accepted){
            await verifyX98LightingSlot(driver,index);
            throw new Error("O teclado recusou o efeito RGB.");
        }
        confirmed=await dev.getLightSetting();
    }else if(x98LightFields.some(key=>driver.prevLight?.[key]!==actual[key])||device.light.lightType!==actual.type){
        await driver.getLight();
    }
    await verifyX98LightingSlot(driver,index);
    if(!confirmed||fields.some(key=>confirmed[key]!==effect[key])){
        throw new Error("O teclado retornou uma configuração RGB diferente da solicitada.");
    }
    return picture?{...confirmed,picture}:confirmed;
}
async function syncX98SlotLighting(driver){
    const device=driver.dj,index=x98ConfirmedSlots.get(device);
    if(!Number.isInteger(index)||x98LightingSlots.get(device)===index||!isX98LightingSlot(device,index)||device.按键修改动作)return false;
    if(performance.now()-(x98ProfileChangedAt.get(device)??0)<180)return true;
    try{
        const saved=readX98SlotLighting()[index];
        if(saved){
            await writeX98Lighting(driver,index,saved);
        }else{
            await verifyX98LightingSlot(driver,index);
            const lighting=await snapshotX98Lighting(driver.dev,await driver.dev.getLightSetting());
            await verifyX98LightingSlot(driver,index);
            saveX98SlotLighting(index,lighting,true);
            const firmware=device.deviceType.version?.usb;
            if(firmware && x98FactoryPending.get(device)>Date.now()){
                x98FactoryPending.delete(device);
                const check=await snapshotX98Lighting(driver.dev,await driver.dev.getLightSetting());
                await verifyX98LightingSlot(driver,index);
                if(JSON.stringify(lighting)===JSON.stringify(check)){
                    const record={firmware,lighting:check};
                    localStorage.setItem("x98-factory-light-2964",JSON.stringify(record));
                    try{
                        const read=async()=>x98PhysicalModes(driver.dev,await readX98Magnetic(driver.dev));
                        const first=await read();
                        await verifyX98LightingSlot(driver,index);
                        const second=await read();
                        await verifyX98LightingSlot(driver,index);
                        if(JSON.stringify(first)===JSON.stringify(second)&&first.every(key=>key.option==="normal"&&!key.fire)){
                            localStorage.setItem("x98-factory-light-2964",JSON.stringify({...record,magnetic:first}));
                        }
                    }catch{/* A missing magnetic reference leaves the driver's own defaults in use. */}
                }
            }
        }
        x98LightingSlots.set(device,index);
    }catch(error){
        if(error.code!=="X98_LIGHTING_CONTEXT_CHANGED"&&isX98LightingSlot(device,index)){
            x98LightingSlots.set(device,index);
            await driver.getLight().catch(()=>{});
            xe.error("RGB do slot "+(index+1)+": "+error.message,v.toastOptions);
        }
    }
    return true;
}
async function canEditX98SlotLighting(driver,index){
    const device=driver.dj;
    if(!Number.isInteger(index)||device.deviceType.connect!=="usb")return true;
    return isX98LightingSlot(device,index)&&await driver.dev.getCurrentProfile()===index&&isX98LightingSlot(device,index);
}
async function rememberX98SlotLighting(driver,index){
    const device=driver.dj;
    if(!Number.isInteger(index)||x98LightingSlots.get(device)!==index||!isX98LightingSlot(device,index))return;
    try{
        const lighting=await snapshotX98Lighting(driver.dev,await driver.dev.getLightSetting());
        await verifyX98LightingSlot(driver,index);
        saveX98SlotLighting(index,lighting);
    }catch(error){
        if(error.code!=="X98_LIGHTING_CONTEXT_CHANGED"&&isX98LightingSlot(device,index))
            xe.error("RGB do slot "+(index+1)+": "+error.message,v.toastOptions);
    }
}
async function writeX98StudioLayer(driver,index,{option,colors,bright}){
    const type="LightUserPicture",draft=driver.dj.light.data[type];
    if(!draft||!driver.dj.deviceType.lightLayout.types.some(mode=>mode.type===type)){
        throw new Error("O teclado não oferece uma camada de cores personalizadas.");
    }
    if(bright!==undefined&&(!Number.isInteger(bright)||bright<0||bright>(draft.亮度_max??4))){
        throw new Error("A intensidade está fora dos níveis aceitos pelo teclado.");
    }
    const before=await readX98LightPicture(driver.dev,option);
    const matched=new Set();
    const picture=before.map(key=>{
        const code=ue.hidCodeMapHtmlCode(key.hid,key.index||undefined);
        if(!colors.has(code))return key;
        matched.add(code);
        return {...key,rgb:colors.get(code)};
    });
    if(!matched.size||[...colors].some(([key,rgb])=>rgb&&!matched.has(key))){
        throw new Error("Há teclas pintadas que não correspondem à camada do teclado.");
    }
    return writeX98Lighting(driver,index,{type,option,picture,
        bright:bright??Math.max(1,draft.亮度_value||draft.亮度_max||4),speed:draft.速度_value??0,
        rgb:draft.color_value??0,dazzle:false});
}
async function processX98Lighting(driver){
    const device=driver.dj,request=x98LightingRequests.get(device);
    if(!request||request.started||device.按键修改动作)return false;
    request.started=true;
    const {index,lighting,layer}=request;
    try{
        await verifyX98LightingSlot(driver,index);
        let actual=layer?await writeX98StudioLayer(driver,index,layer):lighting?await writeX98Lighting(driver,index,lighting):
            await snapshotX98Lighting(driver.dev,await driver.dev.getLightSetting());
        if(lighting&&actual.type==="LightUserPicture"&&!actual.picture)actual=await snapshotX98Lighting(driver.dev,actual);
        await verifyX98LightingSlot(driver,index);
        if(lighting||layer){
            saveX98SlotLighting(index,actual);
            x98LightingSlots.set(device,index);
        }
        request.resolve(actual);
    }catch(error){
        request.reject(error);
    }finally{
        clearTimeout(request.timeout);
        x98LightingRequests.delete(device);
    }
    return true;
}
async function readX98LightPicture(driver,layer){
    if(!Number.isInteger(layer)||layer<0||layer>=5)throw new Error("A camada de pintura indicada pelo teclado é inválida.");
    const native=driver.commonMsg;
    let packets=0;
    let missing=false;
    driver.commonMsg=async function(command,...args){
        const reply=await native.call(this,command,...args);
        if(command[0]===driver.FEA_CMD_GET_USERPIC){
            packets++;
            if(!reply||reply.length!==64)missing=true;
        }
        return reply;
    };
    try{
        const keys=await driver.getLightPic(layer);
        if(packets!==6||missing||!Array.isArray(keys)||!keys.length)throw new Error("O teclado não retornou a pintura completa.");
        return keys.map(({hid,index,rgb})=>({hid,index,rgb})).sort((a,b)=>a.hid-b.hid||a.index-b.index);
    }finally{
        driver.commonMsg=native;
    }
}
async function switchX98Profile(driver,index){
    const device=driver.dj;
    const lighting=device.light.lightType;
    const streamedLighting=lighting==="LightMusicFollow2"||lighting==="LightScreenColor";
    const previous=driver.prev按键层索引;
    device.按键层切换事件="ing_调用中";
    try{
        if(streamedLighting)await Me.stopLight(device.deviceType);
        try{await driver.dev.setCurrentProfile(index)}catch(error){
            console.warn("O comando de troca de perfil falhou.",error);
        }
        let confirmed=await driver.dev.getCurrentProfile();
        if(confirmed!==index&&device.isOnline)confirmed=await driver.dev.getCurrentProfile();
        if(!device.isOnline)throw new Error("O teclado foi desconectado durante a troca.");
        if(!Number.isInteger(confirmed)||confirmed<0||confirmed>3){
            throw new Error("O X98 HE não retornou o slot ativo. Reconecte o teclado e tente novamente.");
        }
        driver.prev按键层索引=confirmed;
        if(device.KB改键设置.当前按键层===index)device.KB改键设置.当前按键层=confirmed;
        notifyX98Profile(device,confirmed);
        if(confirmed!==index){
            reportX98SlotFailure(device,index,"O teclado confirmou o slot "+(confirmed+1)+". O slot "+(index+1)+" não foi ativado.");
        }
        if(confirmed!==previous){
            try{await driver.___获取所有按键信息(confirmed)}catch(error){
                console.warn("O slot foi confirmado, mas a leitura dos ajustes falhou.",error);
            }
        }
    }catch(error){
        if(device.KB改键设置.当前按键层===index)device.KB改键设置.当前按键层=driver.prev按键层索引;
        reportX98SlotFailure(device,index,error.message||"Não foi possível ler o slot ativo.");
    }finally{
        device.按键层切换事件="none_调用结束";
        if(streamedLighting){
            try{await Me.startLight(device.light.lightType,0,device.deviceType)}catch(error){
                console.warn("Não foi possível retomar o efeito de luz do teclado.",error);
            }
        }
    }
}
function reportX98SlotFailure(device,index,message){
    window.dispatchEvent(new CustomEvent("attackshark-x98he-profile-failed",{detail:{device,index,message}}));
}
function notifyX98Profile(device,index){
    if(Number(device?.deviceType?.id)===2964&&Number.isInteger(index)&&index>=0&&index<4){
        if(x98ConfirmedSlots.get(device)!==index){
            x98ProfileChangedAt.set(device,performance.now());
            x98LightingSlots.delete(device);
        }
        x98ConfirmedSlots.set(device,index);
        window.dispatchEvent(new CustomEvent("attackshark-x98he-profile-confirmed",{detail:{device,index}}));
    }
}
function ProfileX98Device({device}){
    const [notice,setNotice]=h.useState(null);
    const last=h.useRef(null);
    h.useEffect(()=>{
        if(Number(device?.deviceType?.id)!==2964)return;
        let timer;
        const onChange=({detail})=>{
            if(detail.device.deviceType.devAddr!==device.deviceType.devAddr||last.current===detail.index)return;
            last.current=detail.index;
            setNotice({index:detail.index});
            clearTimeout(timer);
            timer=setTimeout(()=>setNotice(null),3600);
        };
        last.current=x98ConfirmedSlots.get(device)??device.KB改键设置?.当前按键层;
        window.addEventListener("attackshark-x98he-profile-confirmed",onChange);
        return()=>{clearTimeout(timer);window.removeEventListener("attackshark-x98he-profile-confirmed",onChange)};
    },[device]);
    if(Number(device?.deviceType?.id)!==2964)return d.jsx(_O,{children:d.jsx(te,{type:"设备型号",text:device?.deviceType?.displayName??""})});
    const pt=v.languageCode==="pt";
    const label=pt?"Perfil":"Profile";
    const name=n=>profileX98LocalLabel(n,`${label} ${n+1}`);
    const transport=device.deviceType.connect==="usb"?"USB":device.deviceType.connect==="24g"?"2,4 GHz":"Bluetooth";
    return d.jsxs("div",{className:"attackshark-device-info",children:[
        d.jsx(X98ProductBoard,{}),
        d.jsx("strong",{children:"X98 HE"}),
        d.jsxs("button",{type:"button",className:"x98-connection","aria-label":"Diagnóstico "+transport,title:"Diagnóstico USB",onClick:event=>{
            event.stopPropagation();
            if(v.宏编辑.isRecord!=="stop"||window.x98Operation||document.querySelector("dialog[open]"))return;
            void openX98UsbDiagnostics(event.currentTarget);
        },"data-online":device.isOnline&&window.x98Preview?.transport!=="snapshot-only",children:[
            d.jsx("i",{"aria-hidden":true}),window.x98Preview?.transport==="snapshot-only"?(pt?"Modo protegido":"Protected mode"):
                device.isOnline?(pt?"Conectado":"Connected")+" ("+transport+")":(pt?"Desconectado":"Disconnected")]}),

        H_.createPortal(d.jsx("div",{className:"x98-profile-announcement",role:"status","aria-live":"polite","aria-atomic":true,children:
            notice!==null&&d.jsxs("div",{className:"attackshark-profile-notice",children:[
                d.jsx("span",{className:"x98-notice-symbol",children:d.jsx(X98Glyph,{icon:"layers",size:20})}),
                d.jsxs("span",{className:"x98-notice-copy",children:[
                    d.jsx("small",{children:pt?"Perfil ativo no teclado":"Active keyboard profile"}),
                    d.jsx("strong",{children:name(notice.index)})
                ]}),
                d.jsx("span",{className:"x98-notice-slot",children:"Slot "+(notice.index+1)})
            ]},notice.index)
        }),document.body)
    ]});
}
function isX98ProfileDevice(){
    return Number(v.getCurrentDevice()?.deviceType?.id)===2964;
}
function ProfileX98DeviceSwitch({type,online,deviceName,onClick,style}){
    return d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(vJ,{type,status:online?"on":"off",deviceName,onClick,style})});
}
function ProfileX98SingleDeviceButton(){
    const label=v.languageCode==="pt"?"Selecionar Attack Shark X98 HE":"Select Attack Shark X98 HE";
    return d.jsx("button",{type:"button",className:"x98-device-button",onClick:()=>{if(v.宏编辑.isRecord==="stop")v.isShowWelcomePage=true},"aria-label":label,"data-x98-tip":label,
        children:d.jsx(X98Glyph,{path:"m6 9 6 6 6-6",size:16})});
}
function ProfileX98Credit({compact=false}={}){
    const url="https://www.kevenvieira.me/";
    return d.jsxs("div",{className:"attackshark-device-credit",children:[
        !compact&&d.jsx("span",{children:"Made by"}),
        d.jsx("a",{href:url,target:"_blank",rel:"noopener noreferrer",onClick:event=>{
            if(!Ct)return;
            const shell=window.require?.("electron")?.shell;
            if(!shell?.openExternal)return;
            event.preventDefault();
            void shell.openExternal(url).catch(error=>console.warn("Não foi possível abrir o site.",error));
        },children:"Keven Vieira"})
    ]});
}
function ProfileX98Action({variant="outline",size="default",...props}){
    return d.jsx("button",{"data-slot":"button","data-variant":variant,"data-size":size,type:"button",...props});
}
const x98LightingCopies={
    pt:{memory:"Memória de iluminação",layerHelp:"Grave a prévia em uma camada ou leia uma camada do teclado.",saveHelp:"O efeito ficará disponível em Meus trabalhos.",close:"Fechar"},
    en:{memory:"Lighting memory",layerHelp:"Write the preview to a layer or read a layer from the keyboard.",saveHelp:"The effect will be available in My Works.",close:"Close"},
    cn:{memory:"灯光存储",layerHelp:"将预览写入一层，或从键盘读取一层。",saveHelp:"灯效将保存在「我的作品」中。",close:"关闭"},
    tw:{memory:"燈光儲存",layerHelp:"將預覽寫入一層，或從鍵盤讀取一層。",saveHelp:"燈效將儲存在「我的作品」中。",close:"關閉"},
    kr:{memory:"조명 메모리",layerHelp:"미리보기를 레이어에 저장하거나 키보드에서 레이어를 읽으세요.",saveHelp:"효과는 내 작품에서 확인할 수 있습니다.",close:"닫기"},
    ru:{memory:"Память подсветки",layerHelp:"Запишите предпросмотр в слой или загрузите слой с клавиатуры.",saveHelp:"Эффект появится в разделе «Мои работы».",close:"Закрыть"},
    jp:{memory:"ライティングメモリ",layerHelp:"プレビューをレイヤーに書き込むか、キーボードからレイヤーを読み込みます。",saveHelp:"エフェクトは「マイ作品」に保存されます。",close:"閉じる"},
    vn:{memory:"Bộ nhớ đèn",layerHelp:"Ghi bản xem trước vào một lớp hoặc đọc một lớp từ bàn phím.",saveHelp:"Hiệu ứng sẽ có trong Tác phẩm của tôi.",close:"Đóng"},
    ua:{memory:"Пам’ять підсвічування",layerHelp:"Запишіть попередній перегляд у шар або зчитайте шар із клавіатури.",saveHelp:"Ефект з’явиться в розділі «Мої роботи».",close:"Закрити"},
    fa:{memory:"حافظهٔ نورپردازی",layerHelp:"پیش‌نمایش را در یک لایه ذخیره کنید یا لایه‌ای را از صفحه‌کلید بخوانید.",saveHelp:"جلوه در بخش «آثار من» در دسترس خواهد بود.",close:"بستن"},
    ar:{memory:"ذاكرة الإضاءة",layerHelp:"احفظ المعاينة في طبقة أو اقرأ طبقة من لوحة المفاتيح.",saveHelp:"سيظهر التأثير في قسم «أعمالي».",close:"إغلاق"}
};
function x98LightingText(code){
    return x98LightingCopies[code]??x98LightingCopies.en;
}
function X98ColorField({label,color,onColor,disabled}){
    const pt=v.languageCode==="pt";
    const id=h.useId(),[draft,setDraft]=h.useState(null);
    const shown=draft??color;
    const valid=/^#?[0-9a-f]{6}$/i.test(shown);
    function update(value){
        if(/^#?[0-9a-f]{6}$/i.test(value))onColor(("#"+value.replace(/^#/,"")).toUpperCase());
    }
    return d.jsxs("div",{className:"x98-color-field",children:[
        d.jsx("label",{htmlFor:id,children:label}),
        d.jsxs("div",{className:"x98-rgb-brush-color",children:[
            d.jsx("input",{type:"color",value:color,"aria-label":(pt?"Abrir seletor de ":"Open picker for ")+label.toLowerCase(),disabled,onChange:event=>{
                setDraft(null);update(event.currentTarget.value);
            }}),
            d.jsx("input",{type:"text",id,value:shown,maxLength:7,autoComplete:"off",spellCheck:false,disabled,
                "aria-invalid":draft!==null&&!valid,
                onChange:event=>{const value=event.currentTarget.value;setDraft(value);update(value)},
                onBlur:()=>setDraft(null),onKeyDown:event=>{
                    if(event.key==="Enter"||event.key==="Escape"){
                        event.preventDefault();event.stopPropagation();setDraft(null);
                    }
                }})
        ]})
    ]});
}
const x98BrushColors=["#FFD634","#A18BFF","#40E3EC","#FC6969"];
const x98PaintBoards=new WeakMap(),x98PaintEditors=new WeakMap();
function x98BindPaintFaces(root,keys){
    if(x98PaintBoards.has(root))return;
    const ink=document.createElementNS("http://www.w3.org/2000/svg","g");
    ink.classList.add("x98-studio-ink");
    ink.setAttribute("aria-hidden","true");
    ink.setAttribute("pointer-events","none");
    const faces=new Map();
    for(const key of keys){
        const face=document.createElementNS(ink.namespaceURI,"rect");
        face.classList.add("x98-paint-face");
        face.dataset.paintKey=key.code;
        face.setAttribute("x",key.x+1.2);
        face.setAttribute("y",key.y+1.2);
        face.setAttribute("width",key.w-2.4);
        face.setAttribute("height",key.h-2.4);
        face.setAttribute("rx","5");
        ink.append(face);
        faces.set(key.code,face);
    }
    root.append(ink);
    x98PaintBoards.set(root,faces);
    const editor=v.state_lightCustomizationPage;
    editor.keyboardSvg=root;
    x98PaintEditors.set(editor,root);
    if(editor.totalFrames[editor.currentIndex])void editor.syncCurrentFrameToKeyboardColors();
    else x98SyncPaintFaces(root);
}
function x98SetPaintInk(face,color){
    const fill="#"+(color&0xffffff).toString(16).padStart(6,"0");
    if(face.getAttribute("fill")===fill)return;
    face.setAttribute("fill",fill);
    face.setAttribute("stroke",fill);
    face.toggleAttribute("data-painted",Boolean(color));
}
function x98SyncPaintFaces(root,code){
    const faces=x98PaintBoards.get(root);
    if(!faces)return false;
    const refresh=(key,face)=>x98SetPaintInk(face,v.keyboardState.keys[key]?.keyColor??0);
    if(code){
        const face=faces.get(code);
        if(face)refresh(code,face);
    }else{
        for(const [key,face] of faces)refresh(key,face);
    }
    return true;
}
function x98SyncPaintEditor(editor){
    const root=x98PaintEditors.get(editor);
    return Boolean(root?.isConnected&&x98SyncPaintFaces(root));
}
function x98PaintFrameInk(root,frame){
    const ink=root.querySelector(".x98-studio-ink");
    if(!ink)return false;
    const colors=new Map(frame.allKey.map(({key,rgb})=>[key,rgb]));
    for(const face of ink.children){
        const rgb=colors.get(face.dataset.paintKey)??0;
        x98SetPaintInk(face,rgb);
        face.setAttribute("fill-opacity",rgb?".16":"0");
        face.setAttribute("stroke-opacity",rgb?"1":"0");
        face.setAttribute("stroke-width","2");
    }
    return true;
}
export{x98BindPaintFaces,x98SyncPaintFaces};
const x98GameCombinationStorage="x98-rgb-game-combinations-v1";
function useX98StudioIntensity(device){
    const [override,setOverride]=h.useState(null);
    const settings=device?.light?.data?.LightUserPicture;
    const max=settings?.亮度_max??0,slot=x98ConfirmedSlots.get(device);
    const current=Number.isInteger(settings?.亮度_value)?settings.亮度_value:max;
    const desired=override&&override.device===device&&override.slot===slot?override.value:current;
    return {max,value:Math.min(max,Math.max(0,desired)),set:value=>setOverride({device,slot,value})};
}
const X98StudioZoneEditor=h.memo(X98ZoneEditor);
function ProfileX98PerKeyPreview({children,brush,intensity}){
    if(!isX98ProfileDevice())return d.jsxs(d.Fragment,{children:[
        d.jsxs("header",{children:[
            d.jsx("h2",{id:"x98-rgb-canvas-title",children:v.languageCode==="pt"?"Pintura por tecla":"Per-key lighting"}),
            d.jsx("p",{children:v.languageCode==="pt"?"Escolha uma cor e clique ou arraste sobre as teclas.":"Choose a color, then click or drag across keys."})
        ]}),
        brush(),children
    ]});
    return d.jsx(X98RgbStudio,{brush,children,intensity});
}
function X98RgbStudio({children,brush,intensity}){
    const panel=h.useRef(null),id=h.useId();
    const pt=v.languageCode==="pt";
    const {editor,games,presets,ready,busy,paint,status,announceClear}=useX98LightPaint();
    const [game,setGame]=h.useState("");
    const [gameColors,setGameColors]=h.useState(()=>{
        try{
            const saved=JSON.parse(localStorage.getItem(x98GameCombinationStorage));
            return Object.fromEntries(games.flatMap(({value})=>{
                const color=saved?.[value]?.color;
                return Number.isInteger(color)&&color>=0&&color<=0xffffff?[[value,{color}]]:[];
            }));
        }catch{return {}}
    });
    h.useEffect(()=>{
        const host=panel.current;
        const clear=()=>{setGame("");announceClear()};
        host.addEventListener("x98-paint-cleared",clear);
        return()=>host.removeEventListener("x98-paint-cleared",clear);
    },[announceClear]);
    h.useEffect(()=>{
        try{localStorage.setItem(x98GameCombinationStorage,JSON.stringify(gameColors))}catch{}
    },[gameColors]);
    async function chooseGame(value,useBrush=false){
        if(!value){setGame("");return}
        const preset=games.find(item=>item.value===value);
        if(!preset||busy)return;
        const color=useBrush?editor.penColor:gameColors[value]?.color??editor.penColor;
        const fill=new Map(preset.keys.map(code=>[code,color]));
        if(!await paint(preset.name,preset.keys,true,fill))return;
        editor.penColor=color;
        editor.penColorPickerOn=false;
        editor.isRandomColor=false;
        setGame(value);
        if(gameColors[value]?.color!==color)setGameColors(previous=>({...previous,[value]:{color}}));
    }
    return d.jsxs("div",{ref:panel,className:"x98-rgb-local-preview",
        style:{"--x98-studio-intensity":intensity.max?intensity.value/intensity.max:1},children:[
            d.jsxs("section",{className:"x98-rgb-editor-stage",children:[
                d.jsxs("header",{className:"x98-rgb-stage-heading",children:[
                    d.jsx("h2",{id:"x98-rgb-canvas-title",children:pt?"Teclado":"Keyboard"}),
                    d.jsx("p",{children:pt?"Clique ou arraste para pintar.":"Click or drag to paint."})
                ]}),
                children,
                d.jsx("div",{className:"x98-rgb-edit-tools",
                    children:brush(d.jsx(X98StudioZoneEditor,{editor,ready,busy,paint,presets}))})
            ]}),
            d.jsxs("aside",{className:"x98-rgb-preview-controls","aria-labelledby":id+"-title",children:[
                d.jsx("h2",{id:id+"-title",children:pt?"Composição":"Composition"}),
                d.jsxs("label",{children:[
                    pt?"Perfil de jogo":"Game preset",
                    d.jsxs("select",{value:game,disabled:!ready||busy,onChange:event=>void chooseGame(event.currentTarget.value),children:[
                        d.jsx("option",{value:"",children:pt?"Manual":"Manual"}),
                        ...games.map(({value,name})=>d.jsx("option",{value,children:name},value))
                    ]})
                ]}),
                game&&editor.penColor!==gameColors[game]?.color&&d.jsx(ProfileX98Action,{
                    disabled:!ready||busy,onClick:()=>void chooseGame(game,true),
                    children:pt?"Repintar perfil com o pincel":"Repaint preset with brush"
                }),
                d.jsxs("div",{className:"x98-light-range x98-rgb-intensity",children:[
                    d.jsxs("div",{className:"x98-light-field-title",children:[
                        d.jsx("label",{htmlFor:id,children:pt?"Intensidade da cor":"Color intensity"}),
                        d.jsx("span",{"aria-hidden":true,children:intensity.value+" / "+intensity.max})
                    ]}),
                    d.jsx("input",{type:"range",id,min:0,max:intensity.max,step:1,value:intensity.value,
                        disabled:!ready||busy||!intensity.max,"aria-describedby":id+"-hint",
                        onChange:event=>intensity.set(Number(event.currentTarget.value))})
                ]}),
                d.jsx("p",{id:id+"-hint",children:pt?"A intensidade é aplicada ao gravar a camada.":"Intensity is applied when you save the layer."}),
                d.jsx("p",{className:"x98-rgb-paint-status",role:"status",children:status})
            ]})
        ]});
}
function ProfileX98RgbBrush({editor,labels,zones}){
    const pt=v.languageCode==="pt",id=h.useId();
    const [clearing,setClearing]=h.useState(false);
    const brush=h.useRef(null);
    const paint=Number.isInteger(editor.penColor)?editor.penColor:0;
    const color="#"+(paint&0xffffff).toString(16).padStart(6,"0").toUpperCase();
    const modeId=h.useId();
    const mode=editor.penColorPickerOn?"sample":editor.isRandomColor?"random":"paint";
    function tool(name){
        editor.penColorPickerOn=name==="sample";
        editor.isRandomColor=name==="random";
    }
    function chooseColor(value){
        editor.penColor=parseInt(value.slice(1),16);
        tool("paint");
    }
    async function clear(){
        if(clearing||editor.isPlayingPreview)return;
        const keys=v.keyboardState.keys;
        const device=v.getCurrentDevice();
        setClearing(true);
        try{
            await editor.addUndoList();
            if(v.getCurrentDevice()!==device||v.keyboardState.keys!==keys||v.state_lightCustomizationPage!==editor)return;
            await editor.clearCurrentFrame();
            if(v.getCurrentDevice()!==device||v.keyboardState.keys!==keys||v.state_lightCustomizationPage!==editor)return;
            v.resetKeyColors();
            await editor.syncKeyboardColorsToCurrentFrame();
            await editor.updateKeyboardColors();
            brush.current?.dispatchEvent(new Event("x98-paint-cleared",{bubbles:true}));
        }catch{xe.error(pt?"Não foi possível limpar a pintura.":"Could not clear the painting.",v.toastOptions)}
        finally{setClearing(false)}
    }
    return d.jsxs("section",{ref:brush,className:"x98-rgb-brush","aria-labelledby":id,children:[
        d.jsx("h3",{id,className:"x98-rgb-sr-only",children:pt?"Pincel":"Brush"}),
        d.jsxs("div",{className:"x98-rgb-brush-palette",children:[
            d.jsx(X98ColorField,{label:pt?"Cor do pincel":"Brush color",color,disabled:editor.isPlayingPreview,onColor:chooseColor}),
            d.jsx("div",{className:"x98-rgb-quick-colors",role:"group","aria-label":pt?"Cores rápidas":"Quick colors",
                children:x98BrushColors.map(swatch=>d.jsx("button",{type:"button",className:"x98-swatch",style:{backgroundColor:swatch},
                    title:swatch,"aria-label":swatch,"aria-pressed":mode==="paint"&&color===swatch,
                    disabled:editor.isPlayingPreview,onClick:()=>chooseColor(swatch)},swatch))})
        ]}),
        d.jsxs("div",{className:"x98-rgb-brush-tools",children:[
            d.jsxs("fieldset",{className:"x98-rgb-brush-mode",disabled:editor.isPlayingPreview,children:[
                d.jsx("legend",{className:"x98-rgb-sr-only",children:pt?"Modo do pincel":"Brush mode"}),
                d.jsx("div",{children:[["paint",pt?"Cor fixa":"Fixed color"],["sample",pt?"Conta-gotas":labels.取色器],["random",labels.随机颜色]].map(([value,label])=>
                    d.jsxs("label",{className:"x98-check-option",children:[
                        d.jsx("input",{type:"radio",name:modeId,checked:mode===value,onChange:()=>tool(value)}),d.jsx("span",{children:label})
                    ]},value))})
            ]}),
            d.jsxs("div",{className:"x98-rgb-brush-actions",children:[
                d.jsx(ProfileX98Action,{disabled:clearing||editor.isPlayingPreview,onClick:clear,
                    title:pt?"Apaga as cores desta prévia.":"Clear the colors in this preview.",
                    children:pt?"Limpar pintura":"Clear painting"}),
                zones
            ]})
        ]})
    ]});
}
function ProfileX98LayerControls({editor,device,intensity,labels,busy,blocked,onStart}){
    const pt=v.languageCode==="pt",id=h.useId(),max=editor.getMaxCustomizationLayer();
    const [selected,select]=h.useState(()=>editor.selectedCustomizationLayerToWrite||1);
    const [sending,setSending]=h.useState(false),[receipt,setReceipt]=h.useState("");
    const sendingRef=h.useRef(false);
    const layer=Math.min(max,Math.max(1,selected));
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const disabled=protectedMode||blocked||busy||sending||!device.isOnline||!layer;
    async function transfer(write){
        if(disabled||sendingRef.current||device!==v.getCurrentDevice())return;
        setReceipt("");
        if(write&&device.deviceType.connect==="usb"){
            const index=x98ConfirmedSlots.get(device);
            if(!Number.isInteger(index)||!isX98LightingSlot(device,index)){
                setReceipt(pt?"Aguarde a confirmação do perfil ativo e tente novamente.":"Wait for the active profile to be confirmed and try again.");
                return;
            }
            const colors=new Map(Object.entries(v.keyboardState.keys).map(([code,key])=>[code,key.keyColor]));
            sendingRef.current=true;
            setSending(true);
            try{
                await requestX98Lighting(device,index,undefined,{option:layer-1,colors,bright:intensity.max?intensity.value:undefined});
                editor.selectedCustomizationLayerToWrite=layer;
                setReceipt(pt?"Cores gravadas na camada "+layer+".":"Colors saved to layer "+layer+".");
            }catch(error){
                setReceipt(error.message);
            }finally{
                sendingRef.current=false;
                setSending(false);
            }
            return;
        }
        if(write){
            editor.selectedCustomizationLayerToWrite=layer;
            if(intensity.max)device.light.data.LightUserPicture.亮度_value=intensity.value;
            editor.writeSelectedCustomizationLayer();
        }else{
            editor.selectedCustomizationLayerToRead=layer;
            editor.readSeletedCustomizationLayer();
        }
        onStart();
    }
    return d.jsxs("div",{className:"x98-rgb-layer-controls",children:[
        d.jsxs("div",{className:"x98-rgb-layer-choice",children:[
            d.jsx("label",{htmlFor:id,children:pt?"Camada":"Layer"}),
            d.jsx("select",{id,value:layer,disabled:!max||busy||sending,onChange:event=>{select(Number(event.currentTarget.value));setReceipt("")},
                children:Array.from({length:max},(_,i)=>d.jsx("option",{value:i+1,children:i+1},i+1))})
        ]}),
        d.jsx(ProfileX98Action,{disabled,onClick:()=>transfer(false),
            title:pt?"Substitui a prévia pelas cores da camada selecionada.":"Replace the preview with the colors stored in this layer.",
            children:pt?"Ler camada":labels.读取自定义层}),
        d.jsx(ProfileX98Action,{variant:"default",disabled,"aria-busy":sending,onClick:()=>transfer(true),
            title:pt?"Grava as cores fixas da prévia na camada selecionada.":"Write the fixed preview colors to the selected layer.",
            children:sending?(pt?"Gravando…":"Saving…"):(pt?"Gravar na camada":labels.写入自定义层)}),
        receipt&&d.jsx("small",{role:"status",className:"x98-rgb-layer-receipt",children:receipt}),
        protectedMode&&d.jsx("small",{children:pt?"USB bloqueado nesta prévia.":"USB is blocked in this preview."})
    ]});
}
function ProfileX98SaveEffect({type,labels,onSave,onClose}){
    const dialog=h.useRef(null);
    const field=h.useRef(null);
    const [name,setName]=h.useState(labels.新的灯效);
    const pt=v.languageCode==="pt";
    const copy=x98LightingText(v.languageCode);
    const direction=["ar","fa"].includes(v.languageCode)?"rtl":"ltr";
    const title=type==="staticLightEffect"?labels.保存静态灯效:labels.保存动态灯效;
    const titleId=h.useId();
    const fieldId=h.useId();
    h.useEffect(()=>bindX98Backdrop(dialog.current,onClose),[onClose]);
    h.useEffect(()=>{
        const modal=dialog.current;
        modal.showModal();
        field.current.focus();
        field.current.select();
        return()=>{if(modal.open)modal.close()};
    },[]);
    const submit=event=>{
        event.preventDefault();
        const value=name.trim();
        if(value)void onSave(value);
    };
    return d.jsx("dialog",{
        ref:dialog,className:"x98-effect-dialog",dir:direction,"aria-labelledby":titleId,
        onCancel:event=>{event.preventDefault();onClose()},
        children:d.jsxs("form",{onSubmit:submit,children:[
            d.jsxs("header",{children:[
                d.jsx("h2",{id:titleId,children:title}),
                d.jsx("button",{type:"button",className:"x98-effect-close","aria-label":copy.close,onClick:onClose,
                    children:d.jsx(X98Glyph,{path:"m6 6 12 12M18 6 6 18"})})
            ]}),
            d.jsx("p",{children:copy.saveHelp}),
            d.jsx("label",{htmlFor:fieldId,children:labels.灯效名称}),
            d.jsx("input",{id:fieldId,ref:field,dir:"auto",value:name,onChange:event=>setName(event.target.value),required:true,autoComplete:"off"}),
            d.jsxs("footer",{children:[
                d.jsx(ProfileX98Action,{onClick:onClose,children:labels.取消}),
                d.jsx(ProfileX98Action,{type:"submit",variant:"default",disabled:!name.trim(),children:pt?"Salvar":labels.确定})
            ]})
        ]})
    });
}
function ProfileX98EffectButton({text,isCurrent,disabled,onClick}){
    return d.jsx(ProfileX98Action,{variant:isCurrent?"default":"secondary",size:"effect","aria-pressed":isCurrent,disabled,onClick,children:text});
}
function ProfileX98LightingTabs({tabs,currentTab,onTabChange,children}){
    const id=h.useId(),[focused,setFocused]=h.useState(null);
    const focusKey=tabs.some(tab=>tab.key===focused)?focused:currentTab;
    function moveFocus(event){
        const items=Array.from(event.currentTarget.querySelectorAll('[role="tab"]'));
        const index=items.indexOf(event.target);
        const amount={ArrowLeft:-1,ArrowRight:1}[event.key];
        const next=event.key==="Home"?0:event.key==="End"?items.length-1:amount?(index+amount+items.length)%items.length:-1;
        if(next<0)return;
        event.preventDefault();
        setFocused(tabs[next].key);
        items[next]?.focus();
    }
    return d.jsxs("div",{"data-slot":"tabs",children:[
        d.jsx("div",{role:"tablist","aria-label":v.languageCode==="pt"?"Iluminação":"Lighting","data-slot":"tabs-list","data-variant":"line",onKeyDown:moveFocus,
            onBlur:event=>{if(!event.currentTarget.contains(event.relatedTarget))setFocused(null)},
            children:tabs.map(({key,title})=>d.jsx("button",{type:"button",role:"tab",id:`${id}-${key}`,"aria-controls":`${id}-panel`,"aria-selected":key===currentTab,
                "data-slot":"tabs-trigger","data-state":key===currentTab?"active":"inactive",tabIndex:key===focusKey?0:-1,
                onFocus:()=>setFocused(key),onClick:()=>onTabChange(key),children:title},key))}),
        d.jsx("section",{role:"tabpanel",id:`${id}-panel`,"aria-labelledby":`${id}-${currentTab}`,"data-slot":"tabs-content",tabIndex:0,children})
    ]});
}
function X98EditorSlot(){
    const [,refresh]=h.useReducer(n=>n+1,0);
    h.useEffect(()=>{
        const events=["attackshark-x98he-profile-confirmed","attackshark-x98he-alias-change","attackshark-x98he-reset"];
        for(const event of events)window.addEventListener(event,refresh);
        return()=>{for(const event of events)window.removeEventListener(event,refresh)};
    },[]);
    const device=v.getCurrentDevice(),index=device?.KB改键设置?.当前按键层;
    if(!device?.isOnline||Number(device?.deviceType?.id)!==2964||!Number.isInteger(index)||index<0||index>3)return null;
    const confirmed=x98ConfirmedSlots.get(device)===index;
    const pt=v.languageCode==="pt";
    const label=(confirmed?(pt?"Editando slot ":"Editing slot "):(pt?"Slot a confirmar ":"Slot unconfirmed "))+(index+1)+" · "+profileX98LocalLabel(index,"Perfil "+(index+1));
    return d.jsx("span",{className:"x98-editor-slot","data-unconfirmed":!confirmed||undefined,title:label,children:label});
}
function ProfileX98LightHeader({title}){
    if(!isX98ProfileDevice())return null;
    const pt=v.languageCode==="pt";
    return d.jsxs("header",{className:"x98-light-header",children:[
        d.jsx("h1",{children:pt?"Iluminação":title||"Lighting"}),d.jsx(X98EditorSlot,{})
    ]});
}
const x98LightGroups={
    WASD:["KeyW","KeyA","KeyS","KeyD"],
    arrows:["ArrowUp","ArrowLeft","ArrowDown","ArrowRight"],
    numbers:Array.from({length:10},(_,index)=>"Digit"+index),
    functions:Array.from({length:12},(_,index)=>"F"+(index+1))
};
const x98ShooterKeys=["KeyW","KeyA","KeyS","KeyD","ShiftLeft","ControlLeft","Space","KeyR","Tab","Digit1","Digit2","Digit3","Digit4"];
const x98GameLighting=[
    {name:"CS2",keys:[...x98ShooterKeys,"Digit5","KeyB","KeyE","KeyF","KeyG","KeyQ"]},
    {name:"LoL",keys:["KeyQ","KeyW","KeyE","KeyR","KeyD","KeyF","KeyB","KeyP","Space","Tab","Digit1","Digit2","Digit3","Digit4","Digit5","Digit6","Digit7"]},
    {name:"Valorant",keys:[...x98ShooterKeys,"KeyB","KeyC","KeyE","KeyF","KeyG","KeyQ","KeyX"]},
    {name:"Rainbow Six Siege",keys:[...x98ShooterKeys,"KeyC","KeyE","KeyF","KeyG","KeyQ","KeyV","KeyX","KeyZ"]},
    {name:"Apex Legends",keys:[...x98ShooterKeys,"KeyC","KeyE","KeyG","KeyH","KeyM","KeyN","KeyQ","KeyV","KeyZ"]},
    {name:"Dota 2",keys:["KeyQ","KeyW","KeyE","KeyR","KeyD","KeyF","KeyZ","KeyX","KeyC","KeyV","KeyB","KeyN","KeyT","Tab","Space","Digit1","Digit2","Digit3"]}
];
const x98LightingTargetLabels={
    pt:["Pintar por jogo","Grupos","Setas","Números"],
    en:["Paint by game","Key groups","Arrows","Numbers"],
    cn:["按游戏上色","按键组","方向键","数字"],
    tw:["按遊戲上色","按鍵組","方向鍵","數字"],
    kr:["게임별 색칠","키 그룹","방향키","숫자"],
    ru:["Окраска по игре","Группы клавиш","Стрелки","Цифры"],
    jp:["ゲーム別に着色","キーグループ","矢印キー","数字"],
    vn:["Tô màu theo trò chơi","Nhóm phím","Phím mũi tên","Số"],
    ua:["Фарбування за грою","Групи клавіш","Стрілки","Цифри"],
    fa:["رنگ‌آمیزی بر اساس بازی","گروه‌های کلید","فلش‌ها","اعداد"],
    ar:["تلوين حسب اللعبة","مجموعات المفاتيح","الأسهم","الأرقام"]
};
// Track the colors under a game preset without adding fields to saved RGB frames.
const x98GamePaintByFrame=new WeakMap();
function captureX98LightingHistory(editor){
    return {currentIndex:editor.currentIndex,totalFrames:JSON.parse(JSON.stringify(editor.totalFrames)),
        gamePaint:editor.totalFrames.map(frame=>x98GamePaintByFrame.get(frame))};
}
function restoreX98LightingHistory(editor,snapshot){
    editor.totalFrames=snapshot.totalFrames;
    editor.currentIndex=snapshot.currentIndex;
    snapshot.gamePaint?.forEach((paint,index)=>{
        if(paint)x98GamePaintByFrame.set(editor.totalFrames[index],paint);
    });
}
async function paintX98LightKeys({codes,keys,editor,isCurrent,replacePreset=false,fill}){
    const selected=codes.filter(code=>keys[code]);
    if(!selected.length)return false;
    const color=editor.penColor;
    await editor.addUndoList();
    if(!isCurrent())return false;
    if(!editor.totalFrames.length)await editor.addFrame();
    if(!isCurrent())return false;
    const frame=editor.totalFrames[editor.currentIndex];
    if(!frame)throw new Error("RGB frame unavailable");
    const previous=x98GamePaintByFrame.get(frame);
    if(replacePreset&&previous){
        for(const [code,{original,applied}] of previous){
            if(keys[code]?.keyColor===applied)keys[code].keyColor=original;
        }
    }
    const next=replacePreset?new Map():new Map(previous);
    for(const code of selected){
        const applied=fill?.get(code)??color;
        if(replacePreset)next.set(code,{original:keys[code].keyColor,applied});
        else next.delete(code);
        keys[code].keyColor=applied;
    }
    if(next.size)x98GamePaintByFrame.set(frame,next);
    else x98GamePaintByFrame.delete(frame);
    await editor.syncKeyboardColorsToCurrentFrame();
    await editor.updateKeyboardColors?.();
    return true;
}
function X98ZoneEditor({editor,ready,busy,paint,presets}){
    const ref=h.useRef(null);
    const [isOpen,setOpen]=h.useState(false);
    h.useLayoutEffect(()=>{if(isOpen)ref.current?.showModal()},[isOpen]);
    const pt=v.languageCode==="pt";
    const storage="x98-local-rgb-zones-v1";
    const [library,setLibrary]=h.useState(()=>{
        try{
            const data=JSON.parse(localStorage.getItem(storage));
            if(Array.isArray(data?.zones)&&Array.isArray(data?.colors))
                return {zones:data.zones.filter(z=>typeof z?.name==="string"&&Array.isArray(z.keys)&&z.keys.every(k=>typeof k==="string")).slice(0,32),
                    colors:data.colors.filter(c=>/^#[a-f0-9]{6}$/i.test(c)).slice(0,12)};
        }catch{}
        return {zones:[],colors:x98BrushColors};
    });
    const [selection,setSelection]=h.useState([]), [name,rename]=h.useState(""), [hex,setHex]=h.useState("#FFD634");
    const [endColor,setEndColor]=h.useState("#43DCF6"),[pattern,setPattern]=h.useState("solid");
    const [activePreset,setActivePreset]=h.useState(null),[rgbTools,setRgbTools]=h.useState(null);
    const [notice,note]=h.useState("");
    const valid=/^#[0-9a-f]{6}$/i.test(hex);
    const currentKeys=b.keyboardState?.keys??{};
    const geometry=isOpen?rgbTools?.x98KeyLayout():undefined;
    const keys=isOpen?(geometry?geometry.map(([key])=>key).filter(key=>currentKeys[key]):Object.keys(currentKeys)):[];
    const save=next=>{
        try{localStorage.setItem(storage,JSON.stringify(next));setLibrary(next);return true}
        catch{note("Sem espaço para salvar a biblioteca de cores.");return false}
    };
    function select(next){
        setSelection(next);setActivePreset(null);
    }
    function preset(group){
        setSelection(group.keys.filter(key=>keys.includes(key)));rename(group.name);
        setActivePreset(group.replace?group.value:null);note("");
    }
    function open(){
        const current=editor.penColor;
        if(Number.isInteger(current))setHex("#"+(current&0xffffff).toString(16).padStart(6,"0").toUpperCase());
        note("");setOpen(true);
        if(!rgbTools)void import("./perfis-x98he.mjs").then(setRgbTools).catch(()=>{});
    }
    function remember(){
        const label=name.trim();
        if(!label||!selection.length)return note("Dê um nome à zona e escolha as teclas.");
        const previous=library.zones.find(z=>z.name===label);
        if(previous&&!window.confirm("Substituir a zona “"+label+"”?"))return;
        const zones=[{name:label,keys:selection},...library.zones.filter(z=>z.name!==label)];
        if(zones.length>32)return note("Você já tem 32 zonas. Remova uma para continuar.");
        if(save({...library,zones}))note("Zona salva neste PC.");
    }
    function keepColor(){
        if(!valid)return;
        const color=hex.toUpperCase();
        save({...library,colors:[color,...library.colors.filter(c=>c!==color)].slice(0,12)});
    }
    async function apply(){
        if(!valid||!selection.length||!ready||busy)return;
        keepColor();
        editor.penColor=parseInt(hex.slice(1),16);
        try{
            const {x98MakeColorFill}=await import("./perfis-x98he.mjs");
            const fill=x98MakeColorFill(selection,editor.penColor,parseInt(endColor.slice(1),16),pattern);
            if(await paint(name.trim()||(pt?"Zona":"Zone"),selection,Boolean(activePreset),fill))ref.current?.close();
        }catch{note(pt?"Não foi possível preparar o preenchimento.":"Could not prepare the fill.")}
    }
    const preview=isOpen?rgbTools?.x98MakeColorFill(selection,parseInt(hex.slice(1),16),parseInt(endColor.slice(1),16),pattern):undefined;
    function zoneButton(key,placement={}){
        const chosen=selection.includes(key);
        const colored=preview?.get(key);
        const swatch=colored===undefined?hex:"#"+colored.toString(16).padStart(6,"0");
        const short=({ArrowUp:"↑",ArrowDown:"↓",ArrowLeft:"←",ArrowRight:"→",Escape:"Esc",Backspace:"Back",
            NumpadEnter:"Ent",NumpadDivide:"/",NumpadAdd:"+",NumpadMultiply:"*",NumpadSubtract:"−",
            ScrollLock:"Scr",PrintScreen:"Prt",PageUp:"PgUp",PageDown:"PgDn",CapsLock:"Caps",ControlRight:"Ctrl",
            ControlLeft:"Ctrl",AltRight:"Alt",AltLeft:"Alt",MetaLeft:"Win",ShiftRight:"Shift",ShiftLeft:"Shift",
            Delete:"Del",Insert:"Ins",Pause:"Paus",NumLock:"Num",NumpadDecimal:".",
            Backquote:"`",Minus:"-",Equal:"=",BracketLeft:"[",BracketRight:"]",Backslash:"\\",
            Semicolon:";",Quote:"'",Comma:",",Period:".",Slash:"/"})[key]??
            key.replace(/^(Digit|Key|Numpad)/,"").slice(0,5);
        return d.jsx("button",{type:"button","aria-pressed":chosen,title:key,"aria-label":key,
            style:{...placement,"--x98-zone-color":chosen&&valid?swatch:undefined},
            onClick:()=>{
                setSelection(previous=>previous.includes(key)?previous.filter(code=>code!==key):[...previous,key]);
                setActivePreset(null);
            },children:short},key);
    }
    const option=(label,run,props={})=>d.jsx("button",{type:"button",className:"x98-action",onClick:run,...props,children:label},label);
    return d.jsxs(d.Fragment,{children:[
        option(pt?"Zonas e preenchimentos":"Zones and fills",open,{disabled:busy||!ready,"aria-haspopup":"dialog"}),
        isOpen&&d.jsxs("dialog",{ref,onClose:()=>setOpen(false),className:"x98-lab-dialog x98-zone-studio",
            "aria-label":pt?"Zonas e preenchimentos":"Zones and fills",children:[
            d.jsxs("div",{className:"x98-lab-dialog-head",children:[
                d.jsx("h2",{children:pt?"Zonas e preenchimentos":"Zones and fills"}),
                option(pt?"Fechar":"Close",()=>ref.current.close())
            ]}),
            d.jsx("p",{children:pt?"Selecione as teclas e escolha como preencher. Cores por tecla ficam fixas no teclado.":"Select keys and choose a fill. Per-key colors stay static on the keyboard."}),
            d.jsxs("div",{className:"x98-options",children:[
                d.jsx("label",{children:[pt?"Começar com ":"Start with ",d.jsxs("select",{onChange:event=>{
                    const group=presets.find(group=>group.value===event.currentTarget.value);
                    if(group)preset(group);
                    event.currentTarget.value="";
                },children:[
                    d.jsx("option",{value:"",children:pt?"Jogo ou grupo":"Game or group"}),
                    ...presets.map(group=>d.jsx("option",{value:group.value,children:group.name},group.value))
                ]})]}),
                option(pt?"Selecionar todas":"Select all",()=>select(keys),{disabled:selection.length===keys.length}),
                option(pt?"Limpar seleção":"Clear selection",()=>select([]),{disabled:!selection.length})
            ]}),
            library.zones.length>0&&d.jsx("div",{className:"x98-options",children:library.zones.map(group=>option(group.name,()=>preset(group),{"aria-pressed":group.name===name}))}),
            d.jsxs("div",{className:"x98-options x98-zone-fill",children:[
                d.jsxs("label",{children:[pt?"Preenchimento ":"Fill ",d.jsx("select",{value:pattern,onChange:event=>setPattern(event.currentTarget.value),
                    children:[["solid",pt?"Cor única":"Solid"],["horizontal",pt?"Degradê horizontal":"Horizontal gradient"],
                        ["vertical",pt?"Degradê vertical":"Vertical gradient"],["alternating",pt?"Duas cores alternadas":"Alternating colors"]]
                        .map(([value,text])=>d.jsx("option",{value,children:text},value))})]}),
                d.jsx(X98ColorField,{label:pattern==="solid"?(pt?"Cor":"Color"):(pt?"Primeira cor":"First color"),color:hex,onColor:setHex}),
                pattern!=="solid"&&d.jsx(X98ColorField,{label:pt?"Segunda cor":"Second color",color:endColor,onColor:setEndColor}),
                option(pt?"Guardar cor":"Save color",keepColor,{disabled:!valid}),
                ...library.colors.map(color=>d.jsx("button",{type:"button",style:{backgroundColor:color},title:color,className:"x98-swatch","aria-label":color,onClick:()=>setHex(color)},color))
            ]}),
            d.jsx("div",{className:"x98-zone-keys"+(geometry?" x98-zone-layout":""),role:"group","aria-label":pt?"Teclas da zona":"Zone keys",
                children:geometry?geometry.filter(([key])=>currentKeys[key]).map(([key,x,y,w,h])=>zoneButton(key,{
                    "--key-x":x/932*100+"%","--key-y":y/281*100+"%","--key-w":w/932*100+"%","--key-h":h/281*100+"%"
                })):keys.map(key=>zoneButton(key))}),
            d.jsxs("div",{className:"x98-options",children:[
                d.jsx("input",{"aria-label":"Nome da zona",placeholder:"Nome da zona",maxLength:30,value:name,onChange:e=>rename(e.target.value)}),
                option("Guardar zona",remember),
                library.zones.some(z=>z.name===name)&&option("Remover zona",()=>{
                    if(window.confirm("Remover esta zona da biblioteca local?"))save({...library,zones:library.zones.filter(z=>z.name!==name)});
                }),
                option(pt?"Preencher "+selection.length+" teclas":"Fill "+selection.length+" keys",apply,
                    {className:"x98-action primary",disabled:!valid||busy||!ready||!selection.length})
            ]}),
            d.jsx("p",{role:"status",children:notice||"A pintura altera a prévia. Use Gravar na camada para enviar ao teclado."})
        ]})
    ]});
}

function useX98LightPaint(){
    const [busy,setBusy]=h.useState(false),[status,setStatus]=h.useState("");
    const running=h.useRef(false);
    const [,,arrows,numbers]=x98LightingTargetLabels[v.languageCode]??x98LightingTargetLabels.en;
    const pt=v.languageCode==="pt";
    const editor=b.state_lightCustomizationPage;
    const device=v.getCurrentDevice();
    const ready=Boolean(device?.isOnline&&!device.其他设置?.省电模式是否开启&&
        !editor.isPlayingPreview&&Object.keys(b.keyboardState?.keys??{}).length);
    const paint=h.useCallback(async(name,codes,replacePreset=false,fill)=>{
        if(running.current||!ready)return;
        running.current=true;
        setBusy(true);
        setStatus("");
        try{
            const keys=b.keyboardState.keys;
            const applied=await paintX98LightKeys({codes,keys,editor,replacePreset,fill,
                isCurrent:()=>v.getCurrentDevice()===device&&b.keyboardState.keys===keys&&b.state_lightCustomizationPage===editor});
            if(applied)setStatus(pt?"Prévia atualizada · "+name:"Preview updated · "+name);
            return applied;
        }catch{
            setStatus(pt?"Não foi possível pintar a seleção.":"Could not paint the selection.");
        }finally{
            running.current=false;
            setBusy(false);
        }
    },[ready,device,editor,pt]);
    const announceClear=h.useCallback(()=>setStatus(pt?"Pintura limpa.":"Painting cleared."),[pt]);
    const games=h.useMemo(()=>x98GameLighting.map(({name,keys},index)=>({name,keys,value:"game-"+index,replace:true})),[]);
    const presets=h.useMemo(()=>{
        const groupNames={WASD:"WASD",arrows,numbers,functions:"F1–F12"};
        return [...games,...Object.entries(x98LightGroups).map(([group,keys])=>({name:groupNames[group],keys,value:"group-"+group}))];
    },[games,arrows,numbers]);
    return {editor,games,presets,ready,busy,paint,status,announceClear};
}
let x98QuickTestEntry="keys",x98QuickTestPageIndex,x98KeyboardPageIndex,x98MacroPageIndex,x98FnPageIndex,x98DevicePageIndex,x98SettingsPageIndex;
let x98OpenMacroMapping=false;
function openX98KeyTest(section="keys"){
    if(section!=="calibration")section="keys";
    if(!isX98ProfileDevice()||!(x98QuickTestPageIndex>=0)||v.宏编辑.isRecord!=="stop")return;
    if(section!=="calibration"&&["starting","running","finishing"].includes(x98CalibrationSessions.get(v.getCurrentDevice())?.phase))return;
    x98QuickTestEntry=section;
    if(v.currentHomePageIndex===x98QuickTestPageIndex){
        window.dispatchEvent(new CustomEvent("x98-quick-test-section",{detail:section}));
    }else v.currentHomePageIndex=x98QuickTestPageIndex;
}
let x98DiagnosticsLoading=false;
async function openX98UsbDiagnostics(origin){
    if(x98DiagnosticsLoading||v.宏编辑.isRecord!=="stop"||window.x98Operation||document.querySelector("dialog[open]"))return;
    const profilePanel=document.querySelector(".attackshark-profile-page .attackshark-slots");
    if(profilePanel){
        profilePanel.dispatchEvent(new Event("x98-open-diagnostics"));
        return;
    }
    x98DiagnosticsLoading=true;
    try{
        const {openStandaloneDiagnostics}=await import("./perfis-x98he.mjs");
        if(origin?.isConnected&&!document.querySelector("dialog[open]"))await openStandaloneDiagnostics(origin);
    }catch(error){
        xe.error(error.message,v.toastOptions);
    }finally{x98DiagnosticsLoading=false}
}
let x98DeviceSection;
function openX98DevicePage(section){
    if(!(x98DevicePageIndex>=0)||v.宏编辑.isRecord!=="stop")return;
    x98DeviceSection=section;
    v.currentHomePageIndex=x98DevicePageIndex;
}
function openX98KeyboardTab(tab){
    if(!(x98KeyboardPageIndex>=0)||v.宏编辑.isRecord!=="stop")return;
    if(b.current键盘设置页SubpageIndex!==tab){
        b.reset_键盘状态_UI层();
        b.current磁轴设置SubpageIndex=0;
        b.current键盘设置页SubpageIndex=tab;
    }
    v.currentHomePageIndex=x98KeyboardPageIndex;
}
function openX98DeviceConnection(){
    openX98KeyboardTab(vi.其他设置);
}
function openX98FnPage(){
    if(x98FnPageIndex>=0&&v.宏编辑.isRecord==="stop")v.currentHomePageIndex=x98FnPageIndex;
}
function openX98MacroPage(){
    if(x98MacroPageIndex>=0)v.currentHomePageIndex=x98MacroPageIndex;
}
function profileX98NavLabel(page){
    if(isX98ProfileDevice()){
        const pt=v.languageCode==="pt";
        if(page.icon==="个人中心")return pt?"Conta":"Account";
        if(page.icon==="本地配置")return pt?"Perfis do teclado":"Keyboard profiles";
    }
    return page.text??"";
}
const x98FnRequests=new WeakMap();
const x98FnKeys=[58,59,60,61];
const x98FnDefaults=new WeakSet();
const x98FnPreference="attackshark-x98he-fn-default-v1";
function initialX98Fn(device){
    if(x98FnDefaults.has(device)||Number(device.deviceType?.id)!==2964||device.deviceType.connect!=="usb"||
       device!==v.getCurrentDevice()||!device.isOnline||v.isLoading||v.isInitializingDevice||x98Boot||
       device.KB改键设置?.当前Fn按键层!==0||device.KB改键设置.当前Fn系统!=="win"||
       x98RestoreRequests.has(device)||x98LightingRequests.has(device))return;
    x98FnDefaults.add(device);
    if(localStorage.getItem(x98FnPreference))return;
    requestX98FnPreset(device,"initial").catch(error=>xe.error(error.message,v.toastOptions));
}
window.addEventListener("attackshark-x98he-reset",()=>{
    const device=v.getCurrentDevice();
    if(device)x98FnDefaults.delete(device);
    localStorage.removeItem(x98FnPreference);
});
function requestX98FnPreset(device,mode){
    if(device.deviceType.connect!=="usb"||!device.isOnline)return Promise.reject(new Error("Conecte o teclado por USB."));
    if(x98FnRequests.has(device))return Promise.reject(new Error("Já há uma atualização Fn em andamento."));
    return new Promise((resolve,reject)=>{
        const request={mode,resolve,reject,started:false,layer:device.KB改键设置.当前Fn按键层,system:device.KB改键设置.当前Fn系统};
        request.timeout=setTimeout(()=>{
            if(request.started)return;
            x98FnRequests.delete(device);
            reject(new Error("O driver não iniciou a atualização Fn a tempo."));
        },12000);
        x98FnRequests.set(device,request);
    });
}
async function readX98FnMatrix(dev,layer,system){
    const common=dev.commonMsg;
    let packets=0;
    let failed=false;
    dev.commonMsg=async function(command,...args){
        const reply=await common.call(this,command,...args);
        if(command[0]===dev.FEA_CMD_GET_FN){
            packets++;
            if(reply?.length!==64)failed=true;
        }
        return reply;
    };
    try{
        const matrix=await dev._getFnKeyMatrix(layer,system);
        if(failed||packets!==8||matrix?.length!==512)throw new Error("O teclado não retornou a camada Fn completa.");
        return matrix;
    }finally{dev.commonMsg=common}
}
async function processX98FnPreset(driver){
    const dj=driver.dj;
    if(dj.按键修改动作||dj.读取设备状态事件!=="none_调用结束"||dj.恢复默认状态事件!=="none_调用结束")return;
    if(!x98FnRequests.has(dj))initialX98Fn(dj);
    const request=x98FnRequests.get(dj);
    if(!request||request.started)return;
    request.started=true;
    const dev=driver.dev;
    const layer=dj.KB改键设置.当前Fn按键层;
    const system=dj.KB改键设置.当前Fn系统;
    const matches=()=>dj.isOnline&&v.getCurrentDevice()===dj&&dj.KB改键设置.当前Fn按键层===layer&&dj.KB改键设置.当前Fn系统===system;
    const same=(a,b)=>a.length===4&&a.every((byte,i)=>byte===b[i]);
    const write=(key,value)=>dev.setFnKeyConfigSimple({type:"ConfigUnknown",original:key,index:0,value},layer,system);
    const attempted=[];
    try{
        if(request.layer!==layer||request.system!==system||!matches()||typeof dev.findIndexInDefaultMatrix!=="function")throw new Error("A camada Fn do teclado não está disponível.");
        const factory=system==="mac"?dev.defaultFnMacMatrix:dev.defaultFnMatrix;
        const offsets=x98FnKeys.map(key=>dev.findIndexInDefaultMatrix(key,0)*4);
        if(!factory||offsets.some(offset=>!Number.isInteger(offset)||offset<0||offset+4>factory.length)){
            throw new Error("O driver não localizou F1–F4 na camada Fn.");
        }
        const matrix=await readX98FnMatrix(dev,layer,system);
        const entries=x98FnKeys.map((key,i)=>{
            const offset=offsets[i];
            return {key,offset,before:matrix.slice(offset,offset+4),after:request.mode==="factory"?Array.from(factory.slice(offset,offset+4)):[8,0,4,i]};
        });
        if(!matches()||new Set(offsets).size!==4)throw new Error("Não foi possível validar os atalhos Fn.");
        if(request.mode==="initial"&&!entries.every(entry=>same(entry.before,entry.after))){
            if(!entries.every(({offset,before})=>same(before,factory.slice(offset,offset+4)))){
                localStorage.setItem(x98FnPreference,"custom");
                request.resolve("custom");
                return;
            }
            localStorage.setItem(x98FnPreference,"off");
            request.resolve("unchanged");
            return;
        }
        for(const entry of entries){
            if(same(entry.before,entry.after))continue;
            if(!matches())throw new Error("A camada Fn mudou durante a atualização.");
            attempted.push(entry);
            if(!await write(entry.key,entry.after))throw new Error("O teclado recusou a gravação da camada Fn.");
        }
        const actual=attempted.length?await readX98FnMatrix(dev,layer,system):matrix;
        if(!entries.every(({offset,after})=>same(actual.slice(offset,offset+4),after))){
            throw new Error("O teclado não confirmou os quatro atalhos.");
        }
        const setup=dj.KB改键设置;
        const existing=driver.本地存储的按键信息?.fnConfigs.find(item=>item.profile===layer&&item.fnSys===system&&item.sonProfile===0);
        const configs=existing?.configs??await dev.matrixToConfigValues(actual);
        if(!matches())throw new Error("A camada Fn mudou durante a verificação.");
        const updated={profile:layer,sonProfile:0,isFn:true,fnSys:system,configs:[
            ...configs.filter(item=>item.index!==0||!x98FnKeys.includes(item.original)),
            ...entries.map(({key,after})=>Zi.changeArrToConfig(after,key,0))
        ]};
        driver.___存储按键信息([],[],[updated]);
        if(matches())setup.所有Fn改键信息=setup.所有Fn改键信息.filter(item=>item.profile!==layer||item.sonProfile!==0).concat(updated);
        if(layer===0&&system==="win"){
            try{localStorage.setItem(x98FnPreference,request.mode==="factory"?"off":"on")}
            catch{xe.error("Atalhos gravados. Não foi possível guardar a preferência neste PC.",v.toastOptions)}
        }
        request.resolve();
    }catch(error){
        if(attempted.length&&matches()){
            try{
                for(const entry of attempted)await write(entry.key,entry.before);
                const restored=await readX98FnMatrix(dev,layer,system);
                if(!attempted.every(({offset,before})=>same(restored.slice(offset,offset+4),before)))throw Error();
            }catch{error=new Error(error.message+" Confira F1–F4. A restauração dos atalhos anteriores não foi confirmada.")}
        }
        request.reject(error);
    }finally{
        clearTimeout(request.timeout);
        x98FnRequests.delete(dj);
        window.dispatchEvent(new Event("x98-fn-ready"));
    }
}
function ProfileX98FnControls(){
    ze();
    const [busy,setBusy]=h.useState(false);
    const [,refresh]=h.useReducer(n=>n+1,0);
    h.useEffect(()=>{
        window.addEventListener("x98-fn-ready",refresh);
        return()=>window.removeEventListener("x98-fn-ready",refresh);
    },[]);
    const device=v.getCurrentDevice();
    if(!isX98ProfileDevice())return null;
    const pt=v.languageCode==="pt";
    const protectedMode=window.x98Preview?.transport==="snapshot-only";
    const readOnly=protectedMode||!device.isOnline||device.deviceType.connect!=="usb";
    const layer=device.KB改键设置.当前Fn按键层;
    const system=device.KB改键设置.当前Fn系统;
    const configs=device.KB改键设置.所有Fn改键信息.find(item=>item.profile===layer&&item.sonProfile===0&&
        (!item.fnSys||item.fnSys===system))?.configs??[];
    const hasShortcuts=x98FnKeys.every((key,index)=>{
        const config=configs.find(item=>item.original===key&&(item.index??0)===0);
        if(!config)return false;
        try{return Zi.configToMatrix(config).join(",")===[8,0,4,index].join(",")}catch{return false}
    });
    async function apply(mode){
        if(busy||readOnly)return;
        if(!window.confirm(mode==="factory"?"Restaurar as funções originais de Fn + F1–F4? A gravação é imediata.":"Atribuir Fn + F1–F4 aos slots 1–4? As quatro funções atuais serão substituídas imediatamente."))return;
        setBusy(true);
        try{
            await requestX98FnPreset(device,mode);
            refresh();
            xe.success(mode==="factory"?(pt?"Funções originais restauradas.":"Original functions restored."):(pt?"Fn + F1–F4 alternam os perfis.":"Fn + F1–F4 switch profiles."),v.toastOptions);
        }catch(error){xe.error(error.message,v.toastOptions)}
        finally{setBusy(false)}
    }
    return d.jsxs("section",{className:"attackshark-fn-presets","aria-label":pt?"Atalhos Fn":"Fn shortcuts",children:[
            d.jsxs("details",{className:"x98-fn-assignments",children:[
                d.jsx("summary",{children:pt?"Ver Fn + F1–F4":"View Fn + F1–F4"}),
                d.jsx("dl",{children:x98FnKeys.map((key,i)=>{
                    const cfg=configs.find(item=>item.original===key&&(item.index??0)===0);
                    const label=hasShortcuts?"Slot "+(i+1)+" · "+profileX98LocalLabel(i,"Perfil "+(i+1)):
                        cfg?x98KeyLabel(cfg.value):pt?"Função original":"Default action";
                    return d.jsxs("div",{children:[d.jsx("dt",{children:"Fn + F"+(i+1)}),d.jsx("dd",{children:label})]},key);
                })})
            ]}),
            d.jsxs("button",{type:"button",role:"switch","aria-checked":hasShortcuts,className:"attackshark-fn-toggle",
                disabled:busy||readOnly||x98FnRequests.has(device),"aria-busy":busy,
                "data-x98-tip":pt?"Liga a troca de perfis ou restaura as funções originais de Fn + F1–F4.":"Switch profiles or restore the original Fn + F1–F4 actions.",
                onClick:()=>apply(hasShortcuts?"factory":"profiles"),children:[
                    d.jsx("span",{className:"attackshark-fn-toggle-track","aria-hidden":true}),
                    d.jsxs("span",{className:"attackshark-fn-toggle-label",children:[
                        pt?"Trocar perfis":"Switch profiles",
                        d.jsx("small",{children:busy?(pt?"Gravando…":"Saving…"):protectedMode?(pt?"USB bloqueado":"USB blocked"):readOnly?(pt?"Conecte por USB":"Connect via USB"):"Fn + F1–F4"})
                    ]})
                ]}),
    ]});
}
const x98NavPaths={
    "x98-home":"m3 10 9-7 9 7v10H3zM9 20v-7h6v7",
    "键盘设置":"M4 5h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Zm2 4h1m4 0h1m4 0h1M6 13h1m4 0h1m4 0h1M8 16h8",
    "Fn层设置":"M6 20V5h9M6 12h7m3 8v-7m0 3c0-4 5-4 5 0v4",
    "宏编辑":"M13 2 4 14h7l-1 8 10-12h-7l1-8Z",
    "灯光设置":"M9 18h6m-5 4h4m-5-7a6 6 0 1 1 6 0c-.6.4-1 1.1-1 2h-4c0-.9-.4-1.6-1-2Z",
    "本地配置":x98LayersPath,
    "x98-test":"M2 12h5l3-7 4 14 3-7h5",
    "x98-actuation":"M2 12h5l3-7 4 14 3-7h5",
    "x98-rgb":"M12 4a5 5 0 1 1 0 10 5 5 0 0 1 0-10M7 10a5 5 0 1 1 0 10 5 5 0 0 1 0-10m10 0a5 5 0 1 1 0 10 5 5 0 0 1 0-10",
    "x98-chip":"M6 6h12v12H6zM9 9h6v6H9zM8 3v3m4-3v3m4-3v3M8 18v3m4-3v3m4-3v3M3 8h3m-3 4h3m-3 4h3m12-8h3m-3 4h3m-3 4h3",
    "x98-macro":"M4 5h16v15H4zm3-3h10m-7 7 5 3.5-5 3.5z",
    "x98-settings":"M12 3h2l1 3 3 1 3-1 1 3-2 2v3l2 2-1 3-3-1-3 1-1 3h-3l-1-3-3-1-3 1-1-3 2-2v-3L3 9l1-3 3 1 3-1 1-3zm3 9a3 3 0 1 0-6 0 3 3 0 0 0 6 0",
    "x98-mapping":"M12 10a2 2 0 1 1 0 4 2 2 0 0 1 0-4z",
    "x98-advanced":"M4 7h16M4 12h16M4 17h16",
    "x98-calibration":"M12 3v4m0 10v4M3 12h4m10 0h4m-3 0a6 6 0 1 1-12 0 6 6 0 0 1 12 0Zm-4 0a2 2 0 1 1-4 0 2 2 0 0 1 4 0Z",
    "x98-usb":"M12 3v12m-3-9 3-3 3 3M5 10v3l7 4 6-4v-3M10 20a2 2 0 1 0 4 0 2 2 0 1 0-4 0ZM4 8h2v2H4zM17 8h2v2h-2z",
    "社区共享":"M20 11a7 7 0 0 1-7 7H8l-4 3v-5a7 7 0 0 1 5-12h4a7 7 0 0 1 7 7Z",
    "个人中心":"M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2",
    "更多":"M9.4 3.5 10 2h4l.6 1.5 2 1.2 1.7-.2 2 3.5-1 1.5v2.6l1 1.6-2 3.5-1.7-.2-2 1.2L14 20h-4l-.6-1.8-2-1.2-1.7.2-2-3.5 1-1.6V9.5L3.7 8l2-3.5 1.7.2zM15 11a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z"
};
function x98NavTree(pages,pt,deviceTab){
    const available=new Map(pages.flatMap((page,index)=>page.enabled?[[page.icon,{icon:page.icon,index,text:page.text}]]:[]));
    const take=icon=>{
        const entry=available.get(icon);
        available.delete(icon);
        return entry;
    };
    const home=take("x98-home"),keyboard=take("键盘设置");
    const fn=take("Fn层设置"),macros=take("宏编辑"),lighting=take("灯光设置"),profiles=take("本地配置");
    const device=take("更多"),test=take("x98-test"),community=take("社区共享"),settings=take("x98-settings");
    const account=take("个人中心");
    if(device)device.text=pt?"Dispositivo":"Device";
    const calibration=test&&{index:test.index,icon:"x98-calibration",text:pt?"Calibração":"Calibration",testSection:"calibration"};
    if(test)test.testSection="keys";
    const usb=keyboard&&{...keyboard,icon:"x98-usb",text:pt?"Conexão USB":"USB connection",tab:deviceTab};
    const result=[
        {root:home,children:[]},
        {root:keyboard,children:keyboard?[]:[fn]},
        {root:lighting,children:[]},
        {root:macros,children:[]},
        {root:profiles,children:[]},
        {root:community,children:[]},
        {root:device,children:[usb,test,calibration]},
        {root:settings,children:[]}
    ].flatMap(({root,children})=>{
        const links=children.filter(Boolean);
        return root?[{root,children:links}]:links.map(link=>({root:link,children:[]}));
    });
    return {groups:[...result,...Array.from(available.values(),root=>({root,children:[]}))],account};
}
function X98SideNav({pages,current,subpage,refresh}){
    const pt=v.languageCode==="pt",deviceTab=vi.其他设置;
    const {groups,account}=h.useMemo(()=>x98NavTree(pages,pt,deviceTab),[pages,pt,deviceTab]);
    h.useEffect(()=>{
        const home=groups.find(({root})=>root.icon==="x98-home")?.root;
        if(x98HomeOpened||!home)return;
        x98HomeOpened=true;
        if(current===x98KeyboardPageIndex&&subpage===vi.自定义按键){
            v.currentHomePageIndex=home.index;
            refresh();
        }
    },[groups,current,subpage,refresh]);
    const active=entry=>entry.icon==="键盘设置"?
        current===x98FnPageIndex||current===entry.index&&subpage!==deviceTab:
        current===entry.index&&(entry.tab===undefined||entry.tab===subpage)&&
        (entry.testSection===undefined||entry.testSection===x98QuickTestEntry);
    function select(entry){
        const targetTab=entry.icon==="键盘设置"?(x98LastKeyboardTab??vi.自定义按键):entry.tab;
        if(active(entry))return;
        if(current===x98MacroPageIndex&&v.宏编辑.isRecord!=="stop"){
            v.stopRecording(!1);
            xe.error(pt?"A gravação da macro foi interrompida.":"Macro recording was stopped.",v.toastOptions);
        }
        if(entry.testSection){
            openX98KeyTest(entry.testSection);
            refresh();
            return;
        }
        if(targetTab!==undefined){
            if(b.current键盘设置页SubpageIndex!==targetTab)b.reset_键盘状态_UI层();
            b.current键盘设置页SubpageIndex=targetTab;
        }
        v.currentHomePageIndex=entry.index;
        refresh();
    }
    function item(entry,{sub=false,groupCurrent=false,expanded}={}){
        const phase=x98CalibrationSessions.get(v.getCurrentDevice())?.phase;
        const locked=entry.testSection==="keys"&&["starting","running","finishing"].includes(phase);
        return d.jsx(ProfileX98NavItem,{
            icon:entry.icon,text:profileX98NavLabel(entry),isCurrent:active(entry)&&!groupCurrent,
            sub,groupCurrent,expanded,disabled:locked,onClick:()=>select(entry)
        },entry.icon);
    }
    function group(root,children){
        const childCurrent=children.some(active),expanded=children.length?active(root)||childCurrent:undefined;
        return d.jsxs("div",{className:"x98-nav-group",children:[
            item(root,{groupCurrent:childCurrent,expanded}),
            expanded&&d.jsx("div",{className:"x98-nav-children",children:children.map(child=>item(child,{sub:true}))})
        ]},root.icon);
    }
    return d.jsxs("nav",{className:"x98-device-nav","aria-label":pt?"Navegação principal":"Main navigation",children:[
        d.jsx("div",{className:"x98-nav-links",children:groups.map(({root,children})=>group(root,children))}),
        account&&d.jsx(X98SidebarAccount,{current:active(account),onClick:()=>select(account)})
    ]});
}
let x98HomeOpened=false;
function ProfileX98NavItem({text,isCurrent,icon,onClick,sub=false,groupCurrent=false,expanded,disabled}){
    const path=x98NavPaths[icon];
    const glyph={"x98-home":"home","键盘设置":"keyboard","x98-actuation":"actuation","灯光设置":"bulb",
        "宏编辑":"macro","本地配置":"profiles","社区共享":"community","更多":"device","x98-settings":"settings",
        "Fn层设置":"fn","x98-advanced":"advanced"}[icon];
    const label=v.languageCode==="pt"?({"键盘设置":"Teclado","宏编辑":"Macros","灯光设置":"Iluminação RGB","本地配置":"Perfis"}[icon]??text):text;
    return d.jsxs("button",{type:"button",id:icon==="x98-test"?"x98-open-quick-test":undefined,className:"attackshark-nav-item","data-page":icon,
        "aria-current":isCurrent?"page":undefined,"aria-expanded":expanded,"aria-label":label,disabled,"data-sub":sub||undefined,
        "data-section-active":groupCurrent||undefined,"data-x98-tip":label,onClick,children:[
        path?d.jsx(X98Glyph,{className:"x98-nav-icon",path,icon:glyph})
            :d.jsx("span",{className:"attackshark-nav-art","aria-hidden":true,children:d.jsx(fJ,{text:"",isCurrent,icon})}),
        d.jsx("span",{className:"attackshark-nav-text",children:label})
    ]});
}
function ProfileX98Assistant(){
    const pt=v.languageCode==="pt";
    const label=pt?"Abrir assistente de IA":"Open AI assistant";
    return d.jsxs("button",{
        className:"x98-assist",type:"button","aria-label":label,"data-x98-tip":label,
        onClick:()=>document.querySelector("#floatAi > div:last-child")?.click(),
        children:[
            d.jsx(X98Glyph,{path:"M12 2c0 6 4 10 10 10-6 0-10 4-10 10 0-6-4-10-10-10 6 0 10-4 10-10Z",size:15}),
            label
        ]
    });
}
function ProfileX98AccountLink({pages}){
    const name=v.currentUser?.name??"";
    const index=pages.findIndex(page=>page.icon==="个人中心"&&page.enabled);
    if(!name||!isX98ProfileDevice()||index<0)return d.jsx(te,{type:"正文内容",text:name});
    return d.jsxs("button",{type:"button",className:"attackshark-account-link","data-x98-tip":v.languageCode==="pt"?"Minha conta":"My account",onClick:()=>{
        if(v.宏编辑.isRecord!=="stop")return;
        v.currentHomePageIndex=index;
    },children:[d.jsx(X98Glyph,{key:"user",path:x98NavPaths["个人中心"],size:16}),name]});
}
let x98AccountPageIndex,x98LightingPageIndex;
function openX98LightingPage(){
    if(!Number.isInteger(x98LightingPageIndex)||x98LightingPageIndex<0)throw new Error("A página de iluminação está indisponível.");
    v.currentHomePageIndex=x98LightingPageIndex;
}
let x98ProfileTarget,x98ProfileDownloads,x98LocalPageIndex,x98CommunityPageIndex,x98CommunityView,x98Incoming;
const x98ProfileModels = new Map();
const x98CommunityLimit = 8 * 1024 * 1024;
async function downloadX98CommunityFile(hash,isCurrent=()=>true){
    if(!/^[a-f0-9]{32}$/i.test(hash))throw new Error("Identificador de perfil inválido.");
    const controller=new AbortController();
    const timeout=setTimeout(()=>controller.abort(),10000);
    try{
        if(!isCurrent())throw new Error("Consulta cancelada.");
        const response=await fetch(BP+"/"+hash,{signal:controller.signal});
        if(!response.ok||!response.body)throw new Error("Não foi possível obter esse perfil. Atualize a lista e tente novamente.");
        const tooLarge=()=>new Error("O perfil ultrapassa 8 MB.");
        if(Number(response.headers.get("content-length"))>x98CommunityLimit)throw tooLarge();
        const reader=response.body.getReader();
        const chunks=[];
        let size=0;
        try{
            while(true){
                const {done,value}=await reader.read();
                if(!isCurrent())throw new Error("Consulta cancelada.");
                if(done)break;
                size+=value.byteLength;
                if(size>x98CommunityLimit)throw tooLarge();
                chunks.push(value);
            }
        }finally{
            reader.releaseLock();
        }
        if(!size)throw new Error("Não foi possível obter esse perfil. Atualize a lista e tente novamente.");
        return {md5:hash,data:Buffer.concat(chunks,size)};
    }finally{
        clearTimeout(timeout);
        controller.abort();
    }
}
function x98ModelFromBytes(bytes){
    try {
        const profile=decodeProfileX98Record(bytes);
        if (profile?.fn != null && profile.fn !== false) return null;
        const id = Number(profile?.deviceType?.id);
        return Number.isSafeInteger(id) && id > 0 ? id : null;
    } catch { return null; }
}
function rememberX98Model(hash,bytes){
    const id=x98ModelFromBytes(bytes);
    if(hash && /^[a-f0-9]{32}$/i.test(hash)){
        if(x98ProfileModels.size>=512)x98ProfileModels.delete(x98ProfileModels.keys().next().value);
        x98ProfileModels.set(hash,id);
    }
    return id;
}
function createX98ProfileFeed(){
    return {items:[],ids:new Set(),signatures:new Set(),next:1,ended:false};
}
async function readX98CompatiblePage(feed,page,read,current,show){
    const size=10, start=(page-1)*size, end=start+size;
    let shown=0;
    async function display(){
        const rows=feed.items.slice(start,end);
        if(rows.length>shown && current()){
            await show(rows);
            shown=rows.length;
        }
    }
    await display();
    // One extra compatible item establishes that a next page actually exists.
    while(current() && !feed.ended && feed.items.length<=end){
        const batch=await read(feed.next);
        if(!current())return;
        if(feed.signatures.has(batch.signature)){
            feed.ended=true;
            break;
        }
        feed.signatures.add(batch.signature);
        for(const item of batch.items){
            if(feed.ids.has(item.id))continue;
            feed.ids.add(item.id);
            feed.items.push(item);
        }
        feed.next++;
        feed.ended=!batch.more;
        await display();
    }
    if(current())return {more:feed.items.length>end,pages:Math.max(1,Math.ceil(feed.items.length/size))};
}
async function displayX98CommunityPage(feed,source,page,state,current,loadRows){
    const recent=new Map();
    let recentBytes=0;
    function retain(hash,bytes){
        if(recentBytes+bytes.length<=x98CommunityLimit){
            recent.set(hash,bytes);
            recentBytes+=bytes.length;
        }
    }
    const read = rawPage => listX98CommunityProfiles(source,rawPage,current,retain);
    async function show(items){
        const images=items.map(item=>item.image);
        const missing=images.filter(image=>!recent.has(image.bit_image.md5));
        const files=missing.length?await loadRows(missing):[];
        const hydrated=new Map(files.filter(row=>row.data?.length>0&&row.data.length<=x98CommunityLimit).map(row=>[row.image.bit_image.md5,row.data]));
        const rows=images.map(image=>({image,data:recent.get(image.bit_image.md5)??hydrated.get(image.bit_image.md5)})).filter(row=>row.data);
        if(!current())return;
        if(!rows.length && images.length)throw new Error("Não foi possível carregar os arquivos dos perfis.");
        state.imageShareList=rows.map(row=>row.image);
        state.sharedDataList=rows;
    }
    try {
        const result=await readX98CompatiblePage(feed,page,read,current,show);
        if(!result)return;
        state.totalPages=result.pages;
        if(page>result.pages)state.currentPage=result.pages;
    } catch(error){
        throw error;
    }
}
async function listX98CommunityProfiles(source,page,isCurrent=()=>true,retain){
    if((source==="arts"||source==="like")&&!v.currentUser)throw new Error("Entre na sua conta para consultar seus perfis.");
    if(!Sr)throw new Error("A Comunidade está indisponível.");
    const query={company:Sr,page,per_page:10,order_by_date:source==="new",screen_type:w0(Xi.config,v.getCurrentCompany()??"")};
    const modelId=Number(v.getCurrentDevice()?.deviceType?.id);
    let response;
    if(source==="arts")response=await At.getUserBitImageList(query);
    else if(source==="like")response=await At.getUserLikes(query);
    else response=await At.getListByID({...query,screen_type:[query.screen_type]},[modelId]);
    if(response?.errCode!==0||!Array.isArray(response.data?.data)){
        if(Number(response?.response?.data?.code)===1)throw new Error("Sua sessão expirou. Entre novamente na sua conta.");
        throw new Error("Não foi possível carregar os perfis da Comunidade.");
    }
    const rows=response.data.data;
    const items=rows.filter(row=>/^config(?::|$)/.test(row?.bit_image?.screen_type)&&/^[a-f0-9]{32}$/i.test(row.bit_image.md5))
        .map(row=>({image:row,id:row.bit_image.id??row.bit_image.md5,hash:row.bit_image.md5,
            name:String(row.bit_image.title||"Perfil"),publication:x98PublicationInfo(row)}));
    const candidates=items.filter(item=>{
        const modelHint=Number(item.image.bit_image.width);
        return !modelHint || modelHint===modelId;
    });
    const matches=[];
    let failures=0;
    async function verify(item){
        let id=x98ProfileModels.get(item.hash);
        if(id===undefined){
            try{
                const file=await downloadX98CommunityFile(item.hash,isCurrent);
                id=rememberX98Model(item.hash,file.data);
                if(id===modelId && retain)retain(item.hash,file.data);
            }catch{failures++;return false;}
        }
        return id===modelId;
    }
    for(let start=0;start<candidates.length && isCurrent();start+=4){
        const batch=candidates.slice(start,start+4);
        const compatible=await Promise.all(batch.map(verify));
        matches.push(...batch.filter((item,index)=>compatible[index]));
    }
    if(isCurrent() && failures && !matches.length)
        throw new Error("Não foi possível ler os arquivos da Comunidade. Tente novamente.");
    return {items:matches,more:rows.length===query.per_page && (!Number.isInteger(response.data.totle_count)||page<response.data.totle_count),signature:JSON.stringify(rows.map(row=>row?.bit_image?.id??row?.bit_image?.md5))};
}
async function readX98CommunityProfile(hash){
    if(!v.currentUser||!/^[a-f0-9]{32}$/i.test(hash))throw new Error("Confira sua conta e selecione o perfil novamente.");
    const result=await downloadX98CommunityFile(hash);
    try{return decodeProfileX98Record(result.data);}
    catch{throw new Error("Não foi possível ler o perfil da Comunidade.");}
}
function x98PublicationInfo(image){
    const meta=image.bit_image,stamp=Number(meta.create_at?.secs_since_epoch)*1000;
    return {
        author:typeof image.user_name==="string"?image.user_name.slice(0,64):"",
        date:stamp>0&&Number.isFinite(+new Date(stamp))?new Date(stamp).toLocaleDateString("pt-BR"):"",
        version:String(meta.description??"").match(/^X98 HE · v(\d+\.\d+\.\d+) ·/)?.[1]??""
    };
}
function openX98Publication(row){
    if(!v.currentUser)throw new Error("Entre na sua conta para importar um perfil.");
    const device=v.getCurrentDevice(),index=device?.KB改键设置?.当前按键层;
    if(!device?.isOnline||Number(device.deviceType?.id)!==2964||device.deviceType.connect!=="usb")
        throw new Error("Conecte o X98 HE por USB para importar no slot ativo.");
    if(!Number.isInteger(index)||index<0||index>3)throw new Error("Confira o slot ativo e tente novamente.");
    if(!Number.isInteger(x98LocalPageIndex)||x98LocalPageIndex<0)throw new Error("A tela de perfis está indisponível.");
    if(!row?.data?.length||row.data.length>8*1024*1024||!/^config(?::|$)/.test(row.image?.bit_image?.screen_type))
        throw new Error("Esta publicação não contém um perfil de teclado compatível.");
    const publication=x98PublicationInfo(row.image);
    openX98ProfilePage(undefined,false,{device,index,publication,bytes:Buffer.from(row.data)});
}
function takeX98Publication(){
    const incoming=x98Incoming;
    x98Incoming=undefined;
    return incoming;
}
function openX98ProfilePage(index,downloads=false,incoming){
    if(!Number.isInteger(x98LocalPageIndex)||x98LocalPageIndex<0)return;
    x98Incoming=incoming;
    x98ProfileTarget=index;
    x98ProfileDownloads=downloads;
    v.currentHomePageIndex=x98LocalPageIndex;
}
function openX98ProfileDownloads(){
    openX98ProfilePage(undefined,true);
}
function openX98Community(view,resume){
    if(x98CommunityPageIndex<0||!Number.isInteger(x98CommunityPageIndex))throw new Error("A Comunidade está indisponível.");
    if(view==="arts"&&!v.currentUser){
        if(typeof window!=="undefined" && typeof x98AccountPageIndex==="number" && x98AccountPageIndex>=0){
            window.x98LoginImport=resume;
            window.x98AfterLogin=Date.now()+300000;
            v.currentHomePageIndex=x98AccountPageIndex;
            return;
        }
        throw new Error("Entre na sua conta para ver suas publicações. Após entrar, use Minhas publicações para continuar.");
    }
    x98CommunityView=view;
    v.currentHomePageIndex=x98CommunityPageIndex;
}
function readX98CommunityView(){
    return x98CommunityView;
}
function clearX98CommunityView(view){
    if(x98CommunityView===view)x98CommunityView=undefined;
}
function selectX98Slot(index){
    if(!isX98ProfileDevice()||!v.getCurrentDevice()?.isOnline||!Number.isInteger(index)||index<0||index>=4)return false;
    b.板载=index;
    return true;
}
function ProfileX98Page(){
    if(!isX98ProfileDevice())return d.jsx(yJ,{});
    return d.jsx("div",{className:"attackshark-profile-page",children:d.jsx(ProfileX98Panel,{})});
}
function ProfileX98Panel(){
    const host=h.useRef(null);
    const [error,setError]=h.useState(false);
    h.useEffect(()=>{
        let cancelled=false;
        let cleanup;
        import("./perfis-x98he.mjs").then(module=>{
            if(!cancelled&&host.current){
                cleanup=module.mountProfiles(host.current,x98ProfileTarget,x98ProfileDownloads,takeX98Publication());
                x98ProfileTarget=undefined;
                x98ProfileDownloads=false;
            }
        }).catch(()=>{if(!cancelled)setError(true)});
        return()=>{cancelled=true;cleanup?.()};
    },[]);
    return d.jsxs(d.Fragment,{children:[
        d.jsx("div",{ref:host}),
        error&&d.jsx("p",{role:"status",children:"Não foi possível abrir os perfis do teclado."})
    ]});
}
function profileX98LocalLabel(index,fallback){
    if(Number(v.getCurrentDevice()?.deviceType?.id)!==2964)return fallback;
    const names=readX98Names();
    return names?.[index]||fallback;
}
let x98Names;
function readX98Names(){
    if(x98Names)return x98Names;
    try{
        const slots=JSON.parse(localStorage.getItem("attackshark-x98he-profiles-v3")||"null");
        const names=Array.isArray(slots)?slots.map(item=>item?.name):JSON.parse(localStorage.getItem("attackshark-x98he-slot-names")||"{}");
        x98Names=Object.fromEntries(Object.entries(names??{}).filter(([,name])=>typeof name==="string"&&name.trim()).map(([index,name])=>[index,name.slice(0,64)]));
    }catch{x98Names={}}
    return x98Names;
}
window.addEventListener("attackshark-x98he-alias-change",()=>{x98Names=undefined});
window.addEventListener("attackshark-x98he-reset",()=>{
    const key="attackshark-x98he-profiles-v3";
    try{
        const slots=JSON.parse(localStorage.getItem(key)||"null");
        if(Array.isArray(slots))localStorage.setItem(key,JSON.stringify(slots.map(item=>item?.profile?{...item,needsRestore:true}:item)));
    }catch(error){console.warn("Não foi possível marcar os backups após o reset.",error)}
});
if(localStorage.getItem("attackshark-x98he-language-installed")!=="1"){
    localStorage.setItem("currentLanguage","pt");
    localStorage.setItem("attackshark-x98he-language-installed","1");
}
const x98UiSubscriptions=new Set();
let x98UiTimer;
function scheduleX98Ui(now){
    if(document.hidden||!x98UiSubscriptions.size)return;
    const rateLimit=v.currentHomePageIndex===kt.灯光设置页?12:60;
    let next=Infinity;
    for(const subscription of x98UiSubscriptions){
        const period=1000/Math.min(subscription.rate,rateLimit);
        next=Math.min(next,subscription.last+period);
    }
    x98UiTimer=setTimeout(tickX98Ui,Math.max(1,Math.ceil(next-now)));
}
function tickX98Ui(){
    x98UiTimer=undefined;
    if(document.hidden)return;
    const now=performance.now();
    const rateLimit=v.currentHomePageIndex===kt.灯光设置页?12:60;
    for(const subscription of x98UiSubscriptions){
        if(now-subscription.last<1000/Math.min(subscription.rate,rateLimit))continue;
        subscription.last=now;
        subscription.refresh();
    }
    if(x98UiTimer===undefined)scheduleX98Ui(now);
}
function rescheduleX98Ui(){
    clearTimeout(x98UiTimer);
    x98UiTimer=undefined;
    scheduleX98Ui(performance.now());
}
function subscribeX98Ui(rate,refresh){
    const subscription={rate,refresh,last:performance.now()};
    if(!x98UiSubscriptions.size)document.addEventListener("visibilitychange",rescheduleX98Ui);
    x98UiSubscriptions.add(subscription);
    rescheduleX98Ui();
    return()=>{
        x98UiSubscriptions.delete(subscription);
        if(!x98UiSubscriptions.size)document.removeEventListener("visibilitychange",rescheduleX98Ui);
        rescheduleX98Ui();
    };
}
function trackX98PointerActivity(state){
    let lastMove=performance.now(),timer;
    function update(){
        timer=undefined;
        const elapsed=performance.now()-lastMove;
        if(elapsed>=250&&state.isMouseMoving)state.isMouseMoving=false;
        const idle=Math.min(4,Math.floor(elapsed/1000));
        if(idle!==state.mouseIdleDuration)state.mouseIdleDuration=idle;
        if(idle<4)timer=setTimeout(update,Math.ceil(elapsed<250?250-elapsed:(idle+1)*1000-elapsed));
    }
    const onMove=()=>{
        const wake=state.mouseIdleDuration>3;
        lastMove=performance.now();
        if(!state.isMouseMoving)state.isMouseMoving=true;
        if(state.mouseIdleDuration)state.mouseIdleDuration=0;
        if(timer===undefined)timer=setTimeout(update,250);
        if(wake&&!document.hidden){
            const now=performance.now();
            for(const sub of x98UiSubscriptions){
                if(sub.rate<=1){sub.last=now;sub.refresh()}
            }
        }
    };
    timer=setTimeout(update,250);
    document.addEventListener("mousemove",onMove,{passive:true});
    document.addEventListener("click",onMove,true);
    document.addEventListener("keydown",onMove,true);
    return()=>{
        document.removeEventListener("mousemove",onMove);
        document.removeEventListener("click",onMove,true);
        document.removeEventListener("keydown",onMove,true);
        clearTimeout(timer);
    };
}
// Opt-in foreground matching. Names are compared locally, never written to an activity log.
function createX98SwitchService(){
    const storage="x98-app-slots-v1";
    let rules={enabled:false,apps:["","","",""]};
    let child, timer, last="", baseline=null, wanted=null, inFlight=false, owner=null, reason="";
    const validate=apps=>{
        if(!Array.isArray(apps)||apps.length!==4)throw Error("Confira os quatro slots.");
        const seen=new Set();
        return apps.map(line=>{
            if(typeof line!=="string"||line.length>180)throw Error("Lista de aplicativos inválida.");
            const entries=line.toLowerCase().split(",").map(name=>name.trim()).filter(Boolean);
            for(const name of entries){
                if(!/^[\p{L}\p{N} ._+-]+\.exe$/iu.test(name))throw Error("Use somente o nome do executável, por exemplo editor.exe.");
                if(seen.has(name))throw Error("Um aplicativo só pode estar ligado a um slot.");
                seen.add(name);
            }
            return entries.join(", ");
        });
    };
    try{
        const saved=JSON.parse(localStorage.getItem(storage));
        if(saved)rules={enabled:saved.enabled===true,apps:validate(saved.apps)};
    }catch{}
    function stop(){
        clearTimeout(timer);
        const proc=child;
        child=null;
        if(proc)proc.kill();
        last="";baseline=null;owner=null;
    }
    function pause(note){
        stop();
        reason=note||"Troca pausada. O slot atual fica fixo.";
        rules.enabled=false;
        try{localStorage.setItem(storage,JSON.stringify(rules))}catch{}
        window.dispatchEvent(new Event("x98-rules"));
    }
    function safeToSwitch(device){
        return rules.enabled && Number(device?.deviceType?.id)===2964 && device.isOnline &&
            device.deviceType.connect==="usb" && !device.deviceType.other?.isLayerSelectionDisabledOnDriver &&
            !v.isLoading && !v.isInitializingDevice && v.宏编辑.isRecord==="stop" &&
            !window.x98Operation && !x98Boot && !document.querySelector("dialog[open],.attackshark-slots[aria-busy=true],.slot-name-edit,.x98-test-pad") &&
            !x98RestoreRequests.has(device) && !x98SnapshotRequests.has(device) && !x98LightingRequests.has(device) &&
            !x98FnRequests.has(device) && !device.按键修改动作 && !device.磁轴?.模拟测试_是否开始 &&
            x98ConfirmedSlots.get(device)===device.KB改键设置?.当前按键层;
    }
    async function evaluateRule(name){
        if(!rules.enabled||inFlight||last!==name)return;
        const dev=v.getCurrentDevice();
        if(owner && (!dev?.isOnline||dev!==owner)){pause("Teclado desconectado. Reative após conferir o slot.");return;}
        if(!safeToSwitch(dev)){timer=setTimeout(()=>evaluateRule(name),900);return;}
        const current=dev.KB改键设置.当前按键层;
        if(!Number.isInteger(current)||current<0||current>3)return;
        const match=rules.apps.findIndex(line=>line.split(", ").includes(name));
        if(match<0 && baseline===null)return;
        if(match>=0 && baseline===null){baseline=current;owner=dev;}
        const target=match<0?baseline:match;
        if(target===current){if(match<0){baseline=null;owner=null;}return;}
        inFlight=true;
        try{
            const m=await import("./perfis-x98he.mjs");
            if(!safeToSwitch(dev)||dev!==v.getCurrentDevice()||last!==name||current!==dev.KB改键设置.当前按键层)return;
            wanted=target;
            await m.activateSlot(target,current);
            if(match<0){baseline=null;owner=null;}
            reason=match<0?"Perfil anterior restaurado.":"Regra ativa · Slot "+(target+1);
            window.dispatchEvent(new Event("x98-rules"));
        }catch(error){pause(error.message);xe.error(error.message,v.toastOptions)}
        finally{wanted=null;inFlight=false;if(last!==name && rules.enabled)queue(last)}
    }
    function queue(name){
        last=name;
        clearTimeout(timer);
        if(name)timer=setTimeout(()=>evaluateRule(name),750);
    }
    let seenSlot=null;
    window.addEventListener("attackshark-x98he-profile-confirmed",({detail})=>{
        if(!detail||detail.device!==v.getCurrentDevice())return;
        if(rules.enabled&&seenSlot!==null&&detail.index!==seenSlot&&detail.index!==wanted)pause();
        seenSlot=detail.index;
    });
    window.addEventListener("attackshark-x98he-reset",()=>{if(rules.enabled)pause()});
    window.addEventListener("beforeunload",stop);
    function start(){
        if(!rules.enabled||child)return;
        try{
            const req=window.require;
            const proc=req("process");
            if(proc.platform!=="win32")throw Error("Windows necessário.");
            // Fixed program with no user-controlled parameters. No title, command line or key data.
            const command=[
                "$ErrorActionPreference='Stop'",
                "[Console]::OutputEncoding=[Text.Encoding]::UTF8",
                "Add-Type -Namespace X98 -Name Foreground -MemberDefinition @'",
                '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();',
                '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(System.IntPtr h, out uint id);',
                "'@",
                "$last=''",
                "$parentId="+Number(proc.pid),
                "while($true){",
                "  try{$parent=[Diagnostics.Process]::GetProcessById($parentId);$parent.Dispose()}catch{break}",
                "  [uint32]$appId=0",
                "  $null=[X98.Foreground]::GetWindowThreadProcessId([X98.Foreground]::GetForegroundWindow(),[ref]$appId)",
                "  try{$p=[Diagnostics.Process]::GetProcessById($appId);$n=$p.ProcessName+'.exe';$p.Dispose()}catch{$n=''}",
                "  if($n -and $n -ne $last){[Console]::WriteLine($n);$last=$n}",
                "  Start-Sleep -Milliseconds 600",
                "}"
            ].join("\n");
            const exe=req("path").join(proc.env.SystemRoot,"System32","WindowsPowerShell","v1.0","powershell.exe");
            const worker=req("child_process").spawn(exe,["-NoProfile","-NonInteractive","-Command",command],
                {windowsHide:true,stdio:["ignore","pipe","ignore"]});
            child=worker;
            req("readline").createInterface({input:worker.stdout}).on("line",line=>{
                if(child===worker && line.length<256)queue(line.trim().toLowerCase());
            });
            const fail=()=>{
                if(worker!==child)return;
                pause("O Windows não permitiu identificar o aplicativo. Troca automática pausada.");
                xe.error(reason,v.toastOptions);
            };
            worker.once("error",fail);worker.once("exit",fail);
        }catch{pause("Troca automática indisponível neste ambiente.");throw Error(reason)}
    }
    if(rules.enabled)setTimeout(()=>{try{start()}catch{xe.error(reason,v.toastOptions)}},1500);
    return {
        read:()=>({...rules,apps:[...rules.apps]}),pause,
        status:()=>reason||(rules.enabled?"Ativa por USB · saída retorna ao perfil anterior.":"Desligada · escolha os programas abaixo."),
        configure(apps,enabled){
            const cleaned=validate(apps);
            if(enabled&&!cleaned.some(Boolean))throw Error("Escolha pelo menos um aplicativo.");
            const next={apps:cleaned,enabled:!!enabled};
            localStorage.setItem(storage,JSON.stringify(next));
            stop();rules=next;reason="";
            if(enabled)start();
            window.dispatchEvent(new Event("x98-rules"));
        }
    };
}
window.x98SwitchService=createX98SwitchService();


function decodeProfileX98Record(bytes){
    const maxBytes = 8 * 1024 * 1024;
    if (!bytes?.length || bytes.length > maxBytes) throw new Error("Tamanho de perfil inválido.");
    const input = Buffer.from(bytes);
    const parse = data => JSON.parse(data.toString("utf8").replace(/^\uFEFF/,""));
    let profile;
    if (/^[\s\uFEFF]*\{/.test(input.subarray(0,256).toString("utf8"))) {
        try { profile = parse(input); } catch { /* Try the compressed record below. */ }
    }
    if (!profile) {
        const wrapped = (input[0] === 31 && input[1] === 139) ||
            ((input[0] & 15) === 8 && ((input[0] << 8) + input[1]) % 31 === 0);
        const inflater = new ui.Inflate({raw:!wrapped});
        let size = 0;
        inflater.onData = chunk => {
            size += chunk.length;
            if (size > maxBytes) throw new Error("Perfil muito grande.");
            inflater.chunks.push(chunk);
        };
        inflater.push(input,true);
        if (inflater.err || !inflater.result) throw new Error("Arquivo de perfil inválido.");
        profile = parse(Buffer.from(inflater.result));
    }
    if(!profile || typeof profile!=="object" || Array.isArray(profile))throw new Error("Perfil inválido.");
    return profile;
}
async function publishX98Profile(profile){
    if(!v.currentUser)throw new Error("Entre na sua conta para publicar um perfil.");
    const device=v.getCurrentDevice()?.deviceType;
    if(Number(device?.id)!==2964)throw new Error("Selecione o Attack Shark X98 HE para publicar.");
    const {company,id,displayName,name}=device;
    const dimensions=At.idToWidthAndHeight(id);
    const payload=b_.encodeAndCompressConfig({
        ...profile,fnLayers:undefined,deviceType:{company,id,displayName,name},isShared:true
    });
    if(!payload.length)throw new Error("Não foi possível preparar o perfil para publicação.");
    const result=await At.shareBitImage(Sr,profile.name,"X98 HE · v__X98_RELEASE__ · "+(profile.lighting?profile.lighting.type==="LightOff"?"RGB desligado":"Com RGB":"Sem RGB")+" · "+(profile.magnetismModes?.length?"Ajustes magnéticos":"Teclas"),
        dimensions?.width??0,dimensions?.height??0,w0(Xi.config,v.getCurrentCompany()??""),payload);
    if(result?.errCode!==0){
        const code=Number(result?.response?.data?.code);
        if(code===1)throw new Error("Sua sessão expirou. Entre novamente na sua conta.");
        if(code===2)throw new Error("Essa configuração já foi publicada.");
        throw new Error("A Comunidade não confirmou a publicação. Confira Minhas publicações antes de tentar novamente.");
    }
}
function startX98Shell(){
    const app=document.getElementById("app");
    const skip=document.createElement("button");
    skip.type="button";
    skip.className="x98-skip";
    skip.textContent="Pular para o conteúdo";
    skip.addEventListener("focus",()=>{skip.textContent=v.languageCode==="pt"?"Pular para o conteúdo":"Skip to content"});
    skip.addEventListener("click",()=>{
        const content=app.querySelector(".x98-welcome-controls,.x98-stage main")??app.querySelector(".x98-stage");
        if(!content)return;
        content.tabIndex=-1;
        content.focus();
    });
    app.before(skip);
    x98ObserveHostLocks();
    x98ObservePhysicalLamps();
    Are({div:app});
}
if(localStorage.getItem("x98-backup-journal-v1")){
    const host=document.getElementById("app");
    import("./perfis-x98he.mjs").then(module=>{
        try{module.recoverLocalBackup();}
        catch(error){
            const message=document.createElement("p"),save=document.createElement("button");
            message.textContent=error.message||"A recuperação do backup local está pendente.";
            message.setAttribute("role","alert");
            save.type="button";save.textContent="Exportar dados para recuperação";
            save.setAttribute("data-slot","button");save.setAttribute("data-variant","outline");
            save.onclick=()=>module.exportBackupRecovery();
            host.replaceChildren(message,save);
            return;
        }
        startX98Shell();
    }).catch(()=>{
        host.textContent="Não foi possível carregar a recuperação do backup local. Os dados continuam no PC.";
        host.setAttribute("role","alert");
    });
}else startX98Shell();
if(v.languageCode==="pt")document.documentElement.lang="pt-BR";
window.addEventListener("languageChanged",event=>{
    document.documentElement.lang=event.detail==="pt"?"pt-BR":String(event.detail||"en");
});
export{createX98ProfileFeed,readX98CompatiblePage,displayX98CommunityPage,listX98CommunityProfiles,readX98CommunityProfile,downloadX98CommunityFile,openX98LightingPage,readX98SlotLighting,mountX98Picker,X98MacroAction,X98Playback,X98MacroEmpty,X98MacroHint,X98Prefs,X98Account,X98Pager,X98CommunityPageState,X98CommunityShell,watchX98CommunityPage,isX98ProfileDevice,v as perfilState,Hl as perfilStore,Zn as perfilRecords,Ye as perfilPaths,decodeProfileX98Record,openX98KeyTest,publishX98Profile,openX98Community,readX98CommunityView,clearX98CommunityView,openX98ProfileDownloads,x98PublicationColumns,X98CommunityDownloadButton,readX98ConfiguredRate,readX98UsbIntervals,formatX98UsbIntervals,formatX98RateDiagnostics,requestX98Lighting,requestX98Snapshot,requestX98Restore,selectX98Slot,x98KeyLabel,bindX98Backdrop,ProfileX98FnControls,ProfileX98LightHeader,ProfileX98LightingTabs,ProfileX98EffectButton,ProfileX98Action,ProfileX98SaveEffect,ProfileX98LightParameters,X98LightStudio,ProfileX98RgbBrush,ProfileX98LayerControls,ProfileX98PerKeyPreview,useX98StudioIntensity,applyX98LightEffect,x98LightingText,X98Picker};
export{x98RateSummary};
export{x98MountStarBlack,x98NavigateKeys,x98EngraveKey,x98KeycapOverlay,x98BindKeyFeedback,x98SpectrumHue,X98SectionHeader,X98FnWorkspace,
'@
$bundle = Replace-Once $bundle 'Are({div:document.getElementById("app")});export{' $initialization
$bundle = $bundle.Replace('#74EBD5', '#ffd634').Replace('#74ebd5', '#ffd634')

$x98UsbIntervalProbe = @'
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$devices = @(Get-PnpDevice -PresentOnly | Where-Object InstanceId -Match '^USB\\VID_3151&PID_5029\\')
if ($devices.Count -ne 1) { '[]'; return }
$id = $devices[0].InstanceId
$parent = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_Parent').Data
$port = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_Address').Data
$native = @"
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;

public static class X98HubInterval {
    private static Guid HubInterface = new Guid("f18a0e88-c30c-11d0-8815-00a0c906bed8");

    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    private static extern int CM_Get_Device_Interface_List_SizeW(out uint length, ref Guid guid, string instance, uint flags);
    [DllImport("cfgmgr32.dll", CharSet=CharSet.Unicode, ExactSpelling=true)]
    private static extern int CM_Get_Device_Interface_ListW(ref Guid guid, string instance, [Out] char[] list, uint length, uint flags);
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, ExactSpelling=true, SetLastError=true)]
    private static extern SafeFileHandle CreateFileW(string path, uint access, uint share, IntPtr security,
        uint disposition, uint flags, IntPtr template);
    [DllImport("kernel32.dll", SetLastError=true)]
    private static extern bool DeviceIoControl(SafeFileHandle handle, uint code, byte[] input, int inputLength,
        [Out] byte[] output, int outputLength, out int size, IntPtr overlapped);

    public static int[] Read(string parent, uint port) {
        uint length;
        if (String.IsNullOrEmpty(parent) || port < 1 || port > 127 ||
            CM_Get_Device_Interface_List_SizeW(out length, ref HubInterface, parent, 0) != 0 ||
            length < 3 || length > 4096) return new int[0];
        char[] interfaces = new char[length];
        if (CM_Get_Device_Interface_ListW(ref HubInterface, parent, interfaces, length, 0) != 0)
            return new int[0];
        string[] paths = new string(interfaces).Split(new[]{'\0'}, StringSplitOptions.RemoveEmptyEntries);
        if (paths.Length != 1) return new int[0];
        using (SafeFileHandle handle = CreateFileW(paths[0], 0x40000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero)) {
            if (handle.IsInvalid) throw new Win32Exception(Marshal.GetLastWin32Error());
            byte[] input = new byte[1024], output = new byte[1024];
            Buffer.BlockCopy(BitConverter.GetBytes(port), 0, input, 0, 4);
            int size;
            // IOCTL_USB_GET_NODE_CONNECTION_INFORMATION_EX targets the parent hub.
            if (!DeviceIoControl(handle, 0x220448, input, input.Length, output, output.Length, out size, IntPtr.Zero))
                throw new Win32Exception(Marshal.GetLastWin32Error());
            return Parse(output, size, port);
        }
    }

    public static int[] Parse(byte[] bytes, int size, uint port) {
        // The legacy IOCTL reports up to High-Speed. Reject USB 3.x descriptors.
        if (size < 35 || size > bytes.Length || BitConverter.ToUInt32(bytes, 0) != port ||
            bytes[4] != 18 || bytes[5] != 1 || BitConverter.ToUInt16(bytes, 6) >= 0x0300 ||
            BitConverter.ToUInt16(bytes, 12) != 0x3151 || BitConverter.ToUInt16(bytes, 14) != 0x5029 ||
            bytes[22] == 0 || bytes[23] != 2 || bytes[24] != 0) return new int[0];
        // Parse USB_NODE_CONNECTION_INFORMATION_EX and USB_PIPE_INFO with the
        // packed or naturally aligned layout, validating every endpoint header.
        foreach (int countOffset in new[]{27,28}) {
            int count = BitConverter.ToInt32(bytes, countOffset);
            if (count < 1 || count > 30 || BitConverter.ToInt32(bytes, countOffset + 4) != 1) continue;
            int first = countOffset + 8;
            foreach (int stride in new[]{11,12}) {
                if (first + count * stride > size) continue;
                List<int> intervals = new List<int>();
                bool valid = true;
                for (int i = 0; i < count; i++) {
                    int offset = first + i * stride;
                    if (bytes[offset] != 7 || bytes[offset+1] != 5) { valid = false; break; }
                    if ((bytes[offset+2] & 128) == 0 || (bytes[offset+3] & 3) != 3) continue;
                    int interval = bytes[offset+6];
                    if (interval < 1 || interval > 16) { valid = false; break; }
                    intervals.Add(interval);
                }
                if (valid) return intervals.ToArray();
            }
        }
        return new int[0];
    }
}
"@
Add-Type -TypeDefinition $native
$values = [X98HubInterval]::Read($parent, $port)
ConvertTo-Json -InputObject @($values) -Compress
'@
$encodedUsbProbe = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($x98UsbIntervalProbe.Replace("`r`n", "`n")))
$bundle = Replace-Once $bundle '__X98_USB_INTERVAL_PROBE__' $encodedUsbProbe
$indicatorSource = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'Indicadores-Windows.cs')).Replace("`r`n", "`n")
$indicatorCommand = "`$ErrorActionPreference='Stop'`nAdd-Type -ReferencedAssemblies 'System.dll','System.Windows.Forms.dll' -TypeDefinition @'`n" +
    $indicatorSource.TrimEnd() + "`n'@`n[X98WindowsIndicators]::Run()"
$encodedIndicatorObserver = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($indicatorCommand))
if ($encodedIndicatorObserver.Length -gt 30000) { throw 'O observador de indicadores excede o limite de lançamento do Windows.' }
$bundle = Replace-Once $bundle '__X98_INDICATOR_OBSERVER__' $encodedIndicatorObserver
$x98WindowsTestKeys = @'
$ErrorActionPreference = 'Stop'
Add-Type -ReferencedAssemblies 'System.dll','System.Windows.Forms.dll' -TypeDefinition @"
using System;
using System.Collections.Concurrent;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

public static class X98TestWindowsKeys
{
    private const int LeftWin = 0x5b, RightWin = 0x5c;
    private static readonly ConcurrentQueue<string> pending = new ConcurrentQueue<string>();
    private static readonly HookProc callback = OnKey;
    private static volatile bool armed;
    private static IntPtr window, hook;
    private static bool left, right;

    public static void Run(long handle)
    {
        window = new IntPtr(handle);
        if (!IsWindow(window)) throw new ArgumentException("Invalid test window.");
        hook = SetWindowsHookExW(13, callback, GetModuleHandleW(null), 0);
        if (hook == IntPtr.Zero) throw new System.ComponentModel.Win32Exception();
        var commands = new Thread(() =>
        {
            try
            {
                string command;
                while ((command = Console.ReadLine()) != null) armed = command == "1";
            }
            finally { Environment.Exit(0); }
        });
        commands.IsBackground = true;
        commands.Start();
        try
        {
            using (var timer = new System.Windows.Forms.Timer { Interval = 12 })
            {
                timer.Tick += (sender, args) =>
                {
                    string input;
                    while (pending.TryDequeue(out input)) Console.WriteLine(input);
                    Console.Out.Flush();
                    if (!IsWindow(window)) Application.ExitThread();
                };
                Console.WriteLine("ready");
                Console.Out.Flush();
                timer.Start();
                Application.Run();
            }
        }
        finally { UnhookWindowsHookEx(hook); }
    }

    public static bool ShouldHandle(int vk, bool down, bool inTest, bool wasDown)
    {
        return (vk == LeftWin || vk == RightWin) && (wasDown || (down && inTest));
    }

    private static IntPtr OnKey(int code, IntPtr message, IntPtr data)
    {
        if (code != 0 || (!armed && !left && !right))
            return CallNextHookEx(hook, code, message, data);
        int type = message.ToInt32();
        bool down = type == 0x100 || type == 0x104;
        if (!down && type != 0x101 && type != 0x105)
            return CallNextHookEx(hook, code, message, data);
        bool inTest = armed && GetForegroundWindow() == window;
        if (!inTest && !left && !right) return CallNextHookEx(hook, code, message, data);
        int vk = Marshal.ReadInt32(data);
        if (vk != LeftWin && vk != RightWin) return CallNextHookEx(hook, code, message, data);

        bool isLeft = vk == LeftWin;
        bool previous = isLeft ? left : right;
        if (!ShouldHandle(vk, down, inTest, previous)) return CallNextHookEx(hook, code, message, data);
        if (isLeft) left = down;
        else right = down;
        if (inTest && down != previous)
            pending.Enqueue((isLeft ? "MetaLeft" : "MetaRight") + (down ? " down" : " up"));
        return new IntPtr(1);
    }

    private delegate IntPtr HookProc(int code, IntPtr message, IntPtr data);
    [DllImport("kernel32.dll", ExactSpelling = true, CharSet = CharSet.Unicode)]
    private static extern IntPtr GetModuleHandleW(string name);
    [DllImport("user32.dll", SetLastError = true, ExactSpelling = true)]
    private static extern IntPtr SetWindowsHookExW(int id, HookProc callback, IntPtr module, uint thread);
    [DllImport("user32.dll")]
    private static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr message, IntPtr data);
    [DllImport("user32.dll")]
    private static extern bool UnhookWindowsHookEx(IntPtr hook);
    [DllImport("user32.dll")]
    private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    private static extern bool IsWindow(IntPtr window);
}
"@
'@
$encodedWindowsTestKeys = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($x98WindowsTestKeys))
$bundle = Replace-Once $bundle '__X98_WINDOWS_TEST_KEYS__' $encodedWindowsTestKeys
$bundle = $bundle.Replace('__X98_RELEASE__',$releaseDisplay).Replace('__X98_OEM__',$release.DriverVersion)
# Keep the art in the existing stylesheet and apply it in the same file transaction.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$visualNames = [ordered]@{
    'X98-HE-ortografico.webp' = '--x98-star-black-image'
    'X98-HE-perspectiva.webp' = '--x98-star-black-perspective'
}
$artArchive = [IO.Compression.ZipFile]::OpenRead($visualSource)
try {
    if ($artArchive.Entries.Count -ne $visualNames.Count) { throw 'O pacote de imagens 3D está incompleto.' }
    $visualStyles = foreach ($name in $visualNames.Keys) {
        $entry = $artArchive.GetEntry($name)
        if (!$entry -or $entry.Length -le 0 -or $entry.Length -gt 2MB) { throw "Asset visual inválido: $name" }
        $stream = $entry.Open()
        $bytes = [IO.MemoryStream]::new()
        try {
            $stream.CopyTo($bytes)
            '  ' + $visualNames[$name] + ':url("data:image/webp;base64,' + [Convert]::ToBase64String($bytes.ToArray()) + '");'
        } finally {
            $stream.Dispose()
            $bytes.Dispose()
        }
    }
} finally {
    $artArchive.Dispose()
}
$logoStyle = '  --x98-brand-logo:url("data:image/svg+xml;base64,' +
    [Convert]::ToBase64String([IO.File]::ReadAllBytes($logoSource)) + '");'
$css = [IO.File]::ReadAllText($styleSource) + [char]10 + ':root {' + [char]10 +
    (($visualStyles + $logoStyle) -join [char]10) + [char]10 + '}' + [char]10
$generated = [ordered]@{
    'index.html' = $encode.GetBytes($index)
    'js/index.b078bf5f.js' = $encode.GetBytes($bundle)
    'js/67e4ec02.js' = $encode.GetBytes($fn)
    'js/dbafaf46.js' = $encode.GetBytes($keyboardView)
    'js/9a7b8830.js' = $encode.GetBytes($lightingView)
    'js/d55224a4.js' = $encode.GetBytes($communityView)
    'js/3ce44458.js' = $encode.GetBytes($geometryView)
    'js/4bd6fab6.js' = $encode.GetBytes($keyboardRtView)
    'js/perfis-x98he.mjs' = $encode.GetBytes([IO.File]::ReadAllText($featureSource).Replace('__X98_RELEASE__',$releaseDisplay))
    'assets/perfis-x98he.css' = $encode.GetBytes($css)
}
foreach ($page in $pages) { $generated.Add(('js/'+$page.File),$encode.GetBytes($views[$page.Key])) }
$surface = @{
    'index.html' = './assets/perfis-x98he.css'
    'js/index.b078bf5f.js' = 'displayX98CommunityPage,'
    'js/9a7b8830.js' = 'ProfileX98LightParameters'
    'js/d55224a4.js' = 'displayX98CommunityPage(x98Feed'
    'js/e46f8f92.js' = 'X98CommunityPageState'
    'js/perfis-x98he.mjs' = 'export function mountProfiles'
}
foreach ($relative in $surface.Keys) {
    if (!$encode.GetString($generated[$relative]).Contains($surface[$relative])) {
        throw "O ponto de integração esperado não apareceu em $relative."
    }
}
$prior = @{
    'assets/perfis-x98he.css' = 'D401286B8AB5CB364746234F635A59D8AFCFE9CFBB538FB2C3E75CE703348A9C'
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/3ce44458.js' = '55EEB491B690BEEFD4541AC0EE3A3434F2C31E79A3B81B4E0BDD546A5D1C1E6A'
    'js/4bd6fab6.js' = 'F343C32E874B3C4235658AF63AEB7C7C9582896D90279C2AA1D7A932666CE315'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/671fea15.js' = '0882AF892254694A38E849C7A035601611BADA229990F31C8705E134104D0F49'
    'js/67e4ec02.js' = 'BD86F8F8A09B1DF830C826183DC0F3EA443D6BB05CB3B57A257D21DC353AC612'
    'js/68996278.js' = '551A2022FD927E501EB5B49ED6B24441485A0DE79A1782124C219DE2B4D67639'
    'js/9a7b8830.js' = '89C3CFBE1F5D81D535A79D2D294C5D3D1661EC849CF1CE927243C9C38AC4C4CF'
    'js/d55224a4.js' = '4DCFC607F6BA43A46857611A4C61438DA64F306EFD5ADFA239B43D0FEF46552A'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/index.b078bf5f.js' = '9A0D601CD89706E1D305D014BF69C5F1D69D8B0971C260DA768FE6ACF434B1E4'
    'js/perfis-x98he.mjs' = '4E2E3DC84C5A3FAF91A9D65E163489A08A9C487B61A967CB4060856A7D28EAA2'
}
$previousCandidate = $prior.Clone()
$previousCandidate['js/index.b078bf5f.js'] = 'E5B832B3BE4781D722A609EB606DC1CA1F381CDE9339592EC8580D891A785131'
$previousCandidate['js/perfis-x98he.mjs'] = '1871C585A762D2C1D2D0067D57AC7AA67EB483E75AE3984C42B83A53F4981DA9'
$receiptCandidate = $previousCandidate.Clone()
$receiptCandidate['js/index.b078bf5f.js'] = 'BB745DA7E8921FDA8FE35C4CC15AC2E0D663865089E15631FAD0287CF827AD32'
$receiptCandidate['js/perfis-x98he.mjs'] = '94A69FB7B7D63B5799F3DFA09B859F1172B9899A9712849D730FB92AEC9E897D'
$readRateCandidate = $receiptCandidate.Clone()
$readRateCandidate['js/index.b078bf5f.js'] = '38EFFD79445815F0404EFEB43D116B9D9D0291B5150965391E6D83ED254C759F'
$rateEchoCandidate = $readRateCandidate.Clone()
$rateEchoCandidate['js/index.b078bf5f.js'] = '3C8150C663082C758D211B49FCBBCEFFEF0467CC18C1B8408E8BEB70A011F966'
$rateEchoCandidate['js/perfis-x98he.mjs'] = 'F77F54A83BEEF93C37934790AEA21E59F5BC20531D5BC62B54F81EF86A318544'
$rateEchoCandidate['assets/perfis-x98he.css'] = '892019486DD4E3D4C21F33AA84AC2B5D9CEC4EDE05FB1C7B46F830E74BEF40A0'

$p1Candidate = @{
    'assets/perfis-x98he.css' = '3BC72C0E4AFB2FC4D26788B9772F022A79C8A0749B0EF8AC36806803D2783B5C'
    'index.html' = '471783936C6C5A28E351368EE30CB9105BC7B7D8D16518D512F89CFC6DFC3A39'
    'js/3ce44458.js' = 'D1593722259E05FD0775CFA3AEB3FE9E0BB274602CD21171B01B7DB3763A0558'
    'js/4bd6fab6.js' = 'EA25D92C95B0B598ED9BBDB4EA107A4CD063E4253B10BA92705CA4EB7D134059'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/671fea15.js' = '0882AF892254694A38E849C7A035601611BADA229990F31C8705E134104D0F49'
    'js/67e4ec02.js' = 'BD86F8F8A09B1DF830C826183DC0F3EA443D6BB05CB3B57A257D21DC353AC612'
    'js/68996278.js' = '551A2022FD927E501EB5B49ED6B24441485A0DE79A1782124C219DE2B4D67639'
    'js/9a7b8830.js' = '0F18FA1A9B97C08397B832F28FBAE01995FAC360A97185C7B2FB06AED9311A54'
    'js/d55224a4.js' = 'A8BF73827AFC9FFF5675A07219DAB67101E6AC5DBD6A593A2FB0B43DFFA011D7'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/index.b078bf5f.js' = 'C2FAD03B85594B089DEA6A2A9A611CFE308BCE512FCF953A4F686859B67D0CFE'
    'js/perfis-x98he.mjs' = 'FC33EE5402D0B54381498E78D5C60B1C3B2AE190652AB4636BEBC9DC4B3EBB73'
}

# A source checkout and the packaged installer can generate different line endings.
# Compare the P1 candidate and the current build by canonical text. OEM and older releases retain exact hashes.
function Test-X98CandidateText([string]$Path, [byte[]]$Expected) {
    if (![IO.File]::Exists($Path) -or (Get-Item -LiteralPath $Path).Length -gt (2L * $Expected.Length)) {
        return $false
    }
    $utf8 = New-Object Text.UTF8Encoding($false,$true)
    try {
        $actualText = $utf8.GetString([IO.File]::ReadAllBytes($Path)).Replace("`r`n","`n")
        $expectedText = $utf8.GetString($Expected).Replace("`r`n","`n")
        return [string]::Equals($actualText,$expectedText,[StringComparison]::Ordinal)
    } catch [Text.DecoderFallbackException] {
        return $false
    }
}
function Test-X98PriorCandidateText([string]$Path, [string[]]$ExpectedHash, [long]$MaxLength) {
    if (![IO.File]::Exists($Path) -or (Get-Item -LiteralPath $Path).Length -gt $MaxLength) { return $false }
    $utf8 = New-Object Text.UTF8Encoding($false,$true)
    $hash = [Security.Cryptography.SHA256]::Create()
    try {
        $text = $utf8.GetString([IO.File]::ReadAllBytes($Path)).Replace("`r`n","`n")
        $actual = [BitConverter]::ToString($hash.ComputeHash($utf8.GetBytes($text))).Replace('-','')
        return $ExpectedHash -ccontains $actual
    } catch [Text.DecoderFallbackException] {
        return $false
    } finally {
        $hash.Dispose()
    }
}
$cleanMatch = $true
$priorMatch = $true
$previousCandidateMatch = $true
$receiptCandidateMatch = $true
$readRateCandidateMatch = $true
$rateEchoCandidateMatch = $true
$p1CandidateMatch = $true
$stableCandidateMatch = $true
$stableCandidate = $p1Candidate.Clone()
$stableCandidate['js/d55224a4.js'] = '7AC27D8A98E50C985589E1534BC8F8F8F3F3810330A8936314F75C2CD2073897'
$stableCandidate['js/index.b078bf5f.js'] = '7A525C56B3489B63615BB9816B366D52C48CE6724D7B59E7D93BD506B3E4A0B4'
$stableCandidate['js/perfis-x98he.mjs'] = '6B11B70282425E01EBCB67268C671B4F4989EFBE389A28AAEF757CCCB45A871C'
$currentMatch = $true
$previousRateMatch = $true
# Both native 1.3.0 rate builds use the same profiles module.
$previousRateHashes = @{
    'js/index.b078bf5f.js' = @(
        'B1FB1341F0D98EB94C82866E5705F43BB74799707B3478D72653FAB65DB43385'
        '798524674884802BF389C330B3336638928B0D442F0A97B1028C2F8850787976'
    )
    'js/perfis-x98he.mjs' = 'C263ED1557C3F2CB7871625587AAB382C2A978F56084EE9A967551F54EB66922'
    'assets/perfis-x98he.css' = '17DFEC83ED30D15D659315E835FB4F63694428277A6C82A5ABAAECD9EAA60318'
}
$priorDiagnosticsMatch = $true
$priorDiagnosticsHashes = $previousRateHashes.Clone()
$priorDiagnosticsHashes['js/index.b078bf5f.js'] = 'E249808F3E4BD9A61EC5273D76FA3C1BAF1887D6C04F9C41A94B6154B473BFD7'
$priorDiagnosticsHashes['js/perfis-x98he.mjs'] = '4E0873748A8E9EEFEC6CA9EB4E0F0C65C65C2391102847CA4779157227E0C174'
$usbSummaryMatch = $true
$usbSummaryHashes = @{
    'js/index.b078bf5f.js' = '2270A5DC2565B4E56311EB07C88490D408DA714F4064DB4B67A54AB46848DBBC'
    'js/perfis-x98he.mjs' = 'FD4FBBD85CA8ECC865B849D6F2BD424DCDD0F0A5A6DFAF65D819E30088D58F63'
    'assets/perfis-x98he.css' = '7CFCC7AB0B4065AF36D746DE00567794CB4DC2BFD65F85D4E26241CDE533BEB4'
}
$quickTestCandidateMatch = $true
$quickTestCandidateHashes = @{
    'js/index.b078bf5f.js' = '6D9BAC66D17C4A1171E0ECE2389A311EC9C4577127B89401C3960134224CC542'
    'js/perfis-x98he.mjs' = 'A6E8FB0B516A4191B43541873680EAFF7691324F4824E659BFED55C4E19BBC0A'
    'assets/perfis-x98he.css' = '4E648948C9B947FDFA3C39ACE7999BDA50D009B4FDA2E068985A32E30D0620DB'
}
$confirmedRateCandidateMatch = $true
$confirmedRateCandidateHashes = $quickTestCandidateHashes.Clone()
$confirmedRateCandidateHashes['js/index.b078bf5f.js'] = '49195ECBEA7733DCC0CB8C759139088E7C2D9F7000BB893CC07B52AF446B5292'
$globalRateCandidateMatch = $true
$globalRateCandidateHashes = @{
    'index.html' = '471783936C6C5A28E351368EE30CB9105BC7B7D8D16518D512F89CFC6DFC3A39'
    'js/index.b078bf5f.js' = '9F471FF80CC7E009A67445217A51AAFD2283B2CD590E91AACCC6D4830A770018'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = 'D9473C570D290EB3745451DB8D72259A09551FF83E7140543AD09E9F72F86071'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = '0882AF892254694A38E849C7A035601611BADA229990F31C8705E134104D0F49'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = 'F7DABC5AE56EDF5B252CD809C2E5C4C4A9200AF6695CEE9F3A741EF344F7BC6C'
    'assets/perfis-x98he.css' = '4E648948C9B947FDFA3C39ACE7999BDA50D009B4FDA2E068985A32E30D0620DB'
}
$uxCandidateMatch = $true
$uxCandidateHashes = $globalRateCandidateHashes.Clone()
$uxCandidateHashes['js/index.b078bf5f.js'] = '591640E7BF121619CCA6B252F328989184ECAA5020064082E177642C2E36ECB5'
$uxCandidateHashes['js/perfis-x98he.mjs'] = '409061506C3E44129C5AFF0C489E396DB4277898051C377F2174304B693B48FB'
$uxCandidateHashes['assets/perfis-x98he.css'] = 'F4748D8B6D7526494E5EBE0F3E4223C07F2B905B8B3C3003C25DC173F7AE0975'
$calibrationCandidateMatch = $true
$calibrationCandidateHashes = $uxCandidateHashes.Clone()
$calibrationCandidateHashes['js/index.b078bf5f.js'] = '9EF2504DB30E2ADDBF258D28C53B42B1D26C5026F3E42A511EAA00E4F5C15B2D'
$calibrationCandidateHashes['js/perfis-x98he.mjs'] = 'CA1587E076144FB7F6964041B5563A545F9A26386A057C14276E45297D231819'
$calibrationCandidateHashes['assets/perfis-x98he.css'] = '2398A6AA737D44170E01F1A7BA9244F13D0C5A290FC4DF2E1698274BB8E9409D'
$travelReportCandidateMatch = $true
$travelReportCandidateHashes = $calibrationCandidateHashes.Clone()
$travelReportCandidateHashes['js/index.b078bf5f.js'] = 'C0C91859743A0254884E99C4504BC16546741702A6E925EC832B24E211828CF6'
$travelReportCandidateHashes['assets/perfis-x98he.css'] = 'F473EEA021501389BCCA354592411BD3D6D74810A92B8502AC6766FE784BCE69'
$calibrationResultCandidateMatch = $true
$calibrationResultCandidateHashes = $calibrationCandidateHashes.Clone()
$calibrationResultCandidateHashes['js/index.b078bf5f.js'] = 'C30969991B3253A81227AD20C67E25D8A7F4B90421D7E7FD34C02C3A1215E704'
$calibrationResultCandidateHashes['assets/perfis-x98he.css'] = 'E22922942AFF2723C11DE3D4653CC28A4320BCFF998E0FDD49C83D202E875949'
$restructuredCandidateMatch = $true
$restructuredCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = 'EC9210F99BBD169317560CBECCAFFF62C56EA6B614340B104F5B126AEA87EEF6'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = 'ED0D5CD6FDEAAB78A35AF592DE9181CD4B54CF2E6BCDE54C19DD9FDFCC3CB345'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = 'A63C9E0505016C4F632E7B31F9D9FE0FF67E1C50B58639AAB9271845FE088FAB'
    'js/4bd6fab6.js' = '2FF7E7F918D1DE79A07B37787A5636BB820428310A510B549D1ECC07BBA59D51'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '2572D7F02CD77331236D5F86C809EB0BEDB2F1725A62E2F52D3C2D2B271AEB9C'
    'assets/perfis-x98he.css' = '72E9CEB519D91547E939FC8F1171E1A1957D52EFE3447FA79CC5E8CE6E2AE852'
}
$layoutCandidateMatch = $true
$layoutCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = '7233954B2579D56C0409247900D7DD85C15C482BD2F9560567B595B9DF30DCCC'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = '4F097E053E2475F9F0C1F2B9B69B3A6EB0228D1B1EDDDDA6B15695D320DE57E8'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '2572D7F02CD77331236D5F86C809EB0BEDB2F1725A62E2F52D3C2D2B271AEB9C'
    'assets/perfis-x98he.css' = '3909D33A593B62FB579FED59D265A14D53B42DD3491FCED9ECEC0DAB20C6D701'
}
$referenceCandidateMatch = $true
$referenceCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = '420AA4A2EB1702DEB264F3914B5559F68608A18152511547E9569FAEE88D185B'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = '4F097E053E2475F9F0C1F2B9B69B3A6EB0228D1B1EDDDDA6B15695D320DE57E8'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '2572D7F02CD77331236D5F86C809EB0BEDB2F1725A62E2F52D3C2D2B271AEB9C'
    'assets/perfis-x98he.css' = '4D29B925F8B6AE4A6D2AEC32AC0500C0E60FD6A9EF2AC222689C4E246736BEC5'
}
$starBlackCandidateMatch = $true
$starBlackCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = 'E5AE88AFA82ADD18FF91D33F9E4FF2DE930DBCD9A09432FC10D5B64F3DBA7A4B'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = '4F097E053E2475F9F0C1F2B9B69B3A6EB0228D1B1EDDDDA6B15695D320DE57E8'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '2572D7F02CD77331236D5F86C809EB0BEDB2F1725A62E2F52D3C2D2B271AEB9C'
    'assets/perfis-x98he.css' = '5A0C1B9332942F2F2C58D8750F786DDD97B947ACEDF952E1712256DFDB54ED38'
}
$navigationCandidateMatch = $true
$navigationCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = '4F6CA49A5C8B95FCFE84F98E7F7B2F78F2B040ACD3592E68DE79DACA9CB7B07F'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = '4F097E053E2475F9F0C1F2B9B69B3A6EB0228D1B1EDDDDA6B15695D320DE57E8'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = '19AE6DC9E1088FC1581CC9DB58FCB6C5122FF8C599003271D0DE9BAD63D86374'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '7DD23C162B73C2403DCCF328B8D38EEB244E5BDDEA5B364450F5B2076C80E3B8'
    'assets/perfis-x98he.css' = '23BD6BACFDF87EE38D9EEF28524FC5A0CC72173E5EA93477EAD98A7791858C6F'
}
$polishCandidateMatch = $true
$polishCandidate = @{
    'index.html' = '6F9055BECE8633D47BCF6C4A9A3C66D2A67B05CD7A29050AA99D223153515043'
    'js/index.b078bf5f.js' = 'F243D83BA51E45548E1A9570FDC8B898AC7A80E59FB41AC05FE7D50B0BB87613'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/9a7b8830.js' = '9E614CFD30F158F6D39375D226960BC2DBBED425ADEAAFE1CAFBC809BE08244A'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/3ce44458.js' = '35357D0B4FC34ADDF0455A8167AB91ABED3F56BDF172498816D469A76D9D4212'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/5d887ed4.js' = 'A21BA82DE53AB40B97EFB0A8A7489542A2D53C87B8343B4F55BD02E700D44AA9'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/e46f8f92.js' = 'E7483494667F9C9415A26C51D1BA2986A42ECA56F4DF06DC2BBD8B13E39F2766'
    'js/perfis-x98he.mjs' = '504BBE70A10AC299DCB30913F180DC619192EC9E1B3B5B826A31AC34CC16A7BD'
    'assets/perfis-x98he.css' = '8CE9E1957AE700E1233EA3433D930A9D662C6119645FC1F7CB46065FF20BA81E'
}
$panelsCandidateMatch = $true
$panelsCandidate = $polishCandidate.Clone()
$panelsCandidate['js/index.b078bf5f.js'] = '6FB4759569EEB29F435ADCC129A9BF8E6D0855DBDA061D62FBF628483065F0EE'
$panelsCandidate['js/9a7b8830.js'] = '103A2CE88B7F17C60908467D45800FD0FE242CBA18EB3FBCD96C6F51FFF64FE9'
$panelsCandidate['assets/perfis-x98he.css'] = '0E7146DB15E732190A3E2EA83003777DD44D254335951ED167EC9DDC9E2A68FD'
$calibrationNavCandidateMatch = $true
$calibrationNavCandidate = $panelsCandidate.Clone()
$calibrationNavCandidate['js/index.b078bf5f.js'] = '3C9C38E7CE3977E2C55A496D64CA3D4DC212CCC48BBB7C7A96CFCC86CDC31283'
$calibrationNavCandidate['assets/perfis-x98he.css'] = 'B9352C00EF73D59AD5678172E73C464BB58109EDBE309F81AB30723233FF82E0'
$headerCandidateMatch = $true
$headerCandidate = $calibrationNavCandidate.Clone()
$headerCandidate['js/index.b078bf5f.js'] = '8366D4ACBEFDB6A07ECEC964F71D24C4D5A61CDE197E4B686DB3F81393FBA3FF'
$headerCandidate['assets/perfis-x98he.css'] = 'FEBE884E307B2069EFDB05DA540C64508B17DB4AE79EBD1574D3C9BCBE103FE3'
$auditCandidateMatch = $true
$auditCandidate = $headerCandidate.Clone()
$auditCandidate['js/index.b078bf5f.js'] = 'B13F753B42AFF6763CBF00109DC6FF32FB870BFFD35F1E3C8FE05D8C5FB0FE15'
$auditCandidate['assets/perfis-x98he.css'] = 'AD4A36595B69E1152A01AAAF1F675E084E3FE4491413C62775D9FC0BAC73DF17'
$alignmentCandidateMatch = $true
$alignmentCandidate = $auditCandidate.Clone()
$alignmentCandidate['assets/perfis-x98he.css'] = '64FBC7C277C48013BAE4F6E7D95C86971376020C886AEC9D387F5836759690CF'
$perKeyPreviewCandidateMatch = $true
$perKeyPreviewCandidate = $alignmentCandidate.Clone()
$perKeyPreviewCandidate['js/index.b078bf5f.js'] = '609714A816AEE0D466A773F4ABE777EE3E014E251BC005C1089494C466BA948D'
$perKeyPreviewCandidate['js/9a7b8830.js'] = '0FE7D09E7F1CEF23EFA9AEBD92D1729843B1848F2C7410C2E60CB3977CA1309C'
$perKeyPreviewCandidate['js/3ce44458.js'] = '886419A43EDBF8A0E49700A14D2852EF6BBE1AFE5E5E02341942AB26FBF9B158'
$perKeyPreviewCandidate['assets/perfis-x98he.css'] = 'D4BD12F8C62D4A3CD335AA1AC151CA7BA29301CAAFF64F4DFA97C9F6F1C76560'
$rgbCatalogCandidateMatch = $true
$rgbCatalogCandidate = $perKeyPreviewCandidate.Clone()
$rgbCatalogCandidate['js/index.b078bf5f.js'] = '5CE24C1F7DC86F2AFD0965668F8474EE39C5D51BB9FF2FBA97153866A35546DA'
$rgbCatalogCandidate['js/3ce44458.js'] = 'B7AC1D4D7CE3E41E2ABA603D8A13D94DD564E04826889339A0B1B2125C41DB03'
$rgbCatalogCandidate['js/perfis-x98he.mjs'] = '3CA137B86E825F36399D72B514446B2BD8F66CDCED48A49ACCB389DC009E3246'
$rgbCatalogCandidate['assets/perfis-x98he.css'] = '95903E666D54E07DB141E3C667130A0A591471E283479EC00FB2377DEA5B9178'
$rgbStudioCandidateMatch = $true
$rgbStudioCandidate = $rgbCatalogCandidate.Clone()
$rgbStudioCandidate['js/index.b078bf5f.js'] = '6063430D59328CE59FD60F1AFAA97EC56F0C06144AD2FF34DBB0232617AD7E5C'
$rgbStudioCandidate['js/9a7b8830.js'] = 'DA1E5D7B373FB0F3D39B0563519413FA64CE9CF2D7532D822254520E3723A982'
$rgbStudioCandidate['assets/perfis-x98he.css'] = 'FFDE3C3FBC76BE06C1489EB04FBB32EB4ED0A316A3B0F5CCF1E2AD1159E005D4'
$boardFinishCandidateMatch = $true
$boardFinishCandidate = $rgbStudioCandidate.Clone()
$boardFinishCandidate['js/index.b078bf5f.js'] = '1A024AEF0F5A744999497B1EFED29823D93DF9581147D0D1750D2D2517F4B39A'
$boardFinishCandidate['js/e46f8f92.js'] = 'E14D23C1ACC2A887B380BA02B74C6E628CD22918543758844EFF53916A1DB2FF'
$boardFinishCandidate['assets/perfis-x98he.css'] = '41CBBFDA0FD082A7C80675F291CF6BCC666BDB7B93E84F3CF8C9511BF3FAC77A'
$rgbResponseCandidateMatch = $true
$rgbResponseCandidate = $boardFinishCandidate.Clone()
$rgbResponseCandidate['js/index.b078bf5f.js'] = '86426B52C461FB1BCDC726397ED81EFD7B8F01C2C298BBD57146090AACA67F38'
$rgbResponseCandidate['js/9a7b8830.js'] = '0283982297909101BE66FCE67494D5987FF061A3EB0B408D3E21CBE77A0772D0'
$rgbResponseCandidate['js/3ce44458.js'] = '7D53EF1E19ADD9A548F546A42D9CE5A79C43F0901CD2858EB27A53E814512DE9'
$rgbResponseCandidate['assets/perfis-x98he.css'] = '992567014A4F3D37410392736F93ACFD64E30CD52A90E8A9CFA06E98630B363E'
$verifiedLayerCandidateMatch = $true
$verifiedLayerCandidate = $rgbResponseCandidate.Clone()
$verifiedLayerCandidate['js/index.b078bf5f.js'] = 'A356AF38A51C90228852A4E143946798F5546B0FB5D61A17FB018979A1DCFE53'
$nativeStudioCandidateMatch = $true
$nativeStudioCandidate = $verifiedLayerCandidate.Clone()
$nativeStudioCandidate['js/index.b078bf5f.js'] = 'D26C1CB099DCE5863C5635CB4790E8083BFCE6258FBD9B0743D68EA8C0498307'
$nativeStudioCandidate['js/perfis-x98he.mjs'] = 'FC078B1D3CA7A235784F9CB7AED793D30C2BACCA25CBA7E46A556663E2985995'
$studioLabelsBundle = 'D6C4472A20A9868FFF01B2F2A00A086DFD0253F8D31A727E9E35A1326201FCC2'
# Canonical UTF-8 hashes from the published tags, rebuilt against the pinned OEM driver.
$published100 = @{
    'assets/perfis-x98he.css' = '6D57A91549D03B2778C9D51BFA964CF3302B210BD9434BF2950BEF84B50954DF'
    'index.html' = 'BD6C6A8544D6FF5D015E931E4C5280FF6CDB67CE66DBB9F74C48B79E89E55F4D'
    'js/3ce44458.js' = '9781FA1D064A30BD35DA8030E8EE7BBBE4F4B2561988C84083BD92903F70736B'
    'js/4bd6fab6.js' = '5022CC2E70FB0C4AF00A386C569286BE8F52CB573FC44AD94CDB61BC912AAA65'
    'js/5d887ed4.js' = '3481BE636E66628B7FCA10AFCD569532AA7901BFAD42CD0BE70700C03F557034'
    'js/671fea15.js' = '0572F1363A2090CFD4CE0A5DC5D6D77E88BEDBE0FE022311BFD0173A576DFE15'
    'js/67e4ec02.js' = '358C2E15FDAE7F85A1C45F4A33B72453753D2669FD549BE4D8CD8BDDE607C69E'
    'js/68996278.js' = '7584C604A8D4C83D1F1B146C81B40AF4165800C20FCA370DD8C7E81B2A5EB433'
    'js/9a7b8830.js' = '113EC88DE72D9AA54C09A3E7A08379366CC0DFD1D9F8348FDA6A6A15A70482E1'
    'js/d55224a4.js' = '8E13ADBCF900A65F102CFFAB2E7418C80C0A671574A5B6E36642F646B8F9992C'
    'js/dbafaf46.js' = '60166B376F26CC141EA41F855C81BBC0AF732A2D7422130826D36430FA308772'
    'js/e46f8f92.js' = '730DB52B0656E7984579B2B5FEB2A159683D13C760962757D72497E6606F73D8'
    'js/index.b078bf5f.js' = '63C5B08AFE77FD6F8289D1AF037789776FBED67670AEB61668CC2D8B3EFC5F1B'
    'js/perfis-x98he.mjs' = '5B475B96C27552060F028CE647ECC778585A17F6FC6A2803F80B63F370009211'
}
$published110 = @{
    'assets/perfis-x98he.css' = 'D0F3F50CECC3498437BDAA63EF4228FEFF0A61C885BF1F0E24B6CC9BC4BA5073'
    'index.html' = '471783936C6C5A28E351368EE30CB9105BC7B7D8D16518D512F89CFC6DFC3A39'
    'js/3ce44458.js' = 'E3FE4E22FDDCB62E3C2DC311A09E6BF92D2ACA1DD4DC3BF3E8AEAFCAF498E05C'
    'js/4bd6fab6.js' = '29F621578D551C6AE06113BE1304B181A2510F7994B9E0B20A39CBE8F7537B55'
    'js/5d887ed4.js' = '7399A15BBAD539A86D1DAB5CE8E6A1E79B8D6547DADA9107BC3CD96E4C83A324'
    'js/671fea15.js' = '0882AF892254694A38E849C7A035601611BADA229990F31C8705E134104D0F49'
    'js/67e4ec02.js' = 'BD86F8F8A09B1DF830C826183DC0F3EA443D6BB05CB3B57A257D21DC353AC612'
    'js/68996278.js' = 'CB7D0724F4944E6D0DA414F66FD6CFE7A8F4A147F019323D26E5AEC7252EF200'
    'js/9a7b8830.js' = 'EAFF805D2709CC81FCD81885DAE41A6E2D9FDBD58606C3DC34162332B6C56F2C'
    'js/d55224a4.js' = 'FDA3218810499DA66F5032376217D6AB451197F3DED42B4DEA4B87C4D8004380'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/e46f8f92.js' = 'DB553EFE42DE64FC759A7079A8B7641593C40249B9DD5B52FBD91CAE1AF55F88'
    'js/index.b078bf5f.js' = '3724AFECD17064447A6D278090490B9C388A7EE389407B6AA6FF5E6CA0576E21'
    'js/perfis-x98he.mjs' = '52BE412B4CBD139493033D7BD8A53FDE3ACB8796D7D4C1C0E9E56AA1403C4FD5'
}
$published111 = $published110.Clone()
$published111['assets/perfis-x98he.css'] = 'EDBBB08053AF293E46F45CC57B6437C2A880AF5FF7CE3CE6D68A43D867DD171E'
$published111['js/d55224a4.js'] = '61B731820A7974F25B83DBEF69A136E0FFE442013ABD04568BE86C4C38FFB265'
$published111['js/e46f8f92.js'] = '851B7EEF404DD01C79BFFEC7EB45295A767A1DA9F2C0D3D53C22B37E9E4773A3'
$published111['js/index.b078bf5f.js'] = 'C656E1F6B2A354BBF53A5DCC2A2F463624AF91B469DBA89DD8FA086533839EA7'
$published130 = @{
    'assets/perfis-x98he.css' = '992567014A4F3D37410392736F93ACFD64E30CD52A90E8A9CFA06E98630B363E'
    'index.html' = '471783936C6C5A28E351368EE30CB9105BC7B7D8D16518D512F89CFC6DFC3A39'
    'js/3ce44458.js' = '7D53EF1E19ADD9A548F546A42D9CE5A79C43F0901CD2858EB27A53E814512DE9'
    'js/4bd6fab6.js' = 'B83D7E4129D4BF2FB00D0E091E79CFC7AF3C76936A0BF654258901D53C830581'
    'js/5d887ed4.js' = 'A21BA82DE53AB40B97EFB0A8A7489542A2D53C87B8343B4F55BD02E700D44AA9'
    'js/671fea15.js' = 'E5CEF615998DD208FAEC0DD17AFABA6A0B1A275C1D60EECA62500BB4E2BB954A'
    'js/67e4ec02.js' = 'AB503557CFD90ADBB8D2438CA8528B42122EB3C1BECC446983F1B1A20A39A28D'
    'js/68996278.js' = '36B2D2E30FFFF3514F60C6DDF0A324B8DE820CAD68AB364734DEC682B5D5BE6D'
    'js/9a7b8830.js' = '0283982297909101BE66FCE67494D5987FF061A3EB0B408D3E21CBE77A0772D0'
    'js/d55224a4.js' = '2F9CC5062D199DBFC13B4FB8F1850F40AF4FA8B9B5D4E61E5F61C3D22C8BC0C0'
    'js/dbafaf46.js' = '8779C6884D70D8C53D10F2BC3FC41ED8246C8EA7965D43917E28EA1FA5FE46CF'
    'js/e46f8f92.js' = 'E14D23C1ACC2A887B380BA02B74C6E628CD22918543758844EFF53916A1DB2FF'
    'js/index.b078bf5f.js' = '38EDDBDE5BFC0D439BCB8829FFDD90D948BB526409FA8B40BA9946DBA4462256'
    'js/perfis-x98he.mjs' = 'FC078B1D3CA7A235784F9CB7AED793D30C2BACCA25CBA7E46A556663E2985995'
}
$studioIntensityCandidate = $published130.Clone()
$studioIntensityCandidate['assets/perfis-x98he.css'] = '49804FC00BA823FADAA07F16566C564E54229E54A795D211397C02D242897755'
$studioIntensityCandidate['js/9a7b8830.js'] = '0BE44DE49B61F79DF28A2C9D6103A87C358293C0774F8B1197A1B1A49C809E29'
$studioIntensityCandidate['js/index.b078bf5f.js'] = 'A2DF857D4A74735FEB8ADCAC1EE3901DF619DE761E2D24A5979EC2941ABE89AC'
$studioIntensityCandidate['js/perfis-x98he.mjs'] = 'C47633DC07A3E5E16E35D028AEA35562E56E5B3B86167050642C222781865AEB'
$published131 = $studioIntensityCandidate.Clone()
$published131['assets/perfis-x98he.css'] = '15C5CC73D520F31F75F114DF918F51B43BB5A80F00C4DBB192B41EC005C5E5B2'
$published131['js/index.b078bf5f.js'] = '4D194773665E66589BAABA8A7CC5CD35A450B80B11AB6043182221117DB20B76'
$published131['js/perfis-x98he.mjs'] = 'D3057F40B144BEC9A6C99434032386C9E9E4C4AA0542AD160D83D20EF71F878D'
$alignment132 = $published131.Clone()
$alignment132['assets/perfis-x98he.css'] = '64AF0CA19B38EEA38E3DA77D7EC70B91029FAF50AE59ABDC8CAECAFEBEF5DA30'
$alignment132['js/index.b078bf5f.js'] = 'ECEED1434465E15AD09FEB5EB126ABCE03B3BF6A4F9CF3204C14C3C1E98885EE'
$alignment132['js/9a7b8830.js'] = '48C4E0FFD3D42162F9887D6C554DB8528BCC7B76E50272622BA06682FD818F13'
$alignment132['js/perfis-x98he.mjs'] = '7F755614257AD37D1659FC183A11E8CD70FA1F5EDA2A50A9CC0E649F7C927D72'
$publishedCandidates = @($published100,$published110,$published111,$published130,$studioIntensityCandidate,$published131,$alignment132)
$keyboard133 = $alignment132.Clone()
$keyboard133['assets/perfis-x98he.css'] = 'A50C509E9EDF5132059016F7B1A56BA135CB33A7F31BF3FDF55E8009B84CABB4'
$keyboard133['js/index.b078bf5f.js'] = '858C9A419D6359F5538C969F303D4811481B50B9AB71B63929DCC996276B04A3'
$keyboard133['js/9a7b8830.js'] = '32222D1A9E48B546F68F94BC8932586A9D17FC508D99B1F924386FFE4BCA14EF'
$keyboard133['js/perfis-x98he.mjs'] = '35C655053B9B49ECA94487A27ACF39057C3EF05DEC88BBB9396FFDA34CB1D91B'
$publishedCandidates += $keyboard133
$published140 = $keyboard133.Clone()
$published140['assets/perfis-x98he.css'] = 'CEFABACBC5033088A54347A9D132BBEFEC9FED7192493B31122724E4700C08DC'
$published140['js/index.b078bf5f.js'] = 'D6AA222837A89829A247B0DD036753A0712F7215294DDE89A8A3103E853A4932'
$published140['js/perfis-x98he.mjs'] = 'D13E73ADD739E71A156B24CA19D582CAD13CB3792D29EF12A0801BA9A00FC8FE'
$publishedCandidates += $published140
# A checkout before packaging emitted a different 1.4.0 renderer.
$source140 = $published140.Clone()
$source140['assets/perfis-x98he.css'] = 'E17F716D7B25A61324181F94BF772A0E57E37FECA043423927F013F739D32EC2'
$source140['js/index.b078bf5f.js'] = '20B05AD049E10F025D3C6272E9F6131E7632500637FBCA4891397BEA40F6F931'
$publishedCandidates += $source140
# Allow the tray preview that was installed before the 1.4.1 version bump.
$trayPreview140 = $published140.Clone()
$trayPreview140['js/index.b078bf5f.js'] = '864950F1B39E1182ABAF9B9FB7DC8694468BCB2FE15010CE2F29D61927F0F570'
$publishedCandidates += $trayPreview140
$sha = [Security.Cryptography.SHA256]::Create()
try {
    foreach ($relative in $targets.Keys) {
        $actual = Get-X98Hash $targets[$relative]
        $expected = [BitConverter]::ToString($sha.ComputeHash([byte[]]$generated[$relative])).Replace('-','')
        if ($actual -ne $base[$relative]) { $cleanMatch = $false }
        if ($actual -ne $prior[$relative]) { $priorMatch = $false }
        if ($publishedCandidates.Count) {
            $publishedCandidates = @($publishedCandidates | Where-Object {
                Test-X98PriorCandidateText $targets[$relative] $_[$relative] (2L * $generated[$relative].Length)
            })
        }
        if ($actual -ne $previousCandidate[$relative]) { $previousCandidateMatch = $false }
        if ($actual -ne $receiptCandidate[$relative]) { $receiptCandidateMatch = $false }
        if ($actual -ne $readRateCandidate[$relative]) { $readRateCandidateMatch = $false }
        if ($actual -ne $rateEchoCandidate[$relative]) { $rateEchoCandidateMatch = $false }
        if ($p1CandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $p1Candidate[$relative] (2L * $generated[$relative].Length))) {
            $p1CandidateMatch = $false
        }
        if ($stableCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $stableCandidate[$relative] (2L * $generated[$relative].Length))) {
            $stableCandidateMatch = $false
        }
        if ($globalRateCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $globalRateCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
            $globalRateCandidateMatch = $false
        }
        if ($uxCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $uxCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
            $uxCandidateMatch = $false
        }
        if ($calibrationCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $calibrationCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
            $calibrationCandidateMatch = $false
        }
        if ($travelReportCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $travelReportCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
            $travelReportCandidateMatch = $false
        }
        if ($calibrationResultCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $calibrationResultCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
            $calibrationResultCandidateMatch = $false
        }
        if ($actual -ne $referenceCandidate[$relative]) { $referenceCandidateMatch = $false }
        if ($actual -ne $starBlackCandidate[$relative]) { $starBlackCandidateMatch = $false }
        if ($actual -ne $navigationCandidate[$relative]) { $navigationCandidateMatch = $false }
        if ($actual -ne $polishCandidate[$relative]) { $polishCandidateMatch = $false }
        if ($actual -ne $panelsCandidate[$relative]) { $panelsCandidateMatch = $false }
        if ($actual -ne $calibrationNavCandidate[$relative]) { $calibrationNavCandidateMatch = $false }
        if ($actual -ne $headerCandidate[$relative]) { $headerCandidateMatch = $false }
        if ($actual -ne $auditCandidate[$relative]) { $auditCandidateMatch = $false }
        if ($actual -ne $alignmentCandidate[$relative]) { $alignmentCandidateMatch = $false }
        if ($actual -ne $perKeyPreviewCandidate[$relative]) { $perKeyPreviewCandidateMatch = $false }
        if ($actual -ne $rgbCatalogCandidate[$relative]) { $rgbCatalogCandidateMatch = $false }
        if ($actual -ne $rgbStudioCandidate[$relative]) { $rgbStudioCandidateMatch = $false }
        if ($actual -ne $boardFinishCandidate[$relative]) { $boardFinishCandidateMatch = $false }
        if ($actual -ne $rgbResponseCandidate[$relative]) { $rgbResponseCandidateMatch = $false }
        if ($actual -ne $verifiedLayerCandidate[$relative]) { $verifiedLayerCandidateMatch = $false }
        if ($actual -ne $nativeStudioCandidate[$relative] -and
            !($relative -eq 'js/index.b078bf5f.js' -and $actual -eq $studioLabelsBundle)) {
            $nativeStudioCandidateMatch = $false
        }
        if ($actual -ne $layoutCandidate[$relative]) { $layoutCandidateMatch = $false }
        if ($actual -ne $restructuredCandidate[$relative]) {
            $restructuredCandidateMatch = $false
        }
        $matchesGenerated = $actual -eq $expected -or (Test-X98CandidateText $targets[$relative] $generated[$relative])
        if (!$matchesGenerated) { $currentMatch = $false }
        if ($previousRateHashes.ContainsKey($relative)) {
            if ($confirmedRateCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $confirmedRateCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
                $confirmedRateCandidateMatch = $false
            }
            if ($quickTestCandidateMatch -and !(Test-X98PriorCandidateText $targets[$relative] $quickTestCandidateHashes[$relative] (2L * $generated[$relative].Length))) {
                $quickTestCandidateMatch = $false
            }
            if ($usbSummaryMatch -and !(Test-X98PriorCandidateText $targets[$relative] $usbSummaryHashes[$relative] (2L * $generated[$relative].Length))) {
                $usbSummaryMatch = $false
            }
            if (!(Test-X98PriorCandidateText $targets[$relative] $priorDiagnosticsHashes[$relative] (2L * $generated[$relative].Length))) {
                $priorDiagnosticsMatch = $false
            }
            if (!(Test-X98PriorCandidateText $targets[$relative] $previousRateHashes[$relative] (2L * $generated[$relative].Length))) {
                $previousRateMatch = $false
            }
        } elseif (!$matchesGenerated) {
            $previousRateMatch = $false
            $priorDiagnosticsMatch = $false
            $usbSummaryMatch = $false
            $quickTestCandidateMatch = $false
            $confirmedRateCandidateMatch = $false
        }
    }
} finally { $sha.Dispose() }
if (!$publishedCandidates.Count -and !$cleanMatch -and !$priorMatch -and !$previousCandidateMatch -and !$receiptCandidateMatch -and !$readRateCandidateMatch -and !$rateEchoCandidateMatch -and !$p1CandidateMatch -and !$stableCandidateMatch -and !$previousRateMatch -and !$priorDiagnosticsMatch -and !$usbSummaryMatch -and !$quickTestCandidateMatch -and !$confirmedRateCandidateMatch -and !$globalRateCandidateMatch -and !$uxCandidateMatch -and !$calibrationCandidateMatch -and !$travelReportCandidateMatch -and !$calibrationResultCandidateMatch -and !$restructuredCandidateMatch -and !$layoutCandidateMatch -and !$referenceCandidateMatch -and !$starBlackCandidateMatch -and !$navigationCandidateMatch -and !$polishCandidateMatch -and !$panelsCandidateMatch -and !$calibrationNavCandidateMatch -and !$headerCandidateMatch -and !$auditCandidateMatch -and !$alignmentCandidateMatch -and !$perKeyPreviewCandidateMatch -and !$rgbCatalogCandidateMatch -and !$rgbStudioCandidateMatch -and !$boardFinishCandidateMatch -and !$rgbResponseCandidateMatch -and !$verifiedLayerCandidateMatch -and !$nativeStudioCandidateMatch -and !$currentMatch) { throw 'Os arquivos atuais não formam um conjunto conhecido. Confira a instalação original ou a cópia de recuperação.' }
$desktopClean = $true
$desktopCurrent = $true
$manageDesktop = $hasDriverExe -or [IO.File]::Exists($desktopPath) -or [IO.File]::Exists($originalDesktop)
if ($manageDesktop) {
    Assert-X98NoLink $originalDesktop
    $desktopSource = if ([IO.File]::Exists($originalDesktop)) { $originalDesktop } else { $desktopPath }
    Assert-Hash $desktopSource $desktopHash
    $desktop = [IO.File]::ReadAllText($desktopSource)
    $desktopLogin = @'

const x98LoginArg = "--x98-start-in-tray";
const x98Windows = d.platform === "win32";
const x98QuotedPath = '"' + d.execPath + '"';
const x98LoginOptions = { path: x98QuotedPath, args: [x98LoginArg] };
const x98StartsInTray = x98Windows && d.argv.includes(x98LoginArg);

function x98MigrateLoginItem() {
    if (!x98Windows) return;
    try {
        if (t.app.getLoginItemSettings(x98LoginOptions).openAtLogin) return;
        let legacy = t.app.getLoginItemSettings({ path: d.execPath });
        if (!legacy.openAtLogin) legacy = t.app.getLoginItemSettings({ path: x98QuotedPath });
        if (legacy.openAtLogin) {
            t.app.setLoginItemSettings({
                ...x98LoginOptions,
                openAtLogin: true,
                enabled: legacy.executableWillLaunchAtLogin
            });
        }
    } catch (error) {
        console.error("Could not update the Windows login item:", error);
    }
}

'@
    $desktop = Replace-Once $desktop 'd=require("process");' ('d=require("process");'+$desktopLogin)
    $desktop = Replace-Once $desktop 'e.webContents.send("ready-to-show",!0),e&&e.show()' 'e.webContents.send("ready-to-show",!0),e&&!x98StartsInTray&&e.show()'
    $desktop = Replace-Once $desktop 't.app.on("second-instance",(a,n,i)=>{e&&e.show()})' 't.app.on("second-instance",(a,n,i)=>{e&&!(x98Windows&&n.includes(x98LoginArg))&&e.show()})'
    $desktop = Replace-Once $desktop 't.app.on("ready",()=>{' 't.app.on("ready",()=>{x98MigrateLoginItem();'
    $desktop = Replace-Once $desktop 't.app.getLoginItemSettings().openAtLogin' 't.app.getLoginItemSettings(x98Windows?x98LoginOptions:void 0).openAtLogin'
    $desktop = Replace-Once $desktop 't.app.setLoginItemSettings({openAtLogin:n,openAsHidden:!0,path:d.execPath})' 't.app.setLoginItemSettings(x98Windows?{...x98LoginOptions,openAtLogin:n}:{openAtLogin:n,openAsHidden:!0,path:d.execPath})'
    $desktopBytes = $encode.GetBytes($desktop)
    $desktopClean = (Get-X98Hash $desktopPath) -eq $desktopHash
    $desktopCurrent = Test-X98CandidateText $desktopPath $desktopBytes
    if (!$desktopClean -and !$desktopCurrent) { throw "Arquivo de inicialização inesperado: $desktopPath." }
}

if ($Remover -and $cleanMatch -and $desktopClean) {
    Restore-DesktopLoginCommand $driverExe
    Write-Output 'A interface original já está presente.'
    return
}
if (!$Remover -and $currentMatch -and $desktopCurrent) {
    Write-Output "X98 HE $releaseDisplay já está instalado e verificado."
    return
}

$desired = [ordered]@{}
foreach ($relative in $targets.Keys) {
    $original = Join-Path $backupPath ([IO.Path]::GetFileName($relative))
    Assert-X98NoLink $original
    if ($base.Contains($relative)) {
        if (!(Test-Path -LiteralPath $original)) {
            Assert-Hash $targets[$relative] $base[$relative]
            Set-X98File $original ([IO.File]::ReadAllBytes($targets[$relative]))
        }
        Assert-Hash $original $base[$relative]
        if ($Remover) { $desired[$relative] = [IO.File]::ReadAllBytes($original) }
        else { $desired[$relative] = $generated[$relative] }
    } elseif ($Remover) { $desired[$relative] = $null }
    else { $desired[$relative] = $generated[$relative] }
}
if ($manageDesktop) {
    if (![IO.File]::Exists($originalDesktop)) {
        Set-X98File $originalDesktop ([IO.File]::ReadAllBytes($desktopPath))
        Assert-Hash $originalDesktop $desktopHash
    }
    $desired[$desktopRelative] = if ($Remover) { [IO.File]::ReadAllBytes($originalDesktop) } else { $desktopBytes }
    Invoke-X98PatchTransaction $desktopTargets $desktopPending $desired
} else {
    Invoke-X98PatchTransaction $targets $pending $desired
}
if ($Remover) {
    Restore-DesktopLoginCommand $driverExe
    Write-Output 'Interface original restaurada e verificada.'
}
else { Write-Output "X98 HE $releaseDisplay instalado e conferido." }
} finally {
    if ($ownsGuard) { $guard.ReleaseMutex() }
    $guard.Dispose()
}
