param(
    [string]$AppRoot = (Join-Path $env:LOCALAPPDATA 'Programs\Attack Shark Driver v4\resources\app'),
    [switch]$Remover
)

$ErrorActionPreference = 'Stop'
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
$backupPath = Join-Path $AppRoot 'perfil-x98he-original'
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
$encoding = New-Object System.Text.UTF8Encoding($false)

function Assert-Hash([string]$Path, [string]$Hash) {
    if (!(Test-Path -LiteralPath $Path) -or (Get-FileHash -LiteralPath $Path).Hash -ne $Hash) {
        throw "Arquivo original inesperado: $Path. Esta extensao usa o Driver v4 3.1.12."
    }
}

function Replace-Once([string]$Content, [string]$Pattern, [string]$Replacement) {
    $first = $Content.IndexOf($Pattern, [StringComparison]::Ordinal)
    if ($first -lt 0 -or $Content.IndexOf($Pattern, $first + $Pattern.Length, [StringComparison]::Ordinal) -ge 0) {
        throw 'A estrutura da interface nao corresponde a versao esperada.'
    }
    return $Content.Substring(0, $first) + $Replacement + $Content.Substring($first + $Pattern.Length)
}

$index = [IO.File]::ReadAllText($indexPath)
$bundle = [IO.File]::ReadAllText($bundlePath)
$installed = $bundle.Contains('profileX98LocalLabel') -and
    ($index.Contains('perfis-x98he.mjs') -or $bundle.Contains('function ProfileX98Page()'))

