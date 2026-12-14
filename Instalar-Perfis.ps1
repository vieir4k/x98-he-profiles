param(
    [string]$AppRoot = (Join-Path $env:LOCALAPPDATA 'Programs\Attack Shark Driver v4\resources\app'),
    [switch]$Remover
)

$ErrorActionPreference = 'Stop'
$indexPath = Join-Path $AppRoot 'dist\index.html'
$bundlePath = Join-Path $AppRoot 'dist\js\index.b078bf5f.js'
$fnPath = Join-Path $AppRoot 'dist\js\67e4ec02.js'
$keyboardPath = Join-Path $AppRoot 'dist\js\dbafaf46.js'
$featurePath = Join-Path $AppRoot 'dist\js\perfis-x98he.mjs'
$stylePath = Join-Path $AppRoot 'dist\assets\perfis-x98he.css'
$backupPath = Join-Path $AppRoot 'perfil-x98he-original'
$originalIndex = Join-Path $backupPath 'index.html'
$originalBundle = Join-Path $backupPath 'index.b078bf5f.js'
$originalFn = Join-Path $backupPath '67e4ec02.js'
$originalKeyboard = Join-Path $backupPath 'dbafaf46.js'
$indexHash = 'C7F378F64B8476D0B42BC821945F13891C497318FFABD3662DCDEB7DEBE848A1'
$bundleHash = '5A0A28C49E629E8DC6E517C7C99008C88120F5CBBE9676E54074B4EB1CE3C476'
$fnHash = 'E342DEE1ED6552D7E7399BDAC2AC189CB24636F078B79AC39DF6384A9247C853'
$keyboardHash = 'CC411DF13C5F4FCFEBC4859FCC956101F59C80D224FC119DF0CCB276CB03EDDB'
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
$keyboardView = $keyboardView.Replace('#74EBD5', '#ffd634')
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
$bundle = Replace-Once $bundle "font-family: 'var(--font-family-regular)', sans-serif;" 'font-family: var(--font-family-regular), sans-serif;'
$bundle = Replace-Once $bundle 'w:"265px",h:"100%",style:{backgroundColor:"#3E3E34"' 'className:"attackshark-sidebar",w:"265px",h:"100%",style:{backgroundColor:"#202a34"'
$bundle = Replace-Once $bundle 'w:225,style:{backgroundColor:"#464646"' 'className:"attackshark-device-card",w:225,style:{backgroundColor:"#2d3945"'
$bundle = Replace-Once $bundle 'padding:"15px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"206px",flex:"1 1 206px"' 'padding:"14px",borderRadius:"12px",margin:"0 17px 25px 23px",minHeight:"0",flex:"0 0 auto"'
$bundle = Replace-Once $bundle 'd.jsx(_O,{children:d.jsx(te,{type:"设备型号",text:v.getCurrentDevice().deviceType.displayName??""})})' 'd.jsx(ProfileX98Device,{device:v.getCurrentDevice()})'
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
$bundle = Replace-Once $bundle 'const i=await this.dev.getCurrentProfile()??0;this.dj.KB改键设置.当前按键层=i,this.prev按键层索引=i,await this.___获取所有按键信息(i)' 'const i=await this.dev.getCurrentProfile();if(!Number.isInteger(i))return;this.dj.KB改键设置.当前按键层=i;this.prev按键层索引=i;notifyX98Profile(this.dj,i);await this.___获取所有按键信息(i)'
$bundle = Replace-Once $bundle 'this.dj.按键层切换事件="ing_调用中",await Me.stopLight(this.dj.deviceType),await this.dev.setCurrentProfile(t)&&(await this.___获取所有按键信息(t),this.prev按键层索引=t),await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.按键层切换事件="none_调用结束"' 'this.dj.按键层切换事件="ing_调用中";try{await Me.stopLight(this.dj.deviceType);if(await this.dev.setCurrentProfile(t)){this.prev按键层索引=t;await this.___获取所有按键信息(t);notifyX98Profile(this.dj,t)}else if(this.dj.KB改键设置.当前按键层===t){this.dj.KB改键设置.当前按键层=this.prev按键层索引}}catch(error){console.warn("Falha ao atualizar o perfil do teclado.",error);if(this.dj.KB改键设置.当前按键层===t)this.dj.KB改键设置.当前按键层=this.prev按键层索引}finally{try{await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType)}finally{this.dj.按键层切换事件="none_调用结束"}}'
$bundle = Replace-Once $bundle 'checkLightChange=async()=>{const t=this.dj.light.data[this.dj.light.lightType]' 'checkLightChange=async()=>{if(await processX98Lighting(this))return;const t=this.dj.light.data[this.dj.light.lightType]'
$bundle = Replace-Once $bundle 'children:d.jsx(yJ,{})}),enabled:!v.isNoLocalConfig()&&v.isShowSharingPage' 'children:d.jsx(ProfileX98Page,{})}),enabled:isX98ProfileDevice()||!v.isNoLocalConfig()&&v.isShowSharingPage'
$bundle = Replace-Once $bundle 'e.writeConfig=async t=>{const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:' 'e.writeConfig=async(t,l)=>{if(!l){const i=await Zn.getAllItems(Ye.DBPATH.CONFIG_NEW,Ye.DBPATH.CONFIG_NEW_BUFFER);if(i.length===0)return{errCode:1,errMsg:'
$bundle = Replace-Once $bundle 'const o=Buffer.from(a).toString(),l=JSON.parse(o);if(!l)return{errCode:4' 'const o=Buffer.from(a).toString();l=JSON.parse(o)}if(!l)return{errCode:4'
$bundle = Replace-Once $bundle 'onSave:w=>{v.showSaveToMyWorkDialog=!0,v.layerToShare=w}' 'onSave:w=>{if(isX98ProfileDevice())return openX98ProfilePage(w);v.showSaveToMyWorkDialog=!0,v.layerToShare=w}'
$bundle = Replace-Once $bundle 'Y=h.useMemo(()=>A.map(U=>U.page),[A])' 'Y=h.useMemo(()=>{x98LocalPageIndex=A.findIndex(U=>U.icon==="本地配置");return A.map(U=>U.page)},[A])'
$bundle = Replace-Once $bundle 'd.jsx(fJ,{text:U.text??"",isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:' 'd.jsx(ProfileX98NavItem,{text:profileX98NavLabel(U),isCurrent:v.currentHomePageIndex===Z,icon:U.icon,onClick:'
$bundle = Replace-Once $bundle 'U.enabled&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0)' 'U.enabled&&v.currentHomePageIndex!==Z&&(v.currentHomePageIndex=Z,v.current键盘设置页SubpageIndex=0,v.current磁轴设置SubpageIndex=0)'
$bundle = Replace-Once $bundle 'SJ=()=>{ze();' 'SJ=()=>{ze(false,12);'
$bundle = Replace-Once $bundle 'ze=(e=!1)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(60),o=h.useRef(!0)' 'ze=(e=!1,maxRate=60)=>{const[,t]=h.useState(0),i=h.useRef(),r=h.useRef(0),[n,a]=h.useState(maxRate),o=h.useRef(!0)'
$bundle = Replace-Once $bundle 'h.useEffect(()=>{let U=null;const Z=()=>{v.isMouseMoving||(v.isMouseMoving=!0),v.mouseIdleDuration=0,U&&(clearInterval(U),U=null),v.isMouseMoving=!1,U=setInterval(()=>{v.mouseIdleDuration+=1},1e3)};return document.addEventListener("mousemove",Z),()=>{document.removeEventListener("mousemove",Z),U&&clearInterval(U)}},[])' 'h.useEffect(()=>trackX98PointerActivity(v),[])'
$bundle = Replace-Once $bundle 'Cx=e=>{const[t,i]=h.useState(e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{FQ(e).then(i)},[]),t}' 'Cx=e=>{const[t,i]=h.useState(e!==Fm.Calibration?()=>We.createElement(Dc):null);return h.useEffect(()=>{let active=true;FQ(e).then(page=>{if(active)i(page)});return()=>{active=false}},[e]),t}'
$bundle = Replace-Once $bundle 'await this.___checkFn层索引变化(),this.dj.按键修改动作===void 0' 'await this.___checkFn层索引变化(),await processX98FnPreset(this),await processX98Restore(this),this.dj.按键修改动作===void 0'
$bundle = Replace-Once $bundle 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()' 'await Me.startLight(this.dj.light.lightType,0,this.dj.deviceType),this.dj.读取设备状态事件="none_调用结束",this.dj.恢复默认状态事件==="ing_调用中"&&Number(this.dj.deviceType.id)===2964&&window.dispatchEvent(new Event("attackshark-x98he-reset")),this.dj.恢复默认状态事件="none_调用结束"}}resetPrevState()'
$bundle = Replace-Once $bundle 'o.current&&(e?a(60):s?a(1):v.isMouseMoving?a(60):v.mouseIdleDuration>3?a(1):a(60))' 'o.current&&(e?a(60):s?a(1):v.mouseIdleDuration>3&&!v.isMouseMoving?a(1):a(30))'
$bundle = Replace-Once $bundle 'h.useEffect(()=>{const l=1e3/n,s=u=>{if(o.current)try{r.current||(r.current=u),u-r.current>=l&&o.current&&(t(y=>(y+1)%1e5),r.current=u),o.current&&(i.current=requestAnimationFrame(s))}catch{i.current&&(cancelAnimationFrame(i.current),i.current=void 0)}};return i.current=requestAnimationFrame(s),()=>{i.current&&(cancelAnimationFrame(i.current),i.current=void 0)}},[n,o.current])' @'
h.useEffect(()=>{
    const tick=()=>{if(o.current&&!document.hidden)t(value=>(value+1)%1e5)};
    if(n===1||maxRate<60){
        const timer=setInterval(tick,1000/Math.min(n,maxRate));
        return()=>clearInterval(timer);
    }
    const frame=now=>{
        if(!o.current)return;
        const rate=v.currentHomePageIndex===kt.灯光设置页?Math.min(n,12):n;
        if(now-r.current>=1000/rate-1){tick();r.current=now}
        i.current=requestAnimationFrame(frame);
    };
    i.current=requestAnimationFrame(frame);
    return()=>{cancelAnimationFrame(i.current);i.current=void 0};
},[n,maxRate])
'@
$bundle = Replace-Once $bundle 'd.jsx(R,{type:"左右",style:{padding:"0 20px"},children:d.jsx(te,{type:"正文内容",text:v.currentUser?.name??""})})' 'd.jsx(ProfileX98AccountLink,{pages:A})'
$bundle = Replace-Once $bundle 'case"pt":return"Português"' 'case"pt":return"Português (Brasil)"'
$bundle = Replace-Once $bundle 'd.jsx(dO,{text:ti(v.languageCode),isCurrent:i' 'd.jsx(dO,{text:v.languageCode==="pt"?"Português":ti(v.languageCode),isCurrent:i'
$bundle = Replace-Once $bundle 'p&&v)try{const k=localStorage.getItem("currentLanguage")' 'p&&v)try{addProfileX98Locale();const k=localStorage.getItem("currentLanguage")'
$bundle = Replace-Once $bundle 'E=s.existsSync(S)&&k?k:Vd(p)' 'E=v.languageOptions.some(option=>option.languageCode===k)?k:Vd(p)'
$bundle = Replace-Once $bundle 'onSelect:U=>{v.languageCode=U,r(!1)}' 'onSelect:U=>{v.languageCode=U,document.documentElement.lang=U==="pt"?"pt-BR":U,r(!1)}'
$bundle = Replace-Once $bundle 'return Tl.set(e,i),i}catch{const i=Tl.get("cn")' 'return e==="pt"&&Object.assign(i,{"磁轴设置":"Switches magnéticos","按键已修改":"Tecla modificada","按键已禁用":"Tecla desativada","轴体类型":"Tipo de switch","恢复按键":"Restaurar tecla","行程校准":"Calibrar curso","社区分享":"Comunidade","宏设置":"Macros","Fn层设置":"Camada Fn","读取设备配置":"Ler do teclado","行程设置":"Curso das teclas","轴体设置":"Tipo de switch","模拟测试":"Simulação"}),Tl.set(e,i),i}catch{const i=Tl.get("cn")'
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

$bundle = Replace-Once $bundle 'onClick:E,children:d.jsx("span",{children:C})' 'onClick:E,title:C,className:e==="keyboardSettings"&&isX98ProfileDevice()?"attackshark-slot-trigger":undefined,children:d.jsx("span",{style:{maxWidth:"100%",overflow:"hidden",textOverflow:"ellipsis",whiteSpace:"nowrap"},children:C})'
$bundle = Replace-Once $bundle 'style:{flex:1,textAlign:"center"},children:j' 'title:j,style:{flex:1,minWidth:0,paddingRight:"14px",textAlign:"center",overflow:"hidden",textOverflow:"ellipsis",whiteSpace:"nowrap"},children:j'
$bundle = Replace-Once $bundle 'className:"dropdown-menu",style:{width:"130px"' 'className:e==="keyboardSettings"&&isX98ProfileDevice()?"dropdown-menu attackshark-slot-dropdown":"dropdown-menu",style:{width:"130px"'

$initialization = @'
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
function requestX98Restore(device,index,profile){
    if(device.deviceType.connect!=="usb"||!device.isOnline)return Promise.reject(new Error("Conecte o X98 HE por USB para restaurar."));
    if(x98RestoreRequests.has(device))return Promise.reject(new Error("Aguarde a restauração em andamento."));
    return new Promise((resolve,reject)=>{
        const request={index,profile,resolve,reject,started:false};
        request.timeout=setTimeout(()=>{
            if(!request.started)x98RestoreRequests.delete(device);
            reject(new Error("O teclado não confirmou a restauração a tempo."));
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
        if(v.getCurrentDevice()!==device||!device.isOnline||device.KB改键设置.当前按键层!==index){
            throw new Error("O teclado ou o slot mudou durante a restauração.");
        }
    };
    try{
        checkSlot();
        if(await dev.getCurrentProfile()!==index)throw new Error("O teclado não confirmou o slot selecionado.");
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
            const saved=new Map(profile.magnetismModes.map(mode=>[mode.original+":"+mode.index,mode]));
            const current=await dev.getMultiMagnetismInfo();
            if(!Array.isArray(current)||!current.length)throw new Error("Não foi possível ler os ajustes magnéticos do teclado.");
            const available=new Set(current.map(mode=>mode.original+":"+mode.index));
            if([...saved.keys()].some(key=>!available.has(key)))throw new Error("O mapa magnético do backup não corresponde ao teclado conectado.");
            modes=current.map(mode=>saved.get(mode.original+":"+mode.index)??mode);
        }
        for(const layer of layers){
            checkSlot();
            if(!await dev.setKeyConfig(layer.configs,index,layer.sonProfile)){
                throw new Error("O teclado recusou a gravação de uma camada de teclas.");
            }
        }
        if(typeof dev._getKeyMatrix==="function"&&typeof dev._configsToMatrix==="function"){
            const expected=await dev._configsToMatrix(layers[0].configs);
            const actual=await dev._getKeyMatrix(index,0);
            if(!expected?.length||!actual||expected.some((value,i)=>value!==actual[i])){
                throw new Error("A leitura dos mapeamentos não corresponde ao backup.");
            }
        }
        if(modes){
            checkSlot();
            if("上一笔的磁轴数据" in dev)dev.上一笔的磁轴数据={};
            if(!await dev.setMultiMagnetismInfo(modes))throw new Error("O teclado recusou os ajustes magnéticos.");
            const actual=new Map((await dev.getMultiMagnetismInfo()??[]).map(mode=>[mode.original+":"+mode.index,mode]));
            for(const saved of profile.magnetismModes){
                const got=actual.get(saved.original+":"+saved.index);
                const values=["travel","liftTravel","deadZoneTravel","firePressTravel","fireLiftTravel"];
                if(!got||got.option!==saved.option||
                    (typeof saved.fire==="boolean"&&Boolean(got.fire)!==saved.fire)||
                    values.some(field=>typeof saved[field]==="number"&&typeof got[field]==="number"&&Math.abs(got[field]-saved[field])>.011)){
                    throw new Error("A leitura do teclado divergiu do backup magnético.");
                }
            }
        }
        checkSlot();
        if(profile.reportRate&&device.其他设置.reportRate!==profile.reportRate){
            device.其他设置.reportRate=profile.reportRate;
        }
        driver.___存储按键信息(layers,modes?[{profile:index,modes}]:[],[]);
        await driver.___获取所有按键信息(index);
        request.resolve();
    }catch(error){request.reject(error)}
    finally{
        clearTimeout(request.timeout);
        x98RestoreRequests.delete(device);
    }
}
function requestX98Lighting(device,index,lighting){
    if(Number(device?.deviceType?.id)!==2964||device.deviceType.connect!=="usb"||!device.isOnline){
        return Promise.reject(new Error("Conecte o X98 HE por USB para acessar a iluminação."));
    }
    if(x98LightingRequests.has(device))return Promise.reject(new Error("O driver ainda está processando a iluminação."));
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
        d.jsx("span",{children:device.deviceType.connect?`${pt?"Conexão":"Connection"} · ${transport}`:null}),
        d.jsx("span",{className:"attackshark-device-active",title:name(index),children:`${pt?"Ativo":"Active"}: ${name(index)}`}),
        H_.createPortal(d.jsx("span",{role:"status",className:"attackshark-profile-notice",hidden:notice===null,children:notice===null?"":`${name(notice)} ${pt?"ativado":"active"}`}),document.body)
    ]});
}
function isX98ProfileDevice(){
    return Number(v.getCurrentDevice()?.deviceType?.id)===2964;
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
function requestX98FnPreset(device,mode){
    if(device.deviceType.connect!=="usb"||!device.isOnline)return Promise.reject(new Error("Conecte o teclado por USB."));
    if(x98FnRequests.has(device))return Promise.reject(new Error("Já há uma atualização Fn em andamento."));
    return new Promise((resolve,reject)=>{
        const request={mode,resolve,reject,started:false};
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
    const request=x98FnRequests.get(dj);
    if(!request||request.started||dj.按键修改动作)return;
    request.started=true;
    const dev=driver.dev;
    const layer=dj.KB改键设置.当前Fn按键层;
    const system=dj.KB改键设置.当前Fn系统;
    const matches=()=>dj.isOnline&&v.getCurrentDevice()===dj&&dj.KB改键设置.当前Fn按键层===layer&&dj.KB改键设置.当前Fn系统===system;
    const same=(a,b)=>a.length===4&&a.every((byte,i)=>byte===b[i]);
    const write=(key,value)=>dev.setFnKeyConfigSimple({type:"ConfigUnknown",original:key,index:0,value},layer,system);
    const attempted=[];
    try{
        if(!matches()||typeof dev.findIndexInDefaultMatrix!=="function")throw new Error("A camada Fn do teclado não está disponível.");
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
        const updated={profile:layer,sonProfile:0,isFn:true,fnSys:system,configs:[
            ...configs.filter(item=>item.index!==0||!x98FnKeys.includes(item.original)),
            ...entries.map(({key,after})=>Zi.changeArrToConfig(after,key,0))
        ]};
        driver.___存储按键信息([],[],[updated]);
        if(matches())setup.所有Fn改键信息=setup.所有Fn改键信息.filter(item=>item.profile!==layer||item.sonProfile!==0).concat(updated);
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
    }
}
function ProfileX98FnControls(){
    ze();
    const [mode,setMode]=h.useState(null);
    const [busy,setBusy]=h.useState(false);
    const [message,setMessage]=h.useState("");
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
    async function apply(){
        setBusy(true);
        setMessage("");
        try{
            await requestX98FnPreset(device,mode);
            setMessage(mode==="factory"?(pt?"Funções de fábrica restauradas em Fn + F1–F4.":"Factory functions restored for Fn + F1–F4."):(pt?"Atalhos gravados. Use Fn + F1–F4 para selecionar os perfis 1–4.":"Shortcuts saved. Use Fn + F1–F4 to select profiles 1–4."));
        }catch(error){setMessage(error.message)}
        finally{setMode(null);setBusy(false)}
    }
    return d.jsxs("section",{className:"attackshark-fn-presets","aria-label":pt?"Atalhos Fn":"Fn shortcuts",children:[
            d.jsxs("button",{type:"button",role:"switch","aria-checked":hasShortcuts,className:"attackshark-fn-toggle",
                disabled:busy||readOnly,onClick:()=>{setMessage("");setMode(hasShortcuts?"factory":"profiles")},children:[
                    d.jsx("span",{className:"attackshark-fn-toggle-track","aria-hidden":true}),
                    d.jsxs("span",{className:"attackshark-fn-toggle-label",children:[
                        pt?"Trocar perfis":"Switch profiles",
                        d.jsx("small",{children:readOnly?(pt?"Conecte por USB":"Connect via USB"):"Fn + F1–F4"})
                    ]})
                ]}),
            mode&&d.jsxs("div",{className:"attackshark-fn-confirm",children:[
                d.jsx("p",{children:mode==="factory"?(pt?"Restaurar as funções de fábrica de Fn + F1–F4?":"Restore the factory functions for Fn + F1–F4?"):(pt?"Substituir Fn + F1–F4 pelos atalhos dos perfis 1–4?":"Assign Fn + F1–F4 to profiles 1–4?")}),
                d.jsx("button",{type:"button",disabled:busy,onClick:()=>setMode(null),children:pt?"Cancelar":"Cancel"}),
                d.jsx("button",{type:"button",disabled:busy||readOnly,onClick:apply,children:busy?(pt?"Gravando…":"Writing…"):(pt?"Confirmar":"Confirm")})
            ]}),
            d.jsx("p",{role:"status",hidden:!message,children:message})
    ]});
}
function ProfileX98NavItem({text,isCurrent,icon,onClick}){
    return d.jsxs("button",{type:"button",className:"attackshark-nav-item","aria-current":isCurrent?"page":undefined,onClick,children:[
        d.jsx("span",{className:"attackshark-nav-art","aria-hidden":true,children:d.jsx(fJ,{text:"",isCurrent,icon})}),
        d.jsx("span",{className:"attackshark-nav-text",children:text})
    ]});
}
function ProfileX98AccountLink({pages}){
    const name=v.currentUser?.name??"";
    const index=pages.findIndex(page=>page.icon==="个人中心"&&page.enabled);
    if(!name||!isX98ProfileDevice()||index<0)return d.jsx(te,{type:"正文内容",text:name});
    return d.jsx("button",{type:"button",className:"attackshark-account-link",title:v.languageCode==="pt"?"Minha conta":"My account",onClick:()=>{
        if(v.宏编辑.isRecord!=="stop")return;
        v.currentHomePageIndex=index;
    },children:name});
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
Are({div:document.getElementById("app")});
if(v.languageCode==="pt")document.documentElement.lang="pt-BR";
window.addEventListener("languageChanged",event=>{
    document.documentElement.lang=event.detail==="pt"?"pt-BR":String(event.detail||"en");
});
function trackX98PointerActivity(state){
    let lastMove=performance.now();
    const onMove=()=>{
        lastMove=performance.now();
        if(!state.isMouseMoving)state.isMouseMoving=true;
        if(state.mouseIdleDuration)state.mouseIdleDuration=0;
    };
    const timer=setInterval(()=>{
        const elapsed=performance.now()-lastMove;
        if(elapsed>=250&&state.isMouseMoving)state.isMouseMoving=false;
        const idle=Math.min(4,Math.floor(elapsed/1000));
        if(idle!==state.mouseIdleDuration)state.mouseIdleDuration=idle;
    },250);
    document.addEventListener("mousemove",onMove,{passive:true});
    return()=>{
        document.removeEventListener("mousemove",onMove);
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
        throw new Error("A Comunidade não confirmou a publicação. Confira Minhas ações antes de tentar novamente.");
    }
}
export{v as perfilState,Hl as perfilStore,Zn as perfilRecords,Ye as perfilPaths,decodeProfileX98Record,publishX98Profile,requestX98Lighting,requestX98Restore,selectX98Slot,ProfileX98FnControls};
export{
'@
$bundle = Replace-Once $bundle 'Are({div:document.getElementById("app")});export{' $initialization
$bundle = $bundle.Replace('#74EBD5', '#ffd634').Replace('#74ebd5', '#ffd634')

New-Item -ItemType Directory -Path $backupPath -Force | Out-Null
if (!(Test-Path -LiteralPath $originalIndex)) { Copy-Item -LiteralPath $indexPath -Destination $originalIndex }
if (!(Test-Path -LiteralPath $originalBundle)) { Copy-Item -LiteralPath $bundlePath -Destination $originalBundle }
if (!(Test-Path -LiteralPath $originalFn)) { Copy-Item -LiteralPath $fnPath -Destination $originalFn }
if (!(Test-Path -LiteralPath $originalKeyboard)) { Copy-Item -LiteralPath $keyboardPath -Destination $originalKeyboard }
Assert-Hash $originalIndex $indexHash
Assert-Hash $originalBundle $bundleHash

$previousIndex = [IO.File]::ReadAllBytes($indexPath)
$previousBundle = [IO.File]::ReadAllBytes($bundlePath)
$previousFn = [IO.File]::ReadAllBytes($fnPath)
$previousKeyboard = [IO.File]::ReadAllBytes($keyboardPath)
$previousFeature = if (Test-Path -LiteralPath $featurePath) { [IO.File]::ReadAllBytes($featurePath) }
$previousStyle = if (Test-Path -LiteralPath $stylePath) { [IO.File]::ReadAllBytes($stylePath) }
try {
    Copy-Item -LiteralPath $featureSource -Destination $featurePath -Force
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($stylePath)) | Out-Null
    Copy-Item -LiteralPath $styleSource -Destination $stylePath -Force
    [IO.File]::WriteAllText($bundlePath, $bundle, $encoding)
    [IO.File]::WriteAllText($fnPath, $fn, $encoding)
    [IO.File]::WriteAllText($keyboardPath, $keyboardView, $encoding)
    [IO.File]::WriteAllText($indexPath, $index, $encoding)
} catch {
    [IO.File]::WriteAllBytes($indexPath, $previousIndex)
    [IO.File]::WriteAllBytes($bundlePath, $previousBundle)
    [IO.File]::WriteAllBytes($fnPath, $previousFn)
    [IO.File]::WriteAllBytes($keyboardPath, $previousKeyboard)
    if ($previousFeature) { [IO.File]::WriteAllBytes($featurePath, $previousFeature) }
    elseif (Test-Path -LiteralPath $featurePath) { Remove-Item -LiteralPath $featurePath }
    if ($previousStyle) { [IO.File]::WriteAllBytes($stylePath, $previousStyle) }
    elseif (Test-Path -LiteralPath $stylePath) { Remove-Item -LiteralPath $stylePath }
    throw
}

Write-Output 'Painel Perfis e backup instalado. Abra o Attack Shark Driver novamente.'