# These pages are loaded lazily by the driver. Always patch verified originals.
$pages = @(
    @{Key='account';File='671fea15.js';Hash='0572F1363A2090CFD4CE0A5DC5D6D77E88BEDBE0FE022311BFD0173A576DFE15'},
    @{Key='settings';File='5d887ed4.js';Hash='3481BE636E66628B7FCA10AFCD569532AA7901BFAD42CD0BE70700C03F557034'},
    @{Key='macro';File='68996278.js';Hash='7584C604A8D4C83D1F1B146C81B40AF4165800C20FCA370DD8C7E81B2A5EB433'},
    @{Key='table';File='e46f8f92.js';Hash='730DB52B0656E7984579B2B5FEB2A159683D13C760962757D72497E6606F73D8'}
)
$views = @{}
foreach ($page in $pages) {
    $page.Path = Join-Path $AppRoot ('dist\js\' + $page.File)
    $page.Original = Join-Path $backupPath $page.File
    $source = if (Test-Path -LiteralPath $page.Original) { $page.Original } elseif ($Remover) { continue } else { $page.Path }
    Assert-Hash $source $page.Hash
    $views[$page.Key] = [IO.File]::ReadAllText($source)
}
if ($Remover) {
    Assert-Hash $originalIndex $indexHash
    Assert-Hash $originalBundle $bundleHash
    if (!$installed) { throw 'A extensao nao foi encontrada nesses arquivos.' }
    if (Test-Path -LiteralPath $originalFn) {
        Assert-Hash $originalFn $fnHash
        Copy-Item -LiteralPath $originalFn -Destination $fnPath -Force
    }
    if (Test-Path -LiteralPath $originalKeyboard) {
        Assert-Hash $originalKeyboard $keyboardHash
        Copy-Item -LiteralPath $originalKeyboard -Destination $keyboardPath -Force
    }
    if (Test-Path -LiteralPath $originalLighting) {
        Assert-Hash $originalLighting $lightingHash
        Copy-Item -LiteralPath $originalLighting -Destination $lightingPath -Force
    }
    if (Test-Path -LiteralPath $originalCommunity) {
        Assert-Hash $originalCommunity $communityHash
        Copy-Item -LiteralPath $originalCommunity -Destination $communityPath -Force
    }
    if (Test-Path -LiteralPath $originalGeometry) {
        Assert-Hash $originalGeometry $geometryHash
        Copy-Item -LiteralPath $originalGeometry -Destination $geometryPath -Force
    }
    if (Test-Path -LiteralPath $originalKeyboardRt) {
        Assert-Hash $originalKeyboardRt $keyboardRtHash
        Copy-Item -LiteralPath $originalKeyboardRt -Destination $keyboardRtPath -Force
    }
    foreach ($page in $pages) {
        if (Test-Path -LiteralPath $page.Original) { Copy-Item -LiteralPath $page.Original -Destination $page.Path -Force }
    }
    Copy-Item -LiteralPath $originalIndex -Destination $indexPath -Force
    Copy-Item -LiteralPath $originalBundle -Destination $bundlePath -Force
    if (Test-Path -LiteralPath $featurePath) { Remove-Item -LiteralPath $featurePath }
    if (Test-Path -LiteralPath $stylePath) { Remove-Item -LiteralPath $stylePath }
    Write-Output 'Interface original restaurada. Abra o Attack Shark Driver novamente.'
    return
}

$featureSource = Join-Path $PSScriptRoot 'perfis.mjs'
$styleSource = Join-Path $PSScriptRoot 'interface.css'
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
$lightingView = 'import{ProfileX98LightHeader,ProfileX98LightTargets,ProfileX98LightingTabs,ProfileX98EffectButton,ProfileX98Action,ProfileX98SaveEffect,x98LightingText,X98Picker}from"./index.b078bf5f.js";' + [IO.File]::ReadAllText($lightingSource)
$lightingView = Replace-Once $lightingView 'children:l})]})}),e.jsx(s,{w:70}),e.jsxs(s,{type:"左右",w:"full",h:"full",style:{padding:"20px",overflow:"auto"},children:[e.jsxs(s,{type:"上下",w:"full",h:"full",style:{flex:2}' 'children:l})]})}),e.jsxs(s,{className:"x98-light-controls",type:"左右",w:"full",h:"full",children:[e.jsxs(s,{className:"x98-light-effects",type:"上下",w:"full",h:"full",style:{flex:2}'
$lightingView = Replace-Once $lightingView 'borderRight:"1px solid rgba(0,0,0,0.4)",overflow:"auto"},children:[e.jsx(Z,{children:j.map((x,P)' 'overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list",children:j.map((x,P)'
$lightingView = Replace-Once $lightingView 'j.map((x,P)=>e.jsx(ee,{disabled:a,text:o[x],isCurrent:D===x,onClick:' 'j.map(x=>e.jsx(ProfileX98EffectButton,{disabled:a,text:o[x],isCurrent:D===x,onClick:'
$lightingView = Replace-Once $lightingView ',w:120,h:40,style:{display:"inline-flex",alignItems:"center",justifyContent:"center",padding:"2px",gap:"5px",margin:"10px"}},x))' '},x))'
$lightingView = Replace-Once $lightingView 'children:e.jsx(k,{type:"小标题",text:o.灯效})}),e.jsx(s,{w:"full",h:10}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list"' 'children:e.jsx("h2",{className:"x98-light-section-title",children:o.灯效})}),e.jsx(s,{w:"full",h:10}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{overflow:"auto"},children:[e.jsx("div",{className:"x98-light-effect-list"'
$lightingView = Replace-Once $lightingView 'e.jsx(k,{type:"小标题",text:o.灯光编辑})}),e.jsxs(s,{type:"上下",w:"full",h:"full",style:{gap:"10px",padding:"10px 20px",overflow:"auto"}' 'e.jsx("h2",{className:"x98-light-section-title",children:h.languageCode==="pt"?"Ajustes do efeito":o.灯光编辑})}),e.jsxs(s,{className:"x98-light-parameters",type:"上下",w:"full",h:"full",style:{gap:"10px",overflow:"auto"}'
$lightingView = Replace-Once $lightingView 'children:f}),t.supportDynamicLightEffects&&e.jsxs(s,{divRef:u' 'children:f}),Number(h.getCurrentDevice()?.deviceType?.id)===2964&&e.jsx(ProfileX98LightTargets,{}),t.supportDynamicLightEffects&&e.jsxs(s,{divRef:u'
$lightingView = Replace-Once $lightingView 'const a=()=>{switch(h.current灯光设置页SubpageIndex){case w.灯光:return e.jsx(Q,{})' 'const[chosenTab,chooseTab]=i.useState(null),activeTab=chosenTab??h.current灯光设置页SubpageIndex;const a=()=>{switch(activeTab){case w.灯光:return e.jsx(Q,{})'
$lightingView = Replace-Once $lightingView 'return i.useEffect(()=>()=>{h.current灯光设置页SubpageIndex=w.灯光},[]),e.jsx(e.Fragment,{children:e.jsx(xe,{tabs:n,currentTab:h.current灯光设置页SubpageIndex,onTabChange:d,children:a()})})' 'const isX98=Number(h.getCurrentDevice()?.deviceType?.id)===2964;return i.useEffect(()=>()=>{h.current灯光设置页SubpageIndex=w.灯光;t.state_lightCustomizationPage?.stopPreviewLightEffectAnimation?.()},[]),e.jsxs("section",{className:"x98-light-page",children:[e.jsx(ProfileX98LightHeader,{title:o.灯光}),e.jsx(isX98?ProfileX98LightingTabs:xe,{tabs:n.map(tab=>h.languageCode==="pt"?{...tab,title:tab.key===w.灯光?"Efeitos":tab.key===w.灯光编辑?"Editar RGB":tab.title}:tab),currentTab:activeTab,onTabChange:key=>{if(key===activeTab)return;d(key);chooseTab(key);t.state_lightCustomizationPage?.stopPreviewLightEffectAnimation?.()},children:a()})]})'
$lightingView = Replace-Once $lightingView 'style:{padding:"0 20px",backgroundColor:"#FFFFFF",gap:"10px",borderRadius:"0 0 12px 12px",justifyContent:"space-around"},children:[e.jsxs(s,{type:"上下",h:"full",style:{gap:"10px"},children:[e.jsx(s,{type:"左右___主轴居中",h:400,style:{borderRadius:"12px"},children:f})' 'className:"x98-rgb-editor",children:[e.jsxs(s,{className:"x98-rgb-workbench",type:"上下",children:[e.jsx(s,{className:"x98-rgb-board",type:"左右___主轴居中",children:f})'
$lightingView = Replace-Once $lightingView 'e.jsx(Ce,{divRef:L})]}),e.jsxs(s,{type:"上下",h:"full",style:{alignItems:"center"},children:[e.jsx(oe,{hideShadow:!0,text:n.写入设备,isCurrent:!0,onClick:()=>{}}),e.jsx(s,{type:"上下",w:"full",h:608,style:{backgroundColor:"#F9F9F9",borderRadius:"12px",padding:"20px"},children:e.jsx(we,{})})]})' 'e.jsx(Ce,{divRef:L})]}),e.jsxs("aside",{className:"x98-rgb-device",children:[e.jsx("h2",{children:x98LightingText(h.languageCode).memory}),e.jsx("p",{children:x98LightingText(h.languageCode).layerHelp}),e.jsx(we,{})]})'
$lightingView = Replace-Once $lightingView 'e.jsx(s,{divRef:o.divRef,type:"上下",w:"full",h:"full",style:{gap:"10px"},children:e.jsxs(s,{type:"左右___主轴居中",w:"95%",style:{backgroundColor:"#F9F9F9",borderRadius:"12px",gap:"10px",padding:"1vh 2vw 1.5vh 2vw",flexWrap:"wrap"}' 'e.jsx(s,{divRef:o.divRef,className:"x98-rgb-palette",type:"上下",w:"full",children:e.jsxs(s,{className:"x98-rgb-colors",type:"左右___主轴居中"'
$lightingView = Replace-Once $lightingView 'w:"full",h:"full",style:{gap:"25px",position:"relative"},children:[t.supportDynamicLightEffects' 'className:"x98-rgb-device-actions",w:"full",style:{position:"relative"},children:[t.supportDynamicLightEffects'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{style:{width:"100%",padding:"10px"},text:S.写入自定义层,' 'e.jsx(ProfileX98Action,{variant:"default",children:S.写入自定义层,'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{style:{width:"100%",padding:"10px"},text:S.读取自定义层,' 'e.jsx(ProfileX98Action,{children:S.读取自定义层,'
$lightingView = Replace-Once $lightingView 'e.jsx(U,{text:S.保存静态灯效,style:{width:"100%",padding:"10px"},' 'e.jsx(ProfileX98Action,{children:S.保存静态灯效,'
$lightingView = Replace-Once $lightingView 'b&&e.jsx(de,{type:x,visible:b,onClose:()=>E(!1)' 'b&&e.jsx(Number(h.getCurrentDevice()?.deviceType?.id)===2964?ProfileX98SaveEffect:de,{type:x,visible:b,labels:S,onClose:()=>E(!1)'
# The translation dictionary can arrive after the selected language changes.
$lightingView = Replace-Once $lightingView '},[h.getCurrentDevice().deviceType.id,h.languageCode,h.isUseIotSDK]),d=l=>' '},[h.getCurrentDevice().deviceType.id,h.isUseIotSDK,o.灯光,o.灯光编辑,o.灯带,o.我的作品]),d=l=>'
$lightingView = $lightingView.Replace('#007AFF', '#725300').Replace('#5DD4C1', '#e9b915')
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
let x98Faces;
function x98BoardInit(host){
    e.keyboardState=e.createKeyboardState();
    const name="Keyboard_102_SG9009_KeyMappings";
    if(!x98Faces){
        const source=Q[name],end=source.str.indexOf("</svg>");
        x98Faces={[name]:{...source,str:source.str.slice(0,end+6)+"</svg>",id:{default:source.id.default}}};
    }
    const board=T(x98Faces)[name](host);
    board.root.classList.add("x98-faces");
    P.addKeySelectionAndMappingEffects(board);
    const keys=[];
    for(const [code,node] of Object.entries(board.status.default.id)){
        const face=node.querySelector("rect"),badge=node.querySelector("path"),texts=node.querySelectorAll("text");
        const x=Number(face.getAttribute("x")),y=Number(face.getAttribute("y"));
        const w=Number(face.getAttribute("width")),h=Number(face.getAttribute("height"));
        // Anchor labels to the cap, leaving separate top and bottom bands for indicators.
        const spans=texts[0].querySelectorAll("tspan");
        const center=x+w/2;
        const frame=badge?.parentNode;
        if(frame&&frame!==node){
            frame.setAttribute("transform","translate("+(x+1.3)+" "+(y+1.3)+") scale(.74) translate("+(1-x)+" "+(1-y)+")");
            const digit=texts[1]?.querySelector("tspan");
            if(digit){
                digit.setAttribute("x",x+6.5);
                digit.setAttribute("y",y+10.6);
                digit.setAttribute("text-anchor","middle");
                digit.setAttribute("font-size","11");
                digit.setAttribute("font-weight","650");
            }
        }
        for(const [i,label] of spans.entries()){
            const dual=spans.length>1;
            const length=label.textContent.trim().length;
            label.setAttribute("text-anchor","middle");
            label.setAttribute("x",dual?center+(i?4.6:-11.8):center);
            label.setAttribute("y",y+h/2+3.6);
            label.setAttribute("font-size",dual?(i?8.8:9.6):w<46&&length>=3?10:11.3);
            label.setAttribute("font-weight",i?"450":"550");
        }
        keys.push({code,node,badge,number:texts[1],x,y,w,h,values:[]});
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
    const magnets=new Map((device.磁轴?.所有按键||[]).map(k=>[k.按键,k]));
    const types=e.supportedSwitchTypes,colors=e.轴体颜色字典,display=e.shouldSwitchBeDisplayed;
    const precision=e.travelPrecision;
    for(const key of view.keys){
        const code=key.code,p=state[code];
        if(!p)continue;
        const mag=magnets.get(code),advanced=e.getIs高级键改键(code);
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
        if(p.isSelected&&!advanced&&!e.当前选中按键_多键.includes(code)){
            e.当前选中按键_单键=code;
            e.当前选中按键_多键.push(code);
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
}
function X98Board(){
    O();
    const ref=U();
    H({ref,onInit:x98BoardInit,onRefresh:x98RefreshBoard,onCleanup:()=>P.KeyTip.hide()});
    return V.jsx(G,{divRef:ref});
}
'@
$geometryView = 'const x98Bounds=new WeakMap();' + [IO.File]::ReadAllText($geometrySource)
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
if ($installed) {
    Assert-Hash $originalIndex $indexHash
    Assert-Hash $originalBundle $bundleHash
    $index = [IO.File]::ReadAllText($originalIndex)
    $bundle = [IO.File]::ReadAllText($originalBundle)
} else {
    Assert-Hash $indexPath $indexHash
    Assert-Hash $bundlePath $bundleHash
}

$index = Replace-Once $index '<title>GearHub</title>' '<title>GearHub</title><link rel="stylesheet" href="./assets/perfis-x98he.css">'
$bundle = Replace-Once $bundle 'r=new ZC(n.cloneNode,n.componentInfo,e),t_.set(e,r),cv.add(r)' 'r=new ZC(n.cloneNode,n.componentInfo,e),r.x98GeometryKey=t,t_.set(e,r),cv.add(r)'
$bundle = Replace-Once $bundle "font-family: 'var(--font-family-regular)', sans-serif;" 'font-family: var(--font-family-regular), sans-serif;'
$bundle = Replace-Once $bundle 'w:"265px",h:"100%",style:{backgroundColor:"#3E3E34"' 'className:"attackshark-sidebar",w:"265px",h:"100%",style:{backgroundColor:"#202a34"'
$bundle = Replace-Once $bundle 'w:225,style:{backgroundColor:"#464646"' 'className:isX98ProfileDevice()&&ie.length===1&&v.getCurrentDevice().deviceType.connect==="usb"?"attackshark-device-card x98-device-single":"attackshark-device-card",w:225,style:{backgroundColor:"#2d3945"'
$bundle = Replace-Once $bundle 'padding:"15px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"206px",flex:"1 1 206px"' 'padding:"14px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"0",flex:"0 0 auto"'
$bundle = Replace-Once $bundle 'd.jsx(_O,{children:d.jsx(te,{type:"设备型号",text:v.getCurrentDevice().deviceType.displayName??""})})' 'd.jsx(ProfileX98Device,{device:v.getCurrentDevice()})'
# Use the theme accent as the initial paint color in both editor states.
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
$bundle = Replace-Once $bundle 'checkLightChange=async()=>{const t=this.dj.light.data[this.dj.light.lightType]' 'checkLightChange=async()=>{if(await processX98Lighting(this))return;const t=this.dj.light.data[this.dj.light.lightType]'
$bundle = Replace-Once $bundle 'children:d.jsx(yJ,{})}),enabled:!v.isNoLocalConfig()&&v.isShowSharingPage' 'children:d.jsx(ProfileX98Page,{})}),enabled:isX98ProfileDevice()||!v.isNoLocalConfig()&&v.isShowSharingPage'
$bundle = Replace-Once $bundle 'e.writeConfig=async t=>{const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:' 'e.writeConfig=async(t,l)=>{if(!l){const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:'
$bundle = Replace-Once $bundle 'const o=Buffer.from(a).toString(),l=JSON.parse(o);if(!l)return{errCode:4' 'const o=Buffer.from(a).toString();l=JSON.parse(o)}if(!l)return{errCode:4'
$bundle = Replace-Once $bundle 'onSave:w=>{v.showSaveToMyWorkDialog=!0,v.layerToShare=w}' 'onSave:w=>{if(isX98ProfileDevice())return openX98ProfilePage(w);v.showSaveToMyWorkDialog=!0,v.layerToShare=w}'
$bundle = Replace-Once $bundle 'Y=h.useMemo(()=>A.map(U=>U.page),[A])' 'Y=h.useMemo(()=>{x98LocalPageIndex=A.findIndex(U=>U.icon==="本地配置");return A.map(U=>U.page)},[A])'
$bundle = Replace-Once $bundle 'd.jsx(fJ,{text:U.text??"",isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:' 'd.jsx(ProfileX98NavItem,{text:profileX98NavLabel(U),isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:'
$bundle = Replace-Once $bundle 'U.enabled&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0)' 'U.enabled&&v.currentHomePageIndex!==Z&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0,refreshMenu())'
$bundle = Replace-Once $bundle 'SJ=()=>{ze();' 'SJ=()=>{ze(false,12);const[,refreshMenu]=h.useReducer(value=>value+1,0);const deviceCompany=v.getCurrentDevice().deviceType.company;const topLogo=h.useMemo(()=>`${Ha(deviceCompany)}/topnav_logo.png`,[Ba.currentCompany,deviceCompany]);'
$bundle = Replace-Once $bundle 'src:Ha()+"/topnav_logo.png",alt:v.driverDisplayName,height:87' 'src:isX98ProfileDevice()?Ire:topLogo,className:isX98ProfileDevice()?"x98-mark":undefined,alt:v.driverDisplayName,height:87'
$bundle = Replace-Once $bundle 'src:Ha(v.getCurrentDevice().deviceType.company)+"/topnav_logo.png",alt:v.driverDisplayName,height:87' 'src:isX98ProfileDevice()?Ire:topLogo,className:isX98ProfileDevice()?"x98-mark":undefined,alt:v.driverDisplayName,height:87'
$bundle = Replace-Once $bundle 'ze=(e=!1)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(60),o=h.useRef(!0)' 'ze=(e=!1,maxRate=60)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(maxRate),o=h.useRef(!0)'
$bundle = Replace-Once $bundle 'h.useEffect(()=>{let U=null;const Z=()=>{v.isMouseMoving||(v.isMouseMoving=!0),v.mouseIdleDuration=0,U&&(clearInterval(U),U=null),v.isMouseMoving=!1,U=setInterval(()=>{v.mouseIdleDuration+=1},1e3)};return document.addEventListener("mousemove",Z),()=>{document.removeEventListener("mousemove",Z),U&&clearInterval(U)}},[])' 'h.useEffect(()=>trackX98PointerActivity(v),[])'
$bundle = Replace-Once $bundle 'Cx=e=>{const[t,i]=h.useState(e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{FQ(e).then(i)},[]),t}' 'Cx=e=>{const[t,i]=h.useState(e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{let active=true;FQ(e).then(page=>{if(active)i(page)});return()=>{active=false}},[e]),t}'
$bundle = Replace-Once $bundle 'await this.___checkFn层索引变化(),this.dj.按键修改动作===void 0' 'await this.___checkFn层索引变化(),await processX98FnPreset(this),await processX98Snapshot(this),await processX98Restore(this),this.dj.按键修改动作===void 0'
$bundle = Replace-Once $bundle 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()' 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件==="ing_调用中"&&Number(this.dj.deviceType.id)===2964&&window.dispatchEvent(new Event("attackshark-x98he-reset")),this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()'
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
$bundle = Replace-Once $bundle 'className:"dropdown-menu",style:{width:"130px"' 'className:e==="keyboardSettings"&&isX98ProfileDevice()?"dropdown-menu attackshark-slot-dropdown":"dropdown-menu",style:{width:"130px"'

# Keep the firmware handler, color picker and speed / brightness controls.
$fxStart = $lightingView.IndexOf('e.jsxs(s,{type:"上下",w:"full",h:"full",style:{},children:[e.jsx(s,{type:"左右___主轴居中",children:e.jsxs(s,{type:"上下",children:[e.jsx(s,{h:20})')
$fxEnd = $lightingView.IndexOf(',v&&e.jsx(me,{onClose:()=>b(!1),onTurnOnIot:E})',$fxStart)
if($fxStart -lt 0 -or $fxEnd -le $fxStart){throw 'Estrutura de efeitos desconhecida.'}
$legacyFx = $lightingView.Substring($fxStart,$fxEnd-$fxStart)
$fxHandler = 'if(a){R.error(o.省电模式下无法设置灯效||"省电模式下无法设置灯效",h.toastOptions);return}if(!d&&(x==="LightMusicFollow2"||x==="LightScreenColor")){b(!0);return}n.light.lightType=x'
if(!$legacyFx.Contains($fxHandler)){throw 'Seletor de efeitos incompatível.'}
$studio = @'
e.jsxs("div",{className:"x98-studio",children:[
    e.jsxs("div",{className:"x98-console",children:[
        e.jsxs("div",{className:"x98-selector",children:[h.languageCode==="pt"?"Efeito de luz":o.灯效,
            e.jsx(X98Picker,{kind:"effect",title:h.languageCode==="pt"?"Efeito de luz":o.灯效,current:D,disabled:a,onSelect:x=>{__ON_EFFECT__},
                items:j.map(x=>({value:x,name:o[x]||x}))})]}),
        a&&e.jsx("p",{role:"status",children:o.省电模式下无法设置灯效}),
        !d&&e.jsx("p",{children:o.音乐律动和光影只能在IOT模式下运行}),
        e.jsxs("div",{className:"x98-light-parameters",children:[e.jsx(k,{type:"小标题",text:o.颜色}),e.jsx(se,{currentLightData:c,type:"light"}),e.jsx(te,{type:"light"})]})
    ]}),
    e.jsx("div",{className:"x98-stage-keyboard",children:l})
]})
'@
$lightingView = Replace-Once $lightingView $legacyFx ('Number(n.deviceType?.id)===2964?'+$studio.Replace('__ON_EFFECT__',$fxHandler)+':'+$legacyFx)

# Detached views should not be retained by the registry. Parse once, without
# duplicating the whole SVG and scanning artwork that has no paint references.
$bundle = Replace-Once $bundle 'd1=new WeakMap,cv=new Set;class ZC' 'd1=new WeakMap,cv=new WeakSet;class ZC'
$bundle = Replace-Once $bundle 'const l=o.children[0]?.cloneNode(!0);if(o.innerHTML="",!l)return null;if(l instanceof SVGElement){const s=new Map;' 'const l=o.firstElementChild;if(!l)return null;l.remove();if(l instanceof SVGElement&&n.includes("url(#__id__")){const s=new Map;'
$bundle = Replace-Once $bundle 'w:"full",h:"100dvh",style:{backgroundColor:"#F9F9F9",flex:"1 1 0%",minWidth:"1015px"' 'className:isX98ProfileDevice()?"x98-shell":undefined,w:"full",h:"100dvh",style:{backgroundColor:"#F9F9F9",flex:"1 1 0%",minWidth:"1015px"'
$bundle = Replace-Once $bundle 'd.jsx(R,{type:"左右",w:"full",h:un.isMousePage?"85%":"full",style:{flex:"1 1 auto"},children:M()})' 'd.jsx(R,{className:"x98-stage",type:"左右",w:"full",h:un.isMousePage?"85%":"full",style:{flex:"1 1 auto"},children:M()})'
$bundle = Replace-Once $bundle 'children:e("注册")})]}),Ct&&d.jsx(R,{w:"full",h:"full",type:"左右",style:{paddingRight:"20px"}' 'children:e("注册")})]}),isX98ProfileDevice()&&d.jsxs("div",{className:"x98-header-tools",children:[d.jsx(ProfileX98Current,{}),v.宏编辑.isRecord==="stop"&&!un.isMousePage&&!un.isDanglePage&&!v.isNoAIAssistant()&&d.jsx(ProfileX98Assistant,{})]}),Ct&&d.jsx(R,{w:"full",h:"full",type:"左右",style:{paddingRight:"20px"}'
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
}catch{n[a]={root:null,id:{},ext:{}}}})}catch{}this.status=n}else
'@

# Keep the vendor's slot synchronization hooks but show just the top picker.
$bundle = Replace-Once $bundle 'children:[jQ({type:"keyboardSettings",onSave:w=>' 'className:isX98ProfileDevice()?"x98-old-slot":undefined,children:[jQ({type:"keyboardSettings",onSave:w=>'
$bundle = Replace-Once $bundle 'cn=e=>d.jsx(d.Fragment,{children:e.shouldLockScreen?' 'cn=e=>isX98ProfileDevice()?d.jsx(X98Load,e):d.jsx(d.Fragment,{children:e.shouldLockScreen?'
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
# Use the existing commands for login, device updates and startup preferences.
$views.settings = 'import{X98Prefs,isX98ProfileDevice}from"./index.b078bf5f.js";' + $views.settings
$settingsStart = 'e.jsxs(i,{type:"上下",w:"full",h:"full",style:{flex:"1 1 auto"},children:[e.jsxs(i,{type:"左右___主轴居中",w:j?1200:600'
$views.settings = Replace-Once $views.settings $settingsStart ('isX98ProfileDevice()&&j?e.jsx(X98Prefs,{strings:t,version:"V"+O+"_IOTV"+f.electronClientIotVersion,firmware:C,checking:F,update:Q,upgrade:Z,start:X,setStart:Y,hide:P,extra:G?u:null}):'+$settingsStart)

$views.account = 'import{X98Account,isX98ProfileDevice}from"./index.b078bf5f.js";' + $views.account
$logout = [regex]::Match($views.account,'onClick:(async\(\)=>\{const r=await y.userLogout.+?\}),hidden:!1').Groups[1].Value
$changePass = [regex]::Match($views.account,'onClick:(async\(\)=>\{x&&a&&n&&await y.userChangePassword.+?\}),hidden:!1').Groups[1].Value
if (!$logout -or !$changePass) { throw 'Comandos da conta indisponiveis.' }
$accStart = 'e.jsx(s,{type:"左右___主轴居中",w:"full",h:"full",style:{alignItems:"flex-start",paddingTop:"31px"'
$views.account = Replace-Once $views.account $accStart ('isX98ProfileDevice()?e.jsx(X98Account,{strings:t,user:d,fields:[x,a,n],setters:[m,P,E],waiting:i.isWaitingServerResponse,login:()=>{j(!0);V.logInOrRegisterPopUpInitialPage="login"},logout:'+$logout+',submit:'+$changePass+'}):'+$accStart)

# Keep the remote page controls visible while rows load, including empty pages.
$bundle = Replace-Once $bundle 'getListData:{},totalPages:0,currentPage:1,pageSize:6' 'getListData:{},totalPages:0,currentPage:1,pageSize:6,x98PageStatus:"",x98PageRetry:0'
$communityView = Replace-Once $communityView 'e.isWaitingShareImage&&t.jsxs(m,{type:"上下",w:"full",h:"full",style:{position:"absolute"' 'e.isWaitingShareImage&&(!e.isWaitingServerResponse||e.current社区分享SubpageIndex===ge.动画分享)&&t.jsxs(m,{type:"上下",w:"full",h:"full",style:{position:"absolute"'
$communityView = 'import{watchX98CommunityPage}from"./index.b078bf5f.js";' + $communityView
$communityView = Replace-Once $communityView 'return e.supportDynamicLightEffects,ce(S).then(U=>{s&&(e.state_communitySharingPage.sharedDataList=U.filter(c=>c.image.bit_image.screen_type.includes(X.keyboard_light_png)||c.image.bit_image.screen_type.includes(X.keyboard_light_gif)))}),()=>{s=!1}},[S,T,e.getCurrentDevice()?.deviceType.id,A,z,l]' 'return watchX98CommunityPage(e.state_communitySharingPage,ce(S),()=>s,U=>{e.state_communitySharingPage.sharedDataList=U.filter(c=>c.image.bit_image.screen_type.includes(X.keyboard_light_png)||c.image.bit_image.screen_type.includes(X.keyboard_light_gif))}),()=>{s=!1}},[S,T,e.getCurrentDevice()?.deviceType.id,A,z,l,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'return(async a=>{' 'return watchX98CommunityPage(e.state_communitySharingPage,(async a=>{'
$communityView = Replace-Once $communityView ')(f).then(async a=>{x&&(e.state_communitySharingPage.sharedDataList=a.filter(d=>d.image.bit_image.screen_type.includes(h)))}),()=>{x=!1}},[f,D,e.getCurrentDevice()?.deviceType.id]' ')(f),()=>x,a=>{e.state_communitySharingPage.sharedDataList=a.filter(d=>d.image.bit_image.screen_type.includes(h))}),()=>{x=!1}},[f,D,e.getCurrentDevice()?.deviceType.id,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'return(async h=>{const n=Z;if(!n)return[];if(h==="new")' 'return watchX98CommunityPage(e.state_communitySharingPage,(async h=>{const n=Z;if(!n)return[];if(h==="new")'
$communityView = Replace-Once $communityView ')(f).then(async h=>{j&&(e.state_communitySharingPage.sharedDataList=h.filter(n=>n.image.bit_image.screen_type.includes(X.macro)))}),()=>{j=!1}},[f,D,e.getCurrentDevice()?.deviceType.id]' ')(f),()=>j,h=>{e.state_communitySharingPage.sharedDataList=h.filter(n=>n.image.bit_image.screen_type.includes(X.macro))}),()=>{j=!1}},[f,D,e.getCurrentDevice()?.deviceType.id,e.state_communitySharingPage.x98PageRetry]'
$communityView = Replace-Once $communityView 'const n=await ne.getAllShareImageList();if(n===void 0||n.length===0)return[];const y=new Array' 'const n=(await ne.getAllShareImageList())??[];const y=new Array'
$communityView = $communityView.Replace('if(_.errCode!==0)return[];e.state_communitySharingPage.imageShareList', 'if(_.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList').Replace('if(g.errCode!==0)return[];e.state_communitySharingPage.imageShareList', 'if(g.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList').Replace('),y.errCode!==0)return[];if(!j)return[];e.state_communitySharingPage.imageShareList', '),!j)return[];if(y.errCode!==0)throw new Error("Community request failed");e.state_communitySharingPage.imageShareList')
$views.table = Replace-Once $views.table 't.jsx(N,{}),t.jsx(T,{type:"小标题",text:x.请稍候||"请稍候"})' 't.jsx(N,{text:x.请稍候})'
$views.table = 'import{X98Pager,X98CommunityPageState,isX98ProfileDevice}from"./index.b078bf5f.js";' + $views.table
$views.table = Replace-Once $views.table 'const x=W(),{safeExecute:h}' 'const x=W(),x98Remote=isX98ProfileDevice()&&u>0&&o.current社区分享SubpageIndex!==q.动画分享,x98List=o.state_communitySharingPage,{safeExecute:h}'
$views.table = Replace-Once $views.table 'n.length===0&&!o.isWaitingServerResponse?t.jsxs(y,' 'n.length===0&&!o.isWaitingServerResponse&&!(x98Remote&&(r>1||x98List.x98PageStatus==="loading"||x98List.x98PageStatus==="failed"))?t.jsxs(y,'
$views.table = Replace-Once $views.table 'children:[P().map((e,i)=>t.jsx(O,' 'children:[x98Remote&&n.length===0&&t.jsx(X98CommunityPageState,{page:d,status:x98List.x98PageStatus,retry:()=>x98List.x98PageRetry++}),P().map((e,i)=>t.jsx(O,'
$views.table = Replace-Once $views.table 'o.isWaitingServerResponse&&o.current社区分享SubpageIndex!=q.动画分享&&t.jsxs(y,' 'o.isWaitingServerResponse&&!x98Remote&&o.current社区分享SubpageIndex!=q.动画分享&&t.jsxs(y,'
$pagerStart = 't.jsxs(y,{type:"左右",w:"90%",h:60,style:{flex:"0 0 0%",justifyContent:"center",alignItems:"center",gap:"10px",padding:"10px 0",visibility:n.length>0?"visible":"hidden"}'
$views.table = Replace-Once $views.table $pagerStart ('isX98ProfileDevice()?(r>1&&(x98Remote||n.length)?t.jsx(X98Pager,{items:G(),page:d,total:r,seek:L,skip:U}):null):'+$pagerStart)
$bundle = Replace-Once $bundle 'd.jsx(h.Suspense,{fallback:d.jsx(d.Fragment,{}),children:d.jsx(gJ,{isOpen:i,' 'isX98ProfileDevice()?null:d.jsx(h.Suspense,{fallback:d.jsx(d.Fragment,{}),children:d.jsx(gJ,{isOpen:i,'

# Keep the original macro editor commands, event model, recorder and shortcuts.
$macro = $views.macro
$start = $macro.IndexOf('id:"macro-editing-page-container"')
if ($start -lt 0) {throw 'Editor de macros ausente.'}
$prefix = $macro.Substring(0,$start)
$editor = $macro.Substring($start)
$editor = $editor.Replace('o.jsx(I,{disabled:', 'o.jsx(X98MacroAction,{disabled:').Replace('o.jsx(G,{disabled:', 'o.jsx(X98Playback,{disabled:')
$editor = Replace-Once $editor 'children:C?.map((a,d)=>a.id?' 'children:isX98ProfileDevice()&&!C?.some(a=>a.id)?o.jsx(X98MacroEmpty,{}):C?.map((a,d)=>a.id?'
$editor = Replace-Once $editor 'o.jsx(h,{type:"左右",w:"full",style:{justifyContent:"flex-end",padding:"5px 25px"},children:o.jsx(Z,{type:"提示文本",text:p.设置完成之后请点击保存按钮保存宏' 'isX98ProfileDevice()?o.jsx(X98MacroHint,{count:t.currentSelectMacro?.event?.length||0,recording:e.isRecord!=="stop"}):o.jsx(h,{type:"左右",w:"full",style:{justifyContent:"flex-end",padding:"5px 25px"},children:o.jsx(Z,{type:"提示文本",text:p.设置完成之后请点击保存按钮保存宏'
$views.macro = 'import{X98MacroAction,X98Playback,X98MacroEmpty,X98MacroHint,isX98ProfileDevice}from"./index.b078bf5f.js";'+$prefix+$editor.Replace('o.jsx(X98MacroAction,{','o.jsx(isX98ProfileDevice()?X98MacroAction:I,{').Replace('o.jsx(X98Playback,{','o.jsx(isX98ProfileDevice()?X98Playback:G,{')

# Responsive X98 keyboard and magnetic controls
$bundle = Replace-Once $bundle 'd.jsx(q9,{children:d.jsxs(R,{type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}' 'd.jsx(q9,{children:d.jsxs(R,{className:"x98-board-row",type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}'
$fn = Replace-Once $fn 'e.jsx(k,{children:e.jsxs(i,{type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}' 'e.jsx(k,{children:e.jsxs(i,{className:"x98-board-row",type:"左右___主轴居中",h:"full",style:{flex:"1 1 0%"}'
$bundle = Replace-Once $bundle 'this.root.classList.add("x98-board")' '(this.root.classList.add("x98-board"),this.root.hasAttribute("viewBox")||this.root.setAttribute("viewBox","0 0 932 289"))'
$bundle = Replace-Once $bundle 'style:{flexWrap:"nowrap",overflowY:"auto",scrollbarGutter:"stable"}' 'className:"x98-travel",style:{flexWrap:"nowrap",overflowY:"auto"}'
$travelStart = $bundle.IndexOf('className:"x98-travel"')
if ($travelStart -lt 0) { throw 'Curso das teclas: área do driver não encontrada.' }
$travelEnd = $bundle.IndexOf('),E&&d.jsxs(R,{type:"左右",w:"full",h:"full",style:{overflow:"auto"}', $travelStart)
if ($travelEnd -le $travelStart) { throw 'Curso das teclas: fim da área do driver não encontrado.' }
$travelView = $bundle.Substring($travelStart, $travelEnd - $travelStart)
$travelView = Replace-Once $travelView 'flex:"1 1 500px",borderRight:"1px solid #E5E5E5",alignItems:"center",justifyContent:"center"},children:[d.jsx(R,{type:"左右",w:20,h:"full"}),d.jsx(R,{type:"上下",style:{marginBottom:"10px"},children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"full",children:d.jsxs(R,{type:"上下",style:{},children:[d.jsx(R,{type:"左右___主轴居中",w:"full",children:b.当前选中按键_多键' 'flex:"1 1 500px",borderRight:"1px solid #E5E5E5",alignItems:"center",justifyContent:"center"},children:[d.jsx(R,{type:"左右",w:20,h:"full"}),d.jsx(R,{className:"x98-travel-press",type:"上下",children:d.jsx(R,{type:"左右___主轴居中",w:"full",h:"auto",children:d.jsxs(R,{type:"上下",w:"full",children:[d.jsx(R,{type:"左右___主轴居中",w:"full",children:b.当前选中按键_多键'
$travelView = Replace-Once $travelView 'd.jsxs(R,{type:"左右___主轴居中",w:"full",h:"full",children:[d.jsx(E2,{}),d.jsxs(R,{type:"左右",w:"full",style:{gap:"20px"}' 'd.jsxs(R,{className:"x98-travel-graphic",type:"左右___主轴居中",w:"full",h:"auto",children:[d.jsx(E2,{}),d.jsxs(R,{type:"左右",w:"auto",style:{gap:"10px"}'
$travelView = Replace-Once $travelView 'style:{flex:"1 1 400px",minWidth:"400px",gap:"20px"},children:d.jsxs(R,{type:"上下",w:"full",h:"full",style:{justifyContent:"flex-start"}' 'style:{flex:"1 1 400px",minWidth:"400px",gap:"20px"},children:d.jsxs(R,{className:"x98-travel-rt",type:"上下",w:"full",h:"auto",style:{justifyContent:"flex-start"}'
$travelView = Replace-Once $travelView 'text:e.单独设置按键再次按下触发和松开重置行程||' 'text:x98Short("Separar acionamento e soltura do RT")||e.单独设置按键再次按下触发和松开重置行程||'
$bundle = $bundle.Substring(0, $travelStart) + $travelView + $bundle.Substring($travelEnd)
$bundle = Replace-Once $bundle 'style:{marginTop:"40px"},children:[d.jsx(te,{wrap:!0,type:"正文内容",text:e.单独设置按下抬起触发行程' 'className:"x98-split-travel",children:[d.jsx(te,{wrap:!0,type:"正文内容",text:x98Short("Separar o curso de pressão e liberação")||e.单独设置按下抬起触发行程'
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e.按键选择方式||"按键选择方式"})','d.jsx(te,{type:"正文内容",text:x98Short("Seleção")||e.按键选择方式||"按键选择方式"})')
$bundle = Replace-Once $bundle 'd.jsx(Hn,{text:e.拖选||"拖选",onClick:()=>{b.按键选择方式="拖选"},isCurrent:b.按键选择方式==="拖选",w:66,h:36})' 'd.jsx(X98TravelAction,{text:x98Short("Arrastar")||e.拖选||"拖选",onClick:()=>{b.按键选择方式="拖选"},isCurrent:b.按键选择方式==="拖选"})'
$bundle = Replace-Once $bundle 'd.jsx(Hn,{text:e.全选||"全选",onClick:()=>{b.selectAll(),b.按键选择方式="全选"},isCurrent:b.按键选择方式==="全选",w:66,h:36})' 'd.jsx(X98TravelAction,{text:x98Short("Selecionar tudo")||e.全选||"全选",onClick:()=>{b.selectAll(),b.按键选择方式="全选"},isCurrent:b.按键选择方式==="全选"})'
$bundle = $bundle.Replace('d.jsx(it,{text:e.取消选择||"取消选择",onClick:()=>{b.取消选择(),b.按键选择方式="拖选"}})','d.jsx(X98TravelAction,{text:x98Short("Limpar seleção")||e.取消选择||"取消选择",onClick:()=>{b.取消选择(),b.按键选择方式="拖选"}})')
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e["保存方式: 自动保存"]||"保存方式: 自动保存"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:w,children:d.jsx(Cr,{type:"问号",','d.jsx(te,{type:"正文内容",text:x98Short("Salvar automaticamente")||e["保存方式: 自动保存"]||"保存方式: 自动保存"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:w,children:d.jsx(Cr,{type:"问号",')
$bundle = Replace-Once $bundle 'd.jsx(te,{type:"小标题",text:e.防误触模式||"防误触模式"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:k,chi' 'd.jsx(te,{type:"小标题",text:x98Short("Evitar toques acidentais")||e.防误触模式||"防误触模式"}),d.jsxs(R,{style:{position:"relative"},children:[d.jsx(R,{divRef:k,chi'
$bundle = $bundle.Replace('d.jsx(te,{type:"正文内容",text:e.设置按键触发键程||"设置按键触发键程"})','d.jsx(te,{type:"正文内容",text:x98Short("Curso de acionamento")||e.设置按键触发键程||"设置按键触发键程"})')
$bundle = $bundle.Replace('text:e.全程连续快速触发RT||','text:x98Short("Rapid Trigger contínuo")||e.全程连续快速触发RT||')
$bundle = Replace-Once $bundle 'd.jsx(it,{disabled:b.当前选中按键_多键.length===0||v.当前选中按键_单键===void 0||v.getIsTravelAndDeadZoneDisabled(),text:e.死区设定||"死区设定",onClick:()=>{i(!0)}})' 'd.jsx(X98TravelAction,{disabled:b.当前选中按键_多键.length===0||v.当前选中按键_单键===void 0||v.getIsTravelAndDeadZoneDisabled(),text:x98Short("Zona morta")||e.死区设定||"死区设定",onClick:()=>{i(!0)}})'
$bundle = $bundle.Replace('d.jsx(it,{disabled:v.state_行程设置.autoSaveMode||v.当前选中按键_多键.length===0,text:e.确认||"确认",','d.jsx(X98TravelAction,{disabled:v.state_行程设置.autoSaveMode||v.当前选中按键_多键.length===0,text:x98Short("Confirmar")||e.确认||"确认",')
$bundle = Replace-Once $bundle 'd.jsx(it,{disabled:!1,text:e.RTStab||"RTStab",onClick:()=>{b.isShowRTStabSettingsDialogWindow=!0}})' 'd.jsxs(d.Fragment,{children:[d.jsx(X98TravelAction,{disabled:!1,text:x98Short("RT Stab")||e.RTStab||"RTStab",onClick:()=>{b.isShowRTStabSettingsDialogWindow=!0}}),isX98ProfileDevice()&&d.jsx(ProfileX98QuickTest,{})]})'
$bundle = Replace-Once $bundle 'text:e.键盘回报率||"键盘回报率"}),d.jsx(R,{type:"左右",w:"full",h:"48px",style:{gap:"16px",minWidth:"120px"},children:d.jsx("select",{value:b.getCurrentDevice()?.其他设置.reportRate,onChange:w=>{const x=b.getCurrentDevice();x&&(x.其他设置.reportRate=Number(w.target.value))},style:{width:"240px",height:"48px",backgroundColor:"#F8F8F8",borderRadius:"8px",border:"1px solid transparent",minWidth:"120px",maxWidth:"100%",transition:"all 0.2s ease",textAlign:"center"},children:v.reportRateOptionList.map(w=>d.jsxs("option",{value:w,children:[w," Hz"]},w))})' 'text:x98Short("Taxa de atualização (polling rate)")||e.键盘回报率||"键盘回报率"}),d.jsx(R,{className:"x98-rate",type:"左右",w:"full",children:d.jsx(X98Picker,{kind:"rate",title:x98Short("Taxa de atualização")||e.键盘回报率,current:Number(b.getCurrentDevice()?.其他设置.reportRate),items:v.reportRateOptionList.map(w=>({value:Number(w),name:w+" Hz"})),onSelect:w=>{const x=b.getCurrentDevice();if(x)x.其他设置.reportRate=Number(w)}})'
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
# Keep preset bookkeeping in the existing RGB undo and redo snapshots.
$bundle = $bundle.Replace('{currentIndex:this.currentIndex,totalFrames:JSON.parse(JSON.stringify(this.totalFrames))}', 'captureX98LightingHistory(this)')
$bundle = $bundle.Replace('captureX98LightingHistory(this)),this.totalFrames=e.totalFrames,this.currentIndex=e.currentIndex', 'captureX98LightingHistory(this)),restoreX98LightingHistory(this,e)')
$bundle = Replace-Once $bundle 'async clearCurrentFrame(){const e=this.totalFrames?.[this.currentIndex];e&&Array.isArray(e.allKey)' 'async clearCurrentFrame(){const e=this.totalFrames?.[this.currentIndex];x98GamePaintByFrame.delete(e);e&&Array.isArray(e.allKey)'
$initialization = @'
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
function ProfileX98QuickTest(){
    const pt=v.languageCode==="pt";
    const [open,setOpen]=h.useState(false);
    const [counts,setCounts]=h.useState({down:0,up:0,last:"",held:[]});
    const pad=h.useRef(null),trigger=h.useRef(null),held=h.useRef(new Set());
    const id=h.useId();
    const reset=()=>{
        held.current.clear();
        setCounts({down:0,up:0,last:"",held:[]});
    };
    const close=()=>{
        reset();
        setOpen(false);
        trigger.current.focus();
    };
    h.useEffect(()=>{if(open)pad.current.focus()},[open]);
    function handle(event,down){
        const key=event.code;
        if(event.key==="Escape"){if(down){event.preventDefault();close()}return}
        if(event.key==="Tab"||event.metaKey||event.altKey||event.isComposing||!key)return;
        event.preventDefault();
        event.stopPropagation();
        if(down?(event.repeat||held.current.has(key)):!held.current.has(key))return;
        if(down)held.current.add(key);
        else held.current.delete(key);
        const current=[...held.current];
        const label=key.replace(/^(Key|Digit)/,"");
        setCounts(previous=>({down:previous.down+Number(down),up:previous.up+Number(!down),last:label,held:current}));
    }
    return d.jsxs("div",{className:"x98-quick-test",children:[
        d.jsx("button",{type:"button",className:"x98-action",ref:trigger,"aria-controls":id,"aria-expanded":open,
            onClick:()=>open?close():setOpen(true),children:pt?"Teste rápido":"Quick test"}),
        open&&d.jsxs("section",{id,className:"x98-quick-test-panel","aria-label":pt?"Teste rápido de teclas":"Quick key test",children:[
            d.jsx("p",{children:pt?"Pressione as teclas com a área de teste em foco. O painel mostra os eventos que chegam ao app.":"Press keys with the test area focused. This panel shows events received by the app."}),
            d.jsxs("div",{ref:pad,className:"x98-test-pad",tabIndex:0,role:"group",
                "aria-label":pt?"Área de teste. Pressione Esc para sair.":"Test area. Press Escape to close.",
                onKeyDown:event=>handle(event,true),onKeyUp:event=>handle(event,false),
                onBlur:()=>{
                    held.current.clear();
                    setCounts(previous=>({...previous,held:[]}));
                },
                children:[
                    d.jsx("strong",{children:counts.last||(pt?"Pressione uma tecla":"Press a key")}),
                    d.jsx("span",{children:pt?
                        `Pressões: ${counts.down} · Solturas: ${counts.up} · Seguradas: ${counts.held.length}`:
                        `Presses: ${counts.down} · Releases: ${counts.up} · Held: ${counts.held.length}`})
                ]}),
            d.jsx("p",{className:"x98-test-note",children:pt?"Eventos do Windows. O teste não mede curso nem latência.":"Windows key events. This test does not measure travel or latency."}),
            d.jsxs("div",{className:"x98-test-actions",children:[
                d.jsx(X98TravelAction,{onClick:()=>{reset();pad.current.focus()},text:pt?"Zerar":"Reset"}),
                d.jsx(X98TravelAction,{onClick:close,text:pt?"Fechar":"Close"})
            ]})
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
function X98CommunityPageState({page,status,retry}){
    const pt=v.languageCode==="pt";
    const message=status==="loading"?(pt?`Carregando página ${page}…`:`Loading page ${page}…`):
        status==="failed"?(pt?`Não foi possível carregar a página ${page}.`:`Could not load page ${page}.`):
        (pt?"Nenhuma publicação nesta página.":"No posts on this page.");
    return d.jsxs("div",{className:"x98-community-page-state",children:[
        d.jsx("span",{role:"status",children:message}),
        status==="failed"&&d.jsx(ProfileX98Action,{size:"sm",onClick:retry,children:pt?"Tentar novamente":"Retry"})
    ]});
}
function X98Pager({items,page,total,seek,skip}){
    const pt=v.languageCode==="pt",[entry,setEntry]=h.useState("");
    const move=next=>{if(next!==page&&next>=1&&next<=total)seek(next);setEntry("")};
    h.useEffect(()=>setEntry(""),[page,total]);
    const step=delta=>d.jsx("button",{type:"button","aria-label":delta<0?(pt?"Página anterior":"Previous page"):(pt?"Próxima página":"Next page"),
        disabled:delta<0?page<=1:page>=total,onClick:()=>move(page+delta),children:d.jsx(X98Glyph,{path:delta<0?"m15 6-6 6 6 6":"m9 6 6 6-6 6"})});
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
function X98Block({title,icon,children,extra=""}){
    return d.jsxs("section",{className:"x98-block "+extra,children:[
        d.jsxs("h2",{children:[d.jsx(X98Glyph,{path:icon,size:20}),title]}),children
    ]})
}
function X98Prefs({strings:t,version,firmware,update,upgrade,checking,start,setStart,hide,extra}){
    const pt=v.languageCode==="pt";
    const [tray,setTray]=h.useState(()=>localStorage.getItem("isAutoHide")==="true");
    const row=(key,value,label,onClick,disabled)=>d.jsxs("div",{className:"x98-version",children:[
        d.jsx("span",{children:key}),d.jsx("strong",{children:value||"—"}),
        label&&d.jsx("button",{className:"x98-action",type:"button",onClick,disabled,children:label})
    ]});
    const toggle=(title,enabled,change)=>d.jsxs("button",{className:"x98-pref-toggle",role:"switch","aria-checked":enabled,type:"button",
        onClick:()=>change(!enabled),children:[title,d.jsx("span",{"aria-hidden":true})]});
    return d.jsxs("div",{className:"x98-workspace",children:[d.jsxs("div",{className:"x98-page-body",children:[
        d.jsx("h1",{children:pt?"Configurações":"Settings"}),
        d.jsxs(X98Block,{title:pt?"Versões e atualizações":t.更新,icon:"M12 3v12m-5-5 5 5 5-5M4 15v4a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-4",children:[
            row(t.驱动版本,version,t.检查更新,update),row(t.固件版本,firmware,checking?t.获取中:pt?"Atualizar firmware":t.固件升级,upgrade,checking),
            extra&&row(t.IOT版本,extra)
        ]}),
        d.jsxs(X98Block,{title:pt?"Inicialização e janela":t.启动选项,icon:"M4 4h16v12H4zM8 20h8M12 16v4",children:[
            toggle(pt?"Iniciar com o Windows":t.开机启动,start,setStart),
            toggle(pt?"Minimizar para a bandeja ao fechar":t.关闭时最小化到托盘不退出程序,tray,next=>{hide(next);setTray(next)})
        ]}),
        d.jsxs("section",{className:"x98-reset-row",children:[
            d.jsxs("div",{children:[d.jsx("h2",{children:pt?"Restaurar teclado":"Reset keyboard"}),
                d.jsx("p",{children:pt?"Substitui os ajustes do teclado. Exporte seus perfis antes de continuar.":"Replaces keyboard settings. Export your profiles first."})]}),
            d.jsx(ProfileX98Reset,{})
        ]})
    ]})]})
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
    return d.jsx("div",{className:"x98-workspace",children:d.jsxs("div",{className:"x98-page-body",children:[
        d.jsx("h1",{children:pt?"Minha conta":"Account"}),
        user?d.jsxs("div",{className:"x98-account-grid",children:[
            d.jsxs(X98Block,{title:pt?"Dados da conta":t.个人信息,icon:person,children:[
                d.jsxs("dl",{children:[d.jsx("dt",{children:pt?"Apelido":t.账户昵称}),d.jsx("dd",{children:user.name||"—"}),
                    d.jsx("dt",{children:pt?"E-mail":t.当前登陆邮箱}),d.jsx("dd",{children:user.email||"—"})]}),
                d.jsx("button",{type:"button",className:"x98-action",disabled:locked,onClick:()=>run(logout),children:pt?"Sair da conta":t.退出登录})
            ]}),
            d.jsx(X98Block,{title:t.修改密码,icon:"M5 10h14v11H5zM8 10V7a4 4 0 0 1 8 0v3M12 14v3",children:[
                d.jsxs("form",{key:"password",autoComplete:"off",onSubmit:event=>{event.preventDefault();if(valid)run(submit)},children:[
                    ...names.map((_,i)=>view(i)),d.jsx("button",{type:"submit",className:"x98-action primary",disabled:!valid,children:pt?"Salvar nova senha":t.确认修改}),
                    d.jsx("p",{children:pt?"Após a troca, entre novamente com a nova senha.":"Sign in again after changing your password."})
                ]})
            ]})
        ]}):d.jsxs(X98Block,{title:t.暂未登录,icon:person,children:[
            d.jsx("p",{children:t.登录后即可下载发布作品}),d.jsx("button",{className:"x98-action primary",type:"button",onClick:login,children:t.登录+" / "+t.注册})
        ]})
    ]})})
}
function X98MacroAction({type,onClick,disabled,stopMouseDownEventPropagation}){
    const pt=v.languageCode==="pt";
    const [name,alt,path]=({
        "热门":["Comunidade","Community","M3 4h18v13H9l-6 4ZM8 9h8M8 12h5"],
        "添加宏":["Nova macro","New macro","M5 12h14M12 5v14"],
        "开始录制":["Gravar","Record","M20 12A8 8 0 1 1 4 12a8 8 0 1 1 16 0M14 12a2 2 0 1 1-4 0 2 2 0 1 1 4 0"],
        "停止录制":["Parar","Stop","M6 6h12v12H6Z"],
        "添加":["Adicionar","Add","M5 12h14M12 5v14"],
        "清空":["Limpar","Clear","M4 7h16M9 4h6M6 7l1 14h10l1-14m-8 4v6m4-6v6"],
        "保存":["Salvar","Save","M4 4h13l4 4v12H4ZM8 4v6h8V4M8 20v-6h9v6"]
    })[type]||[type,type,""];
    return d.jsxs("button",{type:"button",className:"x98-action"+(["保存","添加宏"].includes(type)?" primary":type==="停止录制"?" stop":""),
        disabled,onMouseDown:stopMouseDownEventPropagation?e=>e.stopPropagation():undefined,onClick,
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
        d.jsx("p",{children:pt?"Use Nova macro para começar ou escolha uma na Comunidade.":"Create a macro or pick one from the community."})]})
}
function X98MacroHint({count,recording}){
    const pt=v.languageCode==="pt";
    return d.jsxs("div",{className:"x98-macro-hint",children:[
        d.jsx("strong",{children:count+" "+(pt?count===1?"evento":"eventos":count===1?"event":"events")}),
        recording?(pt?"Gravando…":"Recording…"):count?(pt?"Salve para manter as alterações.":"Save to keep your changes."):(pt?"Grave uma sequência ou adicione eventos.":"Record a sequence or add events.")
    ]})
}
function ProfileX98Reset(){
    const ref=h.useRef(null),pending=h.useRef(null),pt=v.languageCode==="pt";
    const title=pt?"Restaurar padrões de fábrica":"Restore factory defaults";
    const open=()=>{
        if(v.宏编辑.isRecord!=="stop"||!v.getCurrentDevice()?.isOnline)return;
        pending.current=v.getCurrentDevice();
        ref.current.showModal();
        ref.current.querySelector("button").focus()
    };
    const reset=()=>{
        const original=pending.current;
        ref.current.close();
        if(!original?.isOnline||original!==v.getCurrentDevice()||v.宏编辑.isRecord!=="stop"){
            xe.error(pt?"O teclado mudou. A restauração foi cancelada.":"Keyboard changed. Reset canceled.",v.toastOptions);return
        }
        v.恢复出厂设置()
    };
    h.useEffect(()=>bindX98Backdrop(ref.current,()=>ref.current.close()),[]);
    return d.jsxs(h.Fragment,{children:[
        d.jsx("button",{type:"button",className:"x98-reset",disabled:!v.getCurrentDevice()?.isOnline||v.宏编辑.isRecord!=="stop",onClick:open,children:title}),
        d.jsxs("dialog",{className:"x98-warning",ref,role:"alertdialog","aria-labelledby":"x98-reset-title","aria-describedby":"x98-reset-info",children:[
            d.jsx("h2",{id:"x98-reset-title",children:title+"?"}),
            d.jsx("p",{id:"x98-reset-info",children:pt?"Os ajustes gravados no X98 HE serão substituídos. Exporte os perfis que deseja manter antes de continuar.":"Saved X98 HE settings will be replaced. Export profiles you want to keep before continuing."}),
            d.jsxs("div",{children:[d.jsx("button",{type:"button",onClick:()=>ref.current.close(),children:pt?"Cancelar":"Cancel"}),d.jsx("button",{type:"button",onClick:reset,children:pt?"Restaurar teclado":"Reset keyboard"})]})
        ]})
    ]})
}
const x98LayersPath="m12 3 10 5-10 5L2 8l10-5ZM2 12l10 5 10-5M2 16l10 5 10-5";
function X98Glyph({path,size=18}){
    return d.jsx("svg",{width:size,height:size,viewBox:"0 0 24 24",stroke:"currentColor",fill:"none",strokeWidth:1.8,strokeLinecap:"round",strokeLinejoin:"round","aria-hidden":true,children:d.jsx("path",{d:path})})
}
function mountX98Picker(host){
    const root=H_.createRoot(host);
    return {
        render:props=>root.render(d.jsx(X98Picker,props)),
        dispose:()=>queueMicrotask(()=>root.unmount())
    };
}
function X98Picker({items,current,title,caption,disabled,onSelect,manage,kind}){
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
            disabled,"aria-haspopup":"menu","aria-label":title+" · "+(selected?.name||""),"aria-expanded":open,"aria-controls":open?id:undefined,
            onClick:()=>setOpen(!open),onKeyDown:e=>{if(["ArrowDown","ArrowUp"].includes(e.key)){e.preventDefault();setOpen(true)}},
            children:[kind==="language"&&d.jsx(X98Glyph,{size:17,path:"M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M3 12h18M12 3C6 8 6 16 12 21 18 16 18 8 12 3Z"}),kind==="profile"&&d.jsx(X98Glyph,{path:x98LayersPath}),caption&&d.jsx("span",{children:caption}),
                d.jsx("strong",{children:kind==="language"&&current==="pt"?"Português":selected?.name||title}),d.jsx(X98Glyph,{size:16,path:"m6 9 6 6 6-6"})]}),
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
        const events=["attackshark-x98he-alias-change","attackshark-x98he-profile-confirmed","attackshark-x98he-reset"];
        for(const event of events)window.addEventListener(event,refresh);
        return()=>{for(const event of events)window.removeEventListener(event,refresh)};
    },[]);
    const device=v.getCurrentDevice(),index=device?.KB改键设置?.当前按键层,pt=v.languageCode==="pt";
    const [pending,setPending]=h.useState(false);
    if(!device?.isOnline||!Number.isInteger(index)||index<0||index>3)return null;
    const items=Array.from({length:4},(_,i)=>({value:i,name:profileX98LocalLabel(i,(pt?"Perfil ":"Profile ")+(i+1))}));
    const change=async next=>{
        if(pending||v.宏编辑.isRecord!=="stop")return;
        const panel=document.querySelector(".attackshark-slots");
        if(panel){
            const button=panel.querySelector('[data-activate="'+next+'"]');
            if(!button||button.disabled||panel.getAttribute("aria-busy")==="true"){
                xe.error(pt?"Aguarde o fim da operação em Perfis.":"Please wait for Profiles to finish.",v.toastOptions);
            }else button.click();
            return;
        }
        setPending(true);
        try{
            const actions=await import("./perfis-x98he.mjs");
            if(device!==v.getCurrentDevice()||index!==device.KB改键设置.当前按键层)throw new Error(pt?"O dispositivo ou perfil ativo mudou.":"Device or profile changed.");
            await actions.activateSlot(next,index);
        }catch(err){xe.error(err.message,v.toastOptions)}
        finally{setPending(false)}
    };
    return d.jsx(X98Picker,{kind:"profile",title:pt?"Perfil ativo":"Active profile",caption:pending?(pt?"Ativando…":"Activating…"):"Slot "+(index+1),items,current:index,
        disabled:pending||v.宏编辑.isRecord!=="stop"||device.deviceType.other?.isLayerSelectionDisabledOnDriver||v.isLoading,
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
    const initializing=x98Boot&&(v.isShowWelcomePage||v.isLoading||v.isInitializingDevice||reading);
    const prompt=x98Boot&&(v.isShowDeviceRecoveryPage||v.isShowFirmwareUpgradeSuccessDialogBeforeWelcomePage||v.isShowLogInOrRegisterPopUp);
    h.useLayoutEffect(()=>{
        if(!x98Boot)return;
        if(prompt){finishX98Boot();return}
        if(initializing)return;
        const settle=setTimeout(()=>{
            if(document.querySelector(".attackshark-nav-item")||!isX98ProfileDevice())finishX98Boot();
        },90);
        return()=>clearTimeout(settle);
    },[initializing,prompt]);
}
function X98Load({text,shouldLockScreen}){
    return d.jsxs("div",{className:"x98-load"+(shouldLockScreen?" x98-load-cover":""),role:"status",children:[
        d.jsx("div",{className:"x98-loading-track","aria-hidden":true}),
        d.jsx("span",{children:text||(v.languageCode==="pt"?"Carregando…":"Loading…")})
    ]})
}
function ProfileX98Tools(){
    const pt=v.languageCode==="pt",device=v.getCurrentDevice(),mag=!device.deviceType.other?.noMagneticSwitch;
    const go=(index,sub=0)=>{v.currentHomePageIndex=index;b.current键盘设置页SubpageIndex=sub;b.current磁轴设置SubpageIndex=0};
    const link=(icon,title,subtitle,action)=>d.jsxs("button",{type:"button",className:"x98-tool",onClick:action,children:[
        d.jsx("svg",{viewBox:"0 0 24 24",fill:"none",stroke:"currentColor",strokeWidth:1.6,strokeLinecap:"round",strokeLinejoin:"round","aria-hidden":true,children:d.jsx("path",{d:icon})}),
        d.jsxs("span",{children:[d.jsx("strong",{children:title}),d.jsx("small",{children:subtitle})]}),
        d.jsx("svg",{viewBox:"0 0 24 24",fill:"none",stroke:"currentColor",strokeWidth:1.8,"aria-hidden":true,children:d.jsx("path",{d:"m9 6 6 6-6 6"})})]});
    return d.jsxs("div",{className:"x98-tools",children:[
        mag&&link("M8 9V4h8v5M4 9h16v10H4zM8 19v2m8-2v2M9 13h6",pt?"Switches magnéticos":"Magnetic switches",pt?"Ponto de atuação e Rapid Trigger":"Actuation point and Rapid Trigger",()=>go(kt.键盘设置页,vi.磁轴设置)),
        mag&&link("M3 6h6m4 0h8M3 18h10m4 0h4M9 3v6h4V3zM13 15v6h4v-6z",pt?"Teclas avançadas":"Advanced keys",pt?"Ações por curso e combinações de teclas":"Travel actions and key combinations",()=>go(kt.键盘设置页,vi.高级设置)),
        link(x98NavPaths["宏编辑"],"Macros",pt?"Gravar e editar sequências de teclas":"Record and edit key sequences",()=>go(kt.宏编辑页))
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
            return modes;
        });
        const rate=await dev.getReportRate?.();
        const reportRate=Number.isInteger(rate)&&rate>0&&rate<=8000?rate:undefined;
        if(await dev.getCurrentProfile()!==index)throw new Error("O slot mudou durante a leitura.");
        assertX98SnapshotSlot(device,request);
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
        request.progress?.(phase,"ok",performance.now()-start);
        return result;
    }catch(error){
        request.progress?.(phase,request.mayHaveWritten?"unknown":"failed",performance.now()-start);
        throw error;
    }
}
function requestX98Restore(device,index,profile,progress){
    if(device.deviceType.connect!=="usb"||!device.isOnline)return Promise.reject(new Error("Conecte o X98 HE por USB para restaurar."));
    if(x98RestoreRequests.has(device)||x98SnapshotRequests.has(device)||x98LightingRequests.has(device))return Promise.reject(new Error("Aguarde a operação USB em andamento."));
    return new Promise((resolve,reject)=>{
        const request={index,profile,resolve,reject,progress,started:false,expired:false,mayHaveWritten:false};
        request.timeout=setTimeout(()=>{
            request.expired=true;
            if(!request.started)x98RestoreRequests.delete(device);
            const message=request.started?"O teclado não confirmou a gravação a tempo. Leia o slot antes de repetir.":"O driver não iniciou a gravação a tempo.";
            reject(Object.assign(new Error(message),{outcomeUnknown:request.mayHaveWritten}));
        },30000);
        x98RestoreRequests.set(device,request);
    });
}
async function processX98Restore(driver){
    const device=driver.dj;
    const request=x98RestoreRequests.get(device);
    if(!request||request.started||device.按键修改动作||
        device.读取设备状态事件!=="none_调用结束"||device.恢复默认状态事件!=="none_调用结束")return;
    request.started=true;
    const {index,profile}=request;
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
            modes=await observeX98Step(request,"magnetic",async()=>{
                checkSlot();
                const saved=new Map(profile.magnetismModes.map(mode=>[mode.original+":"+mode.index,mode]));
                const current=await readX98Magnetic(dev);
                if(!Array.isArray(current)||!current.length)throw new Error("Não foi possível ler os ajustes magnéticos do teclado.");
                const available=new Set(current.map(mode=>mode.original+":"+mode.index));
                if([...saved.keys()].some(key=>!available.has(key)))throw new Error("O mapa magnético do backup não corresponde ao teclado conectado.");
                return current.map(mode=>saved.get(mode.original+":"+mode.index)??mode);
            });
        }
        await observeX98Step(request,"mapping",async()=>{
            for(const layer of layers){
                checkSlot();
                request.mayHaveWritten=true;
                if(!await dev.setKeyConfig(layer.configs,index,layer.sonProfile)){
                    throw new Error("O teclado recusou a gravação de uma camada de teclas.");
                }
            }
            if(typeof dev._getKeyMatrix==="function"&&typeof dev._configsToMatrix==="function"){
                for(const layer of layers){
                    checkSlot();
                    const expected=await dev._configsToMatrix(layer.configs);
                    const actual=await readX98Packets(dev,dev.FEA_CMD_GET_KEYMATRIX,8,8,()=>dev._getKeyMatrix(index,layer.sonProfile));
                    if(!expected?.length||!actual||expected.some((value,i)=>value!==actual[i])){
                        throw new Error("O teclado devolveu mapeamentos diferentes na camada "+(layer.sonProfile+1)+".");
                    }
                }
            }
        });
        if(modes){
            await observeX98Step(request,"magnetic",async()=>{
                checkSlot();
                if("上一笔的磁轴数据" in dev)dev.上一笔的磁轴数据={};
                if(!await dev.setMultiMagnetismInfo(modes))throw new Error("O teclado recusou os ajustes magnéticos.");
                const actual=new Map((await readX98Magnetic(dev)??[]).map(mode=>[mode.original+":"+mode.index,mode]));
                for(const saved of profile.magnetismModes){
                    const got=actual.get(saved.original+":"+saved.index);
                    const values=["travel","liftTravel","deadZoneTravel","firePressTravel","fireLiftTravel"];
                    if(!got||got.option!==saved.option||
                        (typeof saved.fire==="boolean"&&Boolean(got.fire)!==saved.fire)||
                        values.some(field=>typeof saved[field]==="number"&&typeof got[field]==="number"&&Math.abs(got[field]-saved[field])>.011)){
                        throw new Error("A leitura do teclado divergiu do backup magnético.");
                    }
                }
            });
        }
        checkSlot();
        if(profile.reportRate){
            await observeX98Step(request,"rate",async()=>{
                checkSlot();
                const current=await dev.getReportRate();
                checkSlot();
                if(current===profile.reportRate)return;
                request.mayHaveWritten=true;
                if(!await dev.setReportRate(profile.reportRate)||await dev.getReportRate()!==profile.reportRate){
                    throw new Error("A taxa de atualização não foi confirmada.");
                }
                device.其他设置.reportRate=profile.reportRate;
                driver.prevReportRate=profile.reportRate;
            });
        }
        driver.___存储按键信息(layers,modes?[{profile:index,modes}]:[],[]);
        await driver.___获取所有按键信息(index);
        request.resolve();
    }catch(error){
        if(request.mayHaveWritten){
            request.reject(Object.assign(new Error("A gravação pode ter sido parcial. Leia o slot antes de repetir. "+error.message),{outcomeUnknown:true}));
        }else request.reject(error);
    }
    finally{
        clearTimeout(request.timeout);
        x98RestoreRequests.delete(device);
    }
}
function requestX98Lighting(device,index,lighting){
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
        x98LightingRequests.set(device,{index,lighting,resolve,reject,timeout,started:false});
    });
}
async function processX98Lighting(driver){
    const device=driver.dj;
    const request=x98LightingRequests.get(device);
    if(!request||request.started||device.按键修改动作)return false;
    request.started=true;
    try{
        if(!device.isOnline||device.KB改键设置.当前按键层!==request.index){
            throw new Error("O teclado ou o slot ativo mudou durante a operação de iluminação.");
        }
        const settings=request.lighting;
        if(settings){
            if(settings.type!=="LightOff"&&!device.deviceType.lightLayout.types.some(mode=>mode.type===settings.type)){
                throw new Error("O firmware não reconhece o efeito RGB deste arquivo.");
            }
            if(settings.picture){
                const before=await readX98LightPicture(driver.dev,settings.option);
                if(before.length!==settings.picture.length||before.some((key,i)=>key.hid!==settings.picture[i].hid||key.index!==settings.picture[i].index)){
                    throw new Error("A pintura por tecla não corresponde ao layout conectado.");
                }
                if(!await driver.dev.setLightPic(settings.picture,settings.option)){
                    throw new Error("O teclado recusou a gravação da pintura.");
                }
                const written=await readX98LightPicture(driver.dev,settings.option);
                if(written.length!==settings.picture.length||written.some((key,i)=>key.hid!==settings.picture[i].hid||key.index!==settings.picture[i].index||key.rgb!==settings.picture[i].rgb)){
                    throw new Error("As cores retornadas pelo teclado diferem da pintura salva.");
                }
            }
            let accepted=true;
            const {picture,...effect}=settings;
            await driver.___checkChanges(driver.prevLight,effect,async()=>{
                accepted=Boolean(await driver.dev.setLightSetting(effect));
                if(accepted)await driver.getLight();
            });
            if(!accepted)throw new Error("O teclado recusou o efeito RGB.");
        }
        const actual=await driver.dev.getLightSetting();
        if(!actual)throw new Error("O teclado não retornou o estado do RGB.");
        if(settings&&["type","bright","speed","rgb","dazzle","option"].some(key=>actual[key]!==settings[key])){
            throw new Error("O teclado retornou uma configuração RGB diferente da solicitada.");
        }
        if(actual.type==="LightUserPicture"&&!settings){
            const picture=await readX98LightPicture(driver.dev,actual.option);
            const confirmation=await readX98LightPicture(driver.dev,actual.option);
            if(JSON.stringify(picture)!==JSON.stringify(confirmation))throw new Error("As duas leituras da pintura retornaram cores diferentes.");
            actual.picture=picture;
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
    if(Number(device?.deviceType?.id)===2964&&index>=0&&index<4){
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
            setNotice(detail.index);
            clearTimeout(timer);
            timer=setTimeout(()=>setNotice(null),5500);
        };
        last.current=device.KB改键设置?.当前按键层;
        window.addEventListener("attackshark-x98he-profile-confirmed",onChange);
        return()=>{clearTimeout(timer);window.removeEventListener("attackshark-x98he-profile-confirmed",onChange)};
    },[device]);
    if(Number(device?.deviceType?.id)!==2964)return d.jsx(_O,{children:d.jsx(te,{type:"设备型号",text:device?.deviceType?.displayName??""})});
    const pt=v.languageCode==="pt";
    const index=device.KB改键设置?.当前按键层??0;
    const label=pt?"Perfil":"Profile";
    const name=n=>profileX98LocalLabel(n,`${label} ${n+1}`);
    const transport=device.deviceType.connect==="usb"?"USB":device.deviceType.connect==="24g"?"2,4 GHz":"Bluetooth";
    return d.jsxs("div",{className:"attackshark-device-info",children:[
        d.jsx("strong",{children:"Attack Shark X98 HE"}),
        d.jsxs("span",{className:"x98-connection",children:[d.jsx("i",{"aria-hidden":true}),transport]}),

        H_.createPortal(d.jsx("span",{role:"status",className:"attackshark-profile-notice",hidden:notice===null,children:notice===null?"":`${name(notice)} ${pt?"ativado":"active"}`}),document.body)
    ]});
}
function isX98ProfileDevice(){
    return Number(v.getCurrentDevice()?.deviceType?.id)===2964;
}
function ProfileX98DeviceSwitch({type,online,deviceName,onClick,style}){
    return d.jsx(h.Suspense,{fallback:d.jsx(Zt,{}),children:d.jsx(vJ,{type,status:online?"on":"off",deviceName,onClick,style})});
}
function ProfileX98SingleDeviceButton({onClick}){
    const label=v.languageCode==="pt"?"Selecionar Attack Shark X98 HE":"Select Attack Shark X98 HE";
    return d.jsx("button",{type:"button",className:"x98-device-button",onClick,"aria-label":label,"data-x98-tip":label,
        children:d.jsx(X98Glyph,{path:x98NavPaths["键盘设置"],size:22})});
}
function ProfileX98Credit(){
    const url="https://www.kevenvieira.me/";
    return d.jsxs("div",{className:"attackshark-device-credit",children:[
        d.jsx("span",{children:"Made by"}),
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
    const id=h.useId();
    function moveFocus(event){
        const items=Array.from(event.currentTarget.querySelectorAll('[role="tab"]'));
        const index=items.indexOf(event.target);
        const amount={ArrowLeft:-1,ArrowRight:1}[event.key];
        const next=event.key==="Home"?0:event.key==="End"?items.length-1:amount?(index+amount+items.length)%items.length:-1;
        if(next<0)return;
        event.preventDefault();
        items[next]?.focus();
    }
    return d.jsxs("div",{"data-slot":"tabs",children:[
        d.jsx("div",{role:"tablist","aria-label":v.languageCode==="pt"?"Iluminação":"Lighting","data-slot":"tabs-list","data-variant":"line",onKeyDown:moveFocus,
            children:tabs.map(({key,title})=>d.jsx("button",{type:"button",role:"tab",id:`${id}-${key}`,"aria-controls":`${id}-panel`,"aria-selected":key===currentTab,
                "data-slot":"tabs-trigger","data-state":key===currentTab?"active":"inactive",tabIndex:key===currentTab?0:-1,onClick:()=>onTabChange(key),children:title},key))}),
        d.jsx("section",{role:"tabpanel",id:`${id}-panel`,"aria-labelledby":`${id}-${currentTab}`,"data-slot":"tabs-content",tabIndex:0,children}),currentTab===tabs[0]?.key&&d.jsx(ProfileX98Tools,{})
    ]});
}
function ProfileX98LightHeader({title}){
    if(!isX98ProfileDevice())return null;
    const pt=v.languageCode==="pt";
    return d.jsxs("header",{className:"x98-light-header",children:[
        d.jsx("h1",{children:pt?"Iluminação":title||"Lighting"})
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
async function paintX98LightKeys({codes,keys,editor,isCurrent,replacePreset=false}){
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
        if(replacePreset)next.set(code,{original:keys[code].keyColor,applied:color});
        else next.delete(code);
        keys[code].keyColor=color;
    }
    if(next.size)x98GamePaintByFrame.set(frame,next);
    else x98GamePaintByFrame.delete(frame);
    await editor.syncKeyboardColorsToCurrentFrame();
    return true;
}
function ProfileX98LightTargets(){
    ze(false,12);
    const [busy,setBusy]=h.useState(false),[status,setStatus]=h.useState("");
    const groupMenu=h.useRef(null);
    const [groupsOpen,setGroupsOpen]=h.useState(false);
    h.useEffect(()=>{
        if(!groupsOpen)return;
        const menu=groupMenu.current;
        if(!menu)return;
        const closeOutside=event=>{if(!menu.contains(event.target))menu.open=false};
        document.addEventListener("pointerdown",closeOutside,true);
        document.addEventListener("focusin",closeOutside);
        return()=>{
            document.removeEventListener("pointerdown",closeOutside,true);
            document.removeEventListener("focusin",closeOutside);
        };
    },[groupsOpen]);
    const [heading,groups,arrows,numbers]=x98LightingTargetLabels[v.languageCode]??x98LightingTargetLabels.en;
    const pt=v.languageCode==="pt";
    const editor=b.state_lightCustomizationPage;
    const device=v.getCurrentDevice();
    const ready=Boolean(device?.isOnline&&!device.其他设置?.省电模式是否开启&&
        !editor.isPlayingPreview&&Object.keys(b.keyboardState?.keys??{}).length);
    async function paint(name,codes,replacePreset=false){
        if(busy||!ready)return;
        setBusy(true);
        setStatus("");
        try{
            const keys=b.keyboardState.keys;
            const applied=await paintX98LightKeys({codes,keys,editor,replacePreset,
                isCurrent:()=>v.getCurrentDevice()===device&&b.keyboardState.keys===keys&&b.state_lightCustomizationPage===editor});
            if(applied)setStatus(pt?"Prévia atualizada · "+name:"Preview updated · "+name);
        }catch{
            setStatus(pt?"Não foi possível pintar a seleção.":"Could not paint the selection.");
        }finally{setBusy(false)}
    }
    const groupNames={WASD:"WASD",arrows,numbers,functions:"F1–F12"};
    return d.jsxs("div",{className:"x98-light-targets",children:[
        d.jsx("span",{className:"x98-light-target-label",children:heading}),
        ...x98GameLighting.map(({name,keys})=>d.jsx(ProfileX98Action,{size:"sm",disabled:busy||!ready,"data-game-preset":name,
            "data-x98-tip":pt?"Substitui o preset anterior pelas teclas de "+name+" na cor atual.":"Replace the previous preset with "+name+" keys in the current color.",
            onClick:()=>void paint(name,keys,true),children:name},name)),
        d.jsxs("details",{className:"x98-light-groups",ref:groupMenu,onToggle:event=>setGroupsOpen(event.currentTarget.open),onKeyDown:event=>{
            if(event.key!=="Escape"||!event.currentTarget.open)return;
            event.preventDefault();
            event.currentTarget.open=false;
            event.currentTarget.querySelector("summary").focus();
        },children:[
            d.jsxs("summary",{children:[groups,d.jsx(X98Glyph,{size:14,path:"m6 9 6 6 6-6"})]}),
            d.jsx("div",{className:"x98-light-group-options",children:Object.entries(x98LightGroups).map(([group,keys])=>d.jsx(ProfileX98Action,{
                size:"sm",disabled:busy||!ready,onClick:event=>{
                    const list=event.currentTarget.closest("details");
                    list.open=false;
                    list.querySelector("summary").focus();
                    void paint(groupNames[group],keys);
                },children:groupNames[group]
            },group))})
        ]}),
        d.jsx("p",{role:"status",children:status})
    ]});
}
function openX98KeyTest(){
    if(!isX98ProfileDevice()||!v.getCurrentDevice()?.isOnline)return;
    v.currentHomePageIndex=kt.键盘设置页;
    b.current键盘设置页SubpageIndex=vi.磁轴设置;
    b.current磁轴设置SubpageIndex=v_.模拟测试;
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
    const readOnly=!device.isOnline||device.deviceType.connect!=="usb";
    const layer=device.KB改键设置.当前Fn按键层;
    const configs=device.KB改键设置.所有Fn改键信息.find(item=>item.profile===layer&&item.sonProfile===0)?.configs??[];
    const hasShortcuts=x98FnKeys.every((key,index)=>{
        const config=configs.find(item=>item.original===key&&(item.index??0)===0);
        if(!config)return false;
        try{return Zi.configToMatrix(config).join(",")===[8,0,4,index].join(",")}catch{return false}
    });
    async function apply(mode){
        if(busy||readOnly)return;
        setBusy(true);
        try{
            await requestX98FnPreset(device,mode);
            refresh();
            xe.success(mode==="factory"?(pt?"Funções originais restauradas.":"Original functions restored."):(pt?"Fn + F1–F4 alternam os perfis.":"Fn + F1–F4 switch profiles."),v.toastOptions);
        }catch(error){xe.error(error.message,v.toastOptions)}
        finally{setBusy(false)}
    }
    return d.jsxs("section",{className:"attackshark-fn-presets","aria-label":pt?"Atalhos Fn":"Fn shortcuts",children:[
            d.jsxs("button",{type:"button",role:"switch","aria-checked":hasShortcuts,className:"attackshark-fn-toggle",
                disabled:busy||readOnly||x98FnRequests.has(device),"aria-busy":busy,
                "data-x98-tip":pt?"Liga a troca de perfis ou restaura as funções originais de Fn + F1–F4.":"Switch profiles or restore the original Fn + F1–F4 actions.",
                onClick:()=>apply(hasShortcuts?"factory":"profiles"),children:[
                    d.jsx("span",{className:"attackshark-fn-toggle-track","aria-hidden":true}),
                    d.jsxs("span",{className:"attackshark-fn-toggle-label",children:[
                        pt?"Trocar perfis":"Switch profiles",
                        d.jsx("small",{children:busy?(pt?"Gravando…":"Saving…"):readOnly?(pt?"Conecte por USB":"Connect via USB"):"Fn + F1–F4"})
                    ]})
                ]}),
    ]});
}
const x98NavPaths={
    "键盘设置":"M4 5h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Zm2 4h1m4 0h1m4 0h1M6 13h1m4 0h1m4 0h1M8 16h8",
    "Fn层设置":"M6 20V5h9M6 12h7m3 8v-7m0 3c0-4 5-4 5 0v4",
    "宏编辑":"M13 2 4 14h7l-1 8 10-12h-7l1-8Z",
    "灯光设置":"M9 18h6m-5 4h4m-5-7a6 6 0 1 1 6 0c-.6.4-1 1.1-1 2h-4c0-.9-.4-1.6-1-2Z",
    "本地配置":x98LayersPath,
    "社区共享":"M20 11a7 7 0 0 1-7 7H8l-4 3v-5a7 7 0 0 1 5-12h4a7 7 0 0 1 7 7Z",
    "个人中心":"M16 7a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2",
    "更多":"M9.4 3.5 10 2h4l.6 1.5 2 1.2 1.7-.2 2 3.5-1 1.5v2.6l1 1.6-2 3.5-1.7-.2-2 1.2L14 20h-4l-.6-1.8-2-1.2-1.7.2-2-3.5 1-1.6V9.5L3.7 8l2-3.5 1.7.2zM15 11a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z"
};
function ProfileX98NavItem({text,isCurrent,icon,onClick}){
    const path=x98NavPaths[icon];
    return d.jsxs("button",{type:"button",className:"attackshark-nav-item","data-page":icon,"aria-current":isCurrent?"page":undefined,onClick,children:[
        path?d.jsx("svg",{className:"x98-nav-icon",viewBox:"0 0 24 24","aria-hidden":true,children:d.jsx("path",{d:path})})
            :d.jsx("span",{className:"attackshark-nav-art","aria-hidden":true,children:d.jsx(fJ,{text:"",isCurrent,icon})}),
        d.jsx("span",{className:"attackshark-nav-text",children:v.languageCode==="pt"?({"键盘设置":"Teclado","宏编辑":"Macros","灯光设置":"Iluminação","本地配置":"Perfis","更多":"Configurações"}[icon]??text):text})
    ]});
}
function ProfileX98Assistant(){
    const pt=v.languageCode==="pt";
    const label=pt?"Assistente de IA":"AI assistant";
    return d.jsxs("button",{
        className:"x98-assist",type:"button","aria-label":label,"data-x98-tip":label,
        onClick:()=>document.querySelector("#floatAi > div:last-child")?.click(),
        children:[
            d.jsx(X98Glyph,{path:"M12 2c0 6 4 10 10 10-6 0-10 4-10 10 0-6-4-10-10-10 6 0 10-4 10-10Z",size:15}),
            pt?"IA":"AI"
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
let x98ProfileTarget,x98LocalPageIndex;
function openX98ProfilePage(index){
    if(!Number.isInteger(x98LocalPageIndex)||x98LocalPageIndex<0)return;
    x98ProfileTarget=index;
    v.currentHomePageIndex=x98LocalPageIndex;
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
                cleanup=module.mountProfiles(host.current,x98ProfileTarget);
                x98ProfileTarget=undefined;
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
    let lastMove=performance.now();
    const onMove=()=>{
        const wake=state.mouseIdleDuration>3;
        lastMove=performance.now();
        if(!state.isMouseMoving)state.isMouseMoving=true;
        if(state.mouseIdleDuration)state.mouseIdleDuration=0;
        if(wake&&!document.hidden){
            // Wake idle subscribers once on input, without polling faster in the background.
            const now=performance.now();
            for(const sub of x98UiSubscriptions){
                if(sub.rate<=1){sub.last=now;sub.refresh()}
            }
        }
    };
    const timer=setInterval(()=>{
        const elapsed=performance.now()-lastMove;
        if(elapsed>=250&&state.isMouseMoving)state.isMouseMoving=false;
        const idle=Math.min(4,Math.floor(elapsed/1000));
        if(idle!==state.mouseIdleDuration)state.mouseIdleDuration=idle;
    },250);
    document.addEventListener("mousemove",onMove,{passive:true});
    document.addEventListener("click",onMove,true);
    document.addEventListener("keydown",onMove,true);
    return()=>{
        document.removeEventListener("mousemove",onMove);
        document.removeEventListener("click",onMove,true);
        document.removeEventListener("keydown",onMove,true);
        clearInterval(timer);
    };
}
function decodeProfileX98Record(data){
    const bytes=Buffer.from(data);
    const inflated=Cu(bytes);
    return JSON.parse(Buffer.from(inflated?.length?inflated:bytes).toString());
}
async function publishX98Profile(profile){
    if(!v.currentUser)throw new Error("Entre na sua conta para publicar um perfil.");
    const device=v.getCurrentDevice()?.deviceType;
    if(Number(device?.id)!==2964)throw new Error("Selecione o Attack Shark X98 HE para publicar.");
    const {company,id,displayName,name}=device;
    const {lighting,...configuration}=profile;
    const dimensions=At.idToWidthAndHeight(id);
    const payload=b_.encodeAndCompressConfig({
        ...configuration,deviceType:{company,id,displayName,name},isShared:true
    });
    if(!payload.length)throw new Error("Não foi possível preparar o perfil para publicação.");
    const result=await At.shareBitImage(Sr,profile.name,"Perfil do Attack Shark X98 HE",
        dimensions?.width??0,dimensions?.height??0,w0(Xi.config,v.getCurrentCompany()??""),payload);
    if(result?.errCode!==0){
        const code=Number(result?.response?.data?.code);
        if(code===1)throw new Error("Sua sessão expirou. Entre novamente na sua conta.");
        if(code===2)throw new Error("Essa configuração já foi publicada.");
        throw new Error("A Comunidade não confirmou a publicação. Confira Meus compartilhamentos antes de tentar novamente.");
    }
}
Are({div:document.getElementById("app")});
if(v.languageCode==="pt")document.documentElement.lang="pt-BR";
window.addEventListener("languageChanged",event=>{
    document.documentElement.lang=event.detail==="pt"?"pt-BR":String(event.detail||"en");
});
export{mountX98Picker,X98MacroAction,X98Playback,X98MacroEmpty,X98MacroHint,X98Prefs,X98Account,X98Pager,X98CommunityPageState,watchX98CommunityPage,isX98ProfileDevice,v as perfilState,Hl as perfilStore,Zn as perfilRecords,Ye as perfilPaths,decodeProfileX98Record,openX98KeyTest,publishX98Profile,requestX98Lighting,requestX98Snapshot,requestX98Restore,selectX98Slot,x98KeyLabel,bindX98Backdrop,ProfileX98FnControls,ProfileX98LightHeader,ProfileX98LightTargets,ProfileX98LightingTabs,ProfileX98EffectButton,ProfileX98Action,ProfileX98SaveEffect,x98LightingText,X98Picker};
export{
'@
$bundle = Replace-Once $bundle 'Are({div:document.getElementById("app")});export{' $initialization
$bundle = $bundle.Replace('#74EBD5', '#ffd634').Replace('#74ebd5', '#ffd634')

New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
if (!(Test-Path -LiteralPath $originalIndex)) { Copy-Item -LiteralPath $indexPath -Destination $originalIndex }
if (!(Test-Path -LiteralPath $originalBundle)) { Copy-Item -LiteralPath $bundlePath -Destination $originalBundle }
if (!(Test-Path -LiteralPath $originalFn)) { Copy-Item -LiteralPath $fnPath -Destination $originalFn }
if (!(Test-Path -LiteralPath $originalKeyboard)) { Copy-Item -LiteralPath $keyboardPath -Destination $originalKeyboard }
if (!(Test-Path -LiteralPath $originalLighting)) { Copy-Item -LiteralPath $lightingPath -Destination $originalLighting }
if (!(Test-Path -LiteralPath $originalCommunity)) { Copy-Item -LiteralPath $communityPath -Destination $originalCommunity }
if (!(Test-Path -LiteralPath $originalGeometry)) { Copy-Item -LiteralPath $geometryPath -Destination $originalGeometry }
if (!(Test-Path -LiteralPath $originalKeyboardRt)) { Copy-Item -LiteralPath $keyboardRtPath -Destination $originalKeyboardRt }
Assert-Hash $originalIndex $indexHash
Assert-Hash $originalBundle $bundleHash

foreach ($page in $pages) {
    if (!(Test-Path -LiteralPath $page.Original)) { Copy-Item -LiteralPath $page.Path -Destination $page.Original }
    $page.Before = [IO.File]::ReadAllBytes($page.Path)
}
$previousIndex = [IO.File]::ReadAllBytes($indexPath)
$previousBundle = [IO.File]::ReadAllBytes($bundlePath)
$previousFn = [IO.File]::ReadAllBytes($fnPath)
$previousKeyboard = [IO.File]::ReadAllBytes($keyboardPath)
$previousLighting = [IO.File]::ReadAllBytes($lightingPath)
$previousCommunity = [IO.File]::ReadAllBytes($communityPath)
$previousGeometry = [IO.File]::ReadAllBytes($geometryPath)
$previousKeyboardRt = [IO.File]::ReadAllBytes($keyboardRtPath)
$previousFeature = if (Test-Path -LiteralPath $featurePath) { [IO.File]::ReadAllBytes($featurePath) }
$previousStyle = if (Test-Path -LiteralPath $stylePath) { [IO.File]::ReadAllBytes($stylePath) }
try {
    Copy-Item -LiteralPath $featureSource -Destination $featurePath -Force
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($stylePath)) | Out-Null
    Copy-Item -LiteralPath $styleSource -Destination $stylePath -Force
    [IO.File]::WriteAllText($bundlePath, $bundle, $encoding)
    [IO.File]::WriteAllText($fnPath, $fn, $encoding)
    [IO.File]::WriteAllText($keyboardPath, $keyboardView, $encoding)
    [IO.File]::WriteAllText($lightingPath, $lightingView, $encoding)
    [IO.File]::WriteAllText($communityPath, $communityView, $encoding)
    [IO.File]::WriteAllText($geometryPath, $geometryView, $encoding)
    [IO.File]::WriteAllText($keyboardRtPath, $keyboardRtView, $encoding)
    foreach ($page in $pages) { [IO.File]::WriteAllText($page.Path, $views[$page.Key], $encoding) }
    [IO.File]::WriteAllText($indexPath, $index, $encoding)
} catch {
    foreach ($page in $pages) { [IO.File]::WriteAllBytes($page.Path, $page.Before) }
    [IO.File]::WriteAllBytes($indexPath, $previousIndex)
    [IO.File]::WriteAllBytes($bundlePath, $previousBundle)
    [IO.File]::WriteAllBytes($fnPath, $previousFn)
    [IO.File]::WriteAllBytes($keyboardPath, $previousKeyboard)
    [IO.File]::WriteAllBytes($lightingPath, $previousLighting)
    [IO.File]::WriteAllBytes($communityPath, $previousCommunity)
    [IO.File]::WriteAllBytes($geometryPath, $previousGeometry)
    [IO.File]::WriteAllBytes($keyboardRtPath, $previousKeyboardRt)
    if ($previousFeature) { [IO.File]::WriteAllBytes($featurePath, $previousFeature) }
    elseif (Test-Path -LiteralPath $featurePath) { Remove-Item -LiteralPath $featurePath }
    if ($previousStyle) { [IO.File]::WriteAllBytes($stylePath, $previousStyle) }
    elseif (Test-Path -LiteralPath $stylePath) { Remove-Item -LiteralPath $stylePath }
    throw
}

Write-Output 'Painel Perfis e backup instalado. Abra o Attack Shark Driver novamente.'
