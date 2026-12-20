"use strict";

const fs = require("node:fs");
const path = require("node:path");

const sizes = [[1920,1080],[1600,900],[1366,768],[900,650]];
const screens = [
    ["H00","x98-home",".x98-home"],
    ["S01","键盘设置",'.x98-keyboard-workspace[data-keyboard-tab="0"]',".x98-keyboard-tabs","Mapeamento"],
    ["S02","键盘设置",".x98-actuation-editor",".x98-keyboard-tabs","Acionamento"],
    ["S03","键盘设置",".x98-advanced-content",".x98-keyboard-tabs","Teclas avançadas","DKS","W"],
    ["S03A","键盘设置",".x98-snap-editor",".x98-keyboard-tabs","Teclas avançadas","Snap Key"],
    ["S03B","键盘设置",".x98-advanced-editor",".x98-keyboard-tabs","Teclas avançadas","Mod Tap","W"],
    ["S03C","键盘设置",".x98-advanced-editor",".x98-keyboard-tabs","Teclas avançadas","Alternância","W"],
    ["S04","键盘设置",".x98-fn-page",".x98-keyboard-tabs","Camada Fn"],
    ["S05","宏编辑",".x98-macro-page"],
    ["S06","灯光设置",".x98-effect-workbench",".x98-light-page","Efeitos"],
    ["S07","灯光设置",".x98-rgb-editor",".x98-light-page","Estúdio RGB"],
    ["S07A","灯光设置",".x98-zone-studio[open]",".x98-light-page","Estúdio RGB","Zonas e preenchimentos"],
    ["S08","灯光设置",".x98-light-page [role=tabpanel]",".x98-light-page","Meus trabalhos"],
    ["S09","本地配置",".x98-profile-bank"],
    ["S10","更多","#x98-device-updates"],
    ["S11","x98-usb",".x98-usb-workspace"],
    ["S12","x98-test",'.x98-live-test[data-test-section="keys"]'],
    ["S13","x98-calibration",'.x98-live-test[data-test-section="calibration"]'],
    ["S14","社区共享",".x98-community-workspace"],
    ["S15","account",".x98-account-page"],
    ["S15A","account",".x98-sign-dialog[open]",".x98-workspace","Entrar"],
    ["S17","x98-settings",".x98-window-preferences"],
    ["S00","welcome",".x98-welcome"],
];

module.exports = async (win, root, log) => {
    const js = (fn,...args) => win.webContents.executeJavaScript("(" + fn.toString() + ")(..." + JSON.stringify(args) + ")");
    const interactionsOnly=process.argv.includes("--x98-audit-interactions");
    const report=interactionsOnly?JSON.parse(fs.readFileSync(path.join(root,"auditoria-interface.json"),"utf8")):
        {transport:"snapshot-only",layouts:[],interactions:{}};
    const flush = () => log("auditoria-interface.json",report);
    const save = name => new Promise((resolve,reject) => {
        const timer=setTimeout(()=>reject(new Error("Sem captura: "+name)),4500);
        win.webContents.once("paint",(_event,_point,image)=>{
            clearTimeout(timer);
            fs.writeFileSync(path.join(root,name+".png"),image.toPNG());
            resolve();
        });
        win.webContents.invalidate();
    });
    win.webContents.startPainting();
    const startup = await js(async () => {
        const proof = window.x98Preview;
        if(proof?.transport!=="snapshot-only"||proof.source!=="synthetic"||!navigator.hid?.x98Blocked||window.require)
            throw new Error("Auditoria exige Electron com fixture protegida.");
        const {perfilState: state} = await import("./js/index.b078bf5f.js");
        const device = state.getCurrentDevice();
        state.isLoading=state.isInitializingDevice=false;
        device.读取设备状态事件=device.恢复默认状态事件="none_调用结束";
        window.auditState=state;
        window.auditVisible=el=>Boolean(el?.getClientRects().length&&getComputedStyle(el).visibility==="visible");
        window.auditWait=async (read,label)=>{
            for(let i=0;i<120;i++){
                const value=read();
                if(value)return value;
                await new Promise(resolve=>setTimeout(resolve,25));
            }
            throw Error("Ausente: "+label+" | "+document.body.innerText.slice(-450));
        };
        window.auditQuery=selector=>auditWait(()=>[...document.querySelectorAll(selector)].find(auditVisible),selector);
        window.auditNav=id=>auditQuery(id==="account"?".x98-sidebar-account":'.x98-device-nav [data-page="'+id+'"]');
        window.auditText=(place,label)=>auditWait(()=>[...place.querySelectorAll("button,summary,[role=tab]")].find(el=>
            auditVisible(el)&&el.textContent.trim()===label),label);
        await auditWait(()=>!document.querySelector(".x98-load-cover"),"inicialização");
        return {keys:proof.result.heKeys,slots:proof.result.profiles.length};
    });
    report.startup=startup;
    for(const [width,height] of interactionsOnly?[]:sizes){
        win.setContentSize(width,height);
        await js((w,h)=>auditWait(()=>innerWidth===w&&innerHeight===h,"redimensionamento"),width,height);
        for(const [id,route,selector,controlScope,control,second,key] of screens){
            const row={id,width,height};
            try {
                Object.assign(row,await js(async (route,selector,controlScope,control,second,key)=>{
                    for(const dialog of document.querySelectorAll("dialog[open]")){
                        if(dialog.classList.contains("x98-sign-dialog")){
                            dialog.dispatchEvent(new Event("cancel",{cancelable:true}));
                            await auditWait(()=>!dialog.isConnected,"fechamento da autenticação");
                        }else dialog.close();
                    }
                    if(auditState.isShowWelcomePage){
                        (await auditQuery(".x98-welcome-device-button")).click();
                        await auditQuery(".x98-device-nav");
                    }
                    const started=performance.now();
                    if(route==="welcome") (await auditQuery(".x98-header-device")).click();
                    else{
                        if(["x98-usb","x98-test","x98-calibration"].includes(route)&&!document.querySelector('[data-page="'+route+'"]'))
                            (await auditNav("更多")).click();
                        (await auditNav(route)).click();
                    }
                    if(control)(await auditText(await auditQuery(controlScope),control)).click();
                    if(second)(await auditText(document,second)).click();
                    if(key){
                        const cap=await auditQuery('.x98-keyboard-visual g[id="#Key'+key+'"]');
                        cap.dispatchEvent(new KeyboardEvent("keydown",{key:"Enter",bubbles:true}));
                    }
                    const view=await auditQuery(selector);
                    const openMs=Math.round(performance.now()-started);
                    await new Promise(resolve=>setTimeout(resolve,275));
                    const geometry=view.getBoundingClientRect();
                    const main=view.closest("main, .x98-stage, .x98-welcome");
                    const nameOf=el=>el.getAttribute("aria-label")||el.labels?.[0]?.textContent?.trim()||
                        el.getAttribute("aria-labelledby")||el.textContent.trim()||el.getAttribute("title");
                    const controls=[...view.querySelectorAll('button,input:not([type=hidden]),select,textarea,[role=tab]')].filter(auditVisible);
                    const toolbar=document.querySelector(".x98-header-tools");
                    const nav=document.querySelector(".x98-device-nav");
                    const outOfViewport=controls.filter(el=>{
                        const r=el.getBoundingClientRect();
                        return r.right>innerWidth+2 || r.left < -2;
                    });
                    const overflowing=[...view.querySelectorAll("button,section,header,[role=tabpanel]")].filter(el=>
                        auditVisible(el)&&el.clientWidth>0&&el.scrollWidth-el.clientWidth>3).slice(0,10);
                    const bestEffortNames=controls.filter(el=>!nameOf(el)).map(el=>el.tagName+"."+el.className).slice(0,12);
                    const navMarks=nav?[...nav.querySelectorAll("[aria-current=page]")].length:0;
                    const combination=[...view.querySelectorAll(".x98-mapping-categories button")].find(el=>el.textContent.trim()==="Combinação");
                    const range=document.createRange();
                    if(combination)range.selectNodeContents(combination);
                    const combinationLines=combination?new Set([...range.getClientRects()].map(rect=>Math.round(rect.top))).size:null;
                    const keyboard=main?.querySelector(".x98-keyboard-visual svg.x98-board");
                    const keyboardTabs=main?.querySelector(".x98-keyboard-tabs");
                    const bounds=element=>{
                        const {x,y,width,height}=element.getBoundingClientRect();
                        return [x,y,width,height].map(Math.round);
                    };
                    return {title:main?.querySelector("h1")?.textContent||view.querySelector("h2")?.textContent||null,
                        width:innerWidth,height:innerHeight,openMs,buttons:controls.length, unnamed:bestEffortNames,
                        navMarks,combinationLines,boardCount:view.querySelectorAll(".x98-board").length,
                        headerDevice:toolbar?auditVisible(toolbar.querySelector(".x98-header-device")):null,
                        rightOverflow:Math.max(0,Math.round(geometry.right-innerWidth)),
                        bottomOverflow:Math.max(0,Math.round(geometry.bottom-innerHeight)),
                        controlOverflow:outOfViewport.map(el=>nameOf(el)).slice(0,12),
                        contentOverflow:overflowing.map(el=>[nameOf(el)?.slice(0,50)||el.className,el.scrollWidth-el.clientWidth]),
                        keyboardBounds:keyboard&&bounds(keyboard),
                        keyboardTabBounds:keyboardTabs&&[bounds(keyboardTabs),...[...keyboardTabs.children].map(bounds)],
                    };
                },route,selector,controlScope,control,second,key));
                row.capture=id+"-"+width+".png";
                await save(id+"-"+width);
            }catch(error){ row.error=String(error); }
            report.layouts.push(row);
            flush();
        }
    }
    const check = async (name,run) => {
        report.interactions[name]=await js(run).catch(error=>({error:String(error)}));
        flush();
    };
    await check("profileConfirmation",async()=>{
        if(auditState.isShowWelcomePage)(await auditQuery(".x98-welcome-device-button")).click();
        const device=auditState.getCurrentDevice(),original=device.KB改键设置.当前按键层;
        const selector=".x98-header-tools .x98-current";
        const originalLabel=(await auditQuery(selector)).getAttribute("aria-label");
        try{
            device.KB改键设置.当前按键层=(original+1)%4;
            window.dispatchEvent(new Event("x98-rules"));
            const pending=await auditWait(()=>document.querySelector(selector)?.getAttribute("aria-label")!==originalLabel&&document.querySelector(selector),"mudança na apresentação do slot");
            return {originalLabel,pendingLabel:pending.getAttribute("aria-label"),disabled:pending.disabled,
                requiresConfirmation:pending.disabled&&pending.textContent.includes("Aguardando perfil")};
        }finally{
            device.KB改键设置.当前按键层=original;
            window.dispatchEvent(new Event("x98-rules"));
        }
    });
    await check("lightingKeyboard",async()=>{
        (await auditNav("灯光设置")).click();
        const tabs=await auditQuery(".x98-light-page [role=tablist]");
        const selected=tabs.querySelector("[aria-selected=true]");
        selected.focus();
        selected.dispatchEvent(new KeyboardEvent("keydown",{key:"ArrowRight",bubbles:true}));
        await auditWait(()=>document.activeElement!==selected,"foco na aba seguinte");
        const next=document.activeElement;
        await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
        const result={manual:selected.getAttribute("aria-selected")==="true",roving:next.tabIndex===0&&selected.tabIndex===-1,
            focusedIndex:next.tabIndex,selectedIndex:selected.tabIndex,focusedLabel:next.textContent.trim()};
        next.click();
        await auditWait(()=>next.getAttribute("aria-selected")==="true","ativação da aba");
        result.selected=next.textContent.trim();
        return result;
    });
    await check("actuationDraft",async()=>{
        (await auditNav("键盘设置")).click();
        const area=await auditQuery(".x98-keyboard-tabs");
        (await auditText(area,"Acionamento")).click();
        const key=await auditQuery('.x98-keyboard-visual g[id="#KeyW"]');
        key.dispatchEvent(new KeyboardEvent("keydown",{key:"Enter",bubbles:true}));
        const field=await auditQuery(".x98-actuation-field input[type=range]:enabled");
        const before=Number(field.value);
        const step=await auditQuery(".x98-actuation-field .x98-actuation-step:last-child:enabled");
        step.click();
        const review=await auditQuery(".x98-actuation-review");
        const applied=(await auditText(review,"Aplicar ajustes")).disabled;
        const after=Number(field.value);
        (await auditText(review,"Descartar ajustes")).click();
        await auditWait(()=>!document.querySelector(".x98-actuation-review"),"descarte do rascunho");
        return {before,after,writeBlocked:applied,restored:Number(field.value)===before};
    });
    await check("mappingCancel",async()=>{
        (await auditNav("键盘设置")).click();
        (await auditText(await auditQuery(".x98-keyboard-tabs"),"Mapeamento")).click();
        const page=await auditQuery('.x98-keyboard-workspace[data-keyboard-tab="0"]');
        (await auditText(page,"Individual")).click();
        const key=await auditQuery('.x98-keyboard-visual g[id="#KeyW"]');
        key.dispatchEvent(new KeyboardEvent("keydown",{key:"Enter",bubbles:true}));
        const option=await auditQuery('.x98-mapping-categories [data-mapping-option="0"]:enabled');
        option.focus();option.click();
        const dialog=await auditQuery(".x98-mapping-dialog[open]");
        const field=await auditQuery(".x98-basic-remapping select");
        const writeBlocked=dialog.querySelector('[type="submit"]').disabled;
        (await auditText(dialog,"Fechar")).click();
        await auditWait(()=>!dialog.open,"cancelamento do remapeamento");
        await auditWait(()=>document.activeElement===option,"retorno ao acionador");
        return {key:"W",choices:field.options.length,writeBlocked,restoredFocus:document.activeElement===option};
    });
    await check("keyboardTransitions",async()=>{
        (await auditNav("键盘设置")).click();
        const boardSelector=".x98-keyboard-visual svg.x98-board";
        await auditQuery(boardSelector+".x98-star-black");
        const results=[];
        for(const label of ["Mapeamento","Acionamento","Teclas avançadas","Mapeamento","Acionamento","Teclas avançadas",
            "Mapeamento","Acionamento","Teclas avançadas","Mapeamento","Camada Fn","Mapeamento"]){
            const tab=await auditText(await auditQuery(".x98-keyboard-tabs"),label);
            if(tab.getAttribute("aria-current")==="page")continue;
            const before=document.querySelector(boardSelector);
            const started=performance.now();
            const selector=boardSelector+".x98-star-black";
            let unsettledFrames=0,framesWithoutBoard=0;
            tab.click();
            let after;
            for(let i=0;i<90;i++){
                await new Promise(requestAnimationFrame);
                const selected=document.querySelector('.x98-keyboard-tabs [aria-current="page"]');
                after=selected?.textContent.trim()===label&&document.querySelector(selector);
                if(after)break;
                unsettledFrames++;
                if(!document.querySelector(selector)&&!document.querySelector(".x98-board-transition-art"))framesWithoutBoard++;
            }
            if(!after)throw new Error("Teclado ausente em "+label);
            results.push({label,sameBoard:before===after,unsettledFrames,framesWithoutBoard,ms:Math.round(performance.now()-started)});
        }
        return {results,recreated:results.filter(item=>!item.sameBoard).length,
            unsettledFrames:results.reduce((sum,item)=>sum+item.unsettledFrames,0),
            framesWithoutBoard:results.reduce((sum,item)=>sum+item.framesWithoutBoard,0)};
    });
    await check("lightingZones",async()=>{
        (await auditNav("灯光设置")).click();
        (await auditText(await auditQuery(".x98-light-page"),"Estúdio RGB")).click();
        const brush=await auditQuery(".x98-rgb-edit-tools");
        const zones=await auditText(brush,"Zonas e preenchimentos");
        const board=await auditQuery(".x98-rgb-editor-stage .x98-rgb-board");
        const underBoard=zones.getBoundingClientRect().top>=board.getBoundingClientRect().bottom;
        const nextToClear=zones.previousElementSibling?.textContent.trim()==="Limpar pintura";
        zones.click();
        const dialog=await auditQuery(".x98-zone-studio[open]");
        for(const code of ["KeyA","KeyS","KeyD"]){
            (await auditQuery('.x98-zone-keys button[aria-label="'+code+'"]')).click();
        }
        const apply=await auditText(dialog,"Preencher 3 teclas");
        const ready=!apply.disabled;
        if(ready)apply.click();
        await auditWait(()=>!dialog.open,"retorno à prévia de pintura");
        return {chosen:3,appliedPreview:ready,underBoard,nextToClear,physicalWrite:false};
    });
    await check("layerReadPreview",async()=>{
        (await auditNav("x98-home")).click();
        await auditQuery(".x98-home");
        (await auditNav("灯光设置")).click();
        (await auditText(await auditQuery(".x98-light-page"),"Estúdio RGB")).click();
        const face=await auditWait(()=>document.querySelector('.x98-star-black .x98-studio-ink [data-paint-key="KeyW"]'),"prévia de W");
        const device=auditState.getCurrentDevice(),editor=device.灯效编辑;
        const color=face.getAttribute("fill")==="#02a8d1"?0xfe2070:0x02a8d1;
        const expected="#"+color.toString(16).padStart(6,"0");
        const frames=[...editor.灯效rgb_frames];
        try{
            auditState.eventStarted=true;
            editor.读取自定义层="ing_调用中";
            await auditWait(()=>auditState.eventStarted&&editor.读取自定义层==="ing_调用中","início da leitura simulada");
            await new Promise(resolve=>setTimeout(resolve,140));
            editor.灯效rgb_frames.splice(0,1,{allKey:[{key:"KeyW",rgb:color}],delay:0});
            editor.读取自定义层="none_调用结束";
            await auditWait(()=>face.getAttribute("fill")===expected,"cor lida na mesma prévia");
            return {sameBoard:face.isConnected,painted:face.hasAttribute("data-painted"),color:face.getAttribute("fill")};
        }finally{
            editor.灯效rgb_frames.splice(0,editor.灯效rgb_frames.length,...frames);
            auditState.eventStarted=false;
            editor.读取自定义层="none_调用结束";
        }
    });
    await check("studioIntensity",async()=>{
        (await auditNav("灯光设置")).click();
        const page=await auditQuery(".x98-light-page");
        (await auditText(page,"Estúdio RGB")).click();
        const stage=await auditQuery(".x98-rgb-editor-stage");
        const select=await auditQuery(".x98-rgb-preview-controls select:enabled");
        select.value=[...select.options].find(option=>option.textContent==="CS2").value;
        select.dispatchEvent(new Event("change",{bubbles:true}));
        await auditQuery(".x98-studio-ink [data-painted]");
        const slider=await auditQuery(".x98-rgb-intensity input:enabled");
        const nativeValue=Object.getOwnPropertyDescriptor(HTMLInputElement.prototype,"value").set;
        nativeValue.call(slider,0);
        slider.dispatchEvent(new Event("input",{bubbles:true}));
        const paintAtZero=await auditWait(()=>{
            const ink=stage.querySelector(".x98-studio-ink");
            return ink&&getComputedStyle(ink).opacity==="0"&&ink;
        },"prévia com intensidade zero");
        nativeValue.call(slider,Number(slider.max));
        slider.dispatchEvent(new Event("input",{bubbles:true}));
        await auditWait(()=>getComputedStyle(paintAtZero).opacity==="1","prévia com intensidade máxima");
        return {max:Number(slider.max),preservedPaint:paintAtZero.isConnected,boardCount:stage.querySelectorAll("svg.x98-board").length};
    });
    win.webContents.focus();
    await check("boardFocus",async()=>{
        const outerRing=el=>["outline","border"].some(part=>{
            const css=getComputedStyle(el);
            const style=part==="outline"?css.outlineStyle:css.borderTopStyle;
            const color=part==="outline"?css.outlineColor:css.borderTopColor;
            return style!=="none"&&/rgb\(255, (207|214), (7|52)\)/.test(color);
        });
        (await auditNav("灯光设置")).click();
        (await auditText(await auditQuery(".x98-light-page"),"Efeitos")).click();
        const preview=await auditQuery(".x98-effect-workbench svg.x98-preview-board");
        preview.focus();
        const keyDown=new KeyboardEvent("keydown",{key:"a",code:"KeyA",bubbles:true,cancelable:true});
        preview.dispatchEvent(keyDown);
        const previewCaptured=document.activeElement===preview&&keyDown.defaultPrevented;
        const effectsOutline=outerRing(preview)||outerRing(preview.closest(".x98-stage-keyboard"));
        (await auditNav("更多")).click();
        (await auditNav("x98-test")).click();
        const pad=await auditQuery("#x98-key-input");
        window.dispatchEvent(new Event("focus"));
        pad.focus();
        await auditWait(()=>pad.dataset.capturing==="true","foco no Teste rápido");
        const key=new KeyboardEvent("keydown",{key:"a",code:"KeyA",bubbles:true,cancelable:true});
        try{
            pad.dispatchEvent(key);
            const cap=await auditQuery('.x98-activity-board [data-key="KeyA"][data-down]');
            return {previewCaptured,effectsOutline,quickTestOutline:outerRing(pad),testCapture:cap.hasAttribute("data-down")};
        }finally{
            pad.dispatchEvent(new KeyboardEvent("keyup",{key:"a",code:"KeyA",bubbles:true}));
        }
    });
    win.setContentSize(900,650);
    await check("studioViewport",async()=>{
        await auditWait(()=>innerWidth===900&&innerHeight===650,"janela compacta");
        (await auditNav("灯光设置")).click();
        (await auditText(await auditQuery(".x98-light-page"),"Estúdio RGB")).click();
        const page=await auditQuery(".x98-light-page");
        const root=document.scrollingElement;
        const scrollers=[];
        for(let el=page;el;el=el.parentElement){
            scrollers.push({name:el.id||el.className||el.tagName,overflow:getComputedStyle(el).overflow,
                x:el.scrollWidth-el.clientWidth,y:el.scrollHeight-el.clientHeight});
        }
        return {viewport:innerWidth,rootOverflow:root.scrollWidth-root.clientWidth,
            rootVertical:root.scrollHeight-root.clientHeight,scrollers};
    });
    await check("sharedSwitchPanel",async()=>{
        const shapes=[];
        for(const route of ["x98-test","x98-calibration"]){
            if(!document.querySelector('[data-page="'+route+'"]'))(await auditNav("更多")).click();
            (await auditNav(route)).click();
            const panel=await auditQuery(".x98-live-test .x98-course-bench");
            await auditWait(()=>panel.querySelector(".x98-course-switch svg")&&panel.querySelector(".x98-native-gauge svg"),"switch e régua");
            shapes.push({title:panel.querySelector("h2").textContent,
                labels:[...panel.querySelectorAll("dt")].map(element=>element.textContent),
                gaugeCount:panel.querySelectorAll(".x98-native-gauge").length});
        }
        return {shared:JSON.stringify(shapes[0])===JSON.stringify(shapes[1]),shapes};
    });
    await check("controlGroups",async()=>{
        const shape=el=>{
            const {height}=el.getBoundingClientRect(),css=getComputedStyle(el);
            return [Math.round(height),css.borderTopLeftRadius];
        };
        (await auditNav("灯光设置")).click();
        (await auditText(await auditQuery(".x98-light-page"),"Efeitos")).click();
        const panel=await auditQuery(".x98-effect-preview-panel");
        const action=panel.querySelector(".x98-effect-apply button");
        const board=await auditQuery(".x98-effect-preview-panel svg.x98-preview-board");
        const hint=panel.querySelector(".x98-preview-key-hint");
        const settings=await auditQuery(".x98-effect-workbench .x98-light-settings");
        const effects={actionGap:Math.round(board.getBoundingClientRect().top-action.getBoundingClientRect().bottom),
            hintGap:Math.round(settings.getBoundingClientRect().top-hint.getBoundingClientRect().bottom)};
        (await auditText(await auditQuery(".x98-light-page"),"Estúdio RGB")).click();
        const studio=await auditQuery(".x98-rgb-editor-stage");
        const controls=[...studio.querySelectorAll(".x98-rgb-brush-mode label,.x98-rgb-brush-actions > button,.x98-rgb-brush-palette .x98-rgb-brush-color")]
            .filter(auditVisible).map(el=>({label:el.textContent.trim()||"Cor do pincel",shape:shape(el)}));
        (await auditNav("更多")).click();
        const updates=await auditQuery("#x98-device-updates");
        const rows=[...updates.querySelectorAll(".x98-version-action")].map(el=>{
            const r=el.getBoundingClientRect();
            return {label:el.textContent.trim(),bounds:[Math.round(r.left),Math.round(r.width)],shape:shape(el)};
        });
        return {effects,controls,rows,
            consistentStudioControls:controls.length===6&&new Set(controls.map(el=>el.shape.join("/"))).size===1,
            alignedDeviceActions:rows.length>=2&&new Set(rows.map(el=>[...el.bounds,...el.shape].join("/"))).size===1};
    });
    await check("profileImportDoors",async()=>{
        (await auditNav("本地配置")).click();
        const page=await auditQuery(".x98-profile-bank");
        const slots=await auditWait(()=>page.querySelectorAll("[data-slot-list] .x98-pick").length===4&&
            page.querySelectorAll("[data-slot-list] .x98-pick"),"quatro slots");
        slots[2].click();
        const selected=page.querySelector(".x98-caption").textContent;
        const confirmed=(await auditQuery(".x98-header-tools .x98-current")).textContent;
        (await auditText(page,"Importar")).click();
        const form=await auditQuery("#x98-community-downloads:not([hidden])");
        return {selected,confirmed,thirdSelected:selected.includes("Slot 3")&&confirmed.includes("Perfil 1"),
            origins:[...form.querySelectorAll("[data-origin]")].map(node=>node.textContent.trim())};
    });
    await check("loginCancel",async()=>{
        (await auditNav("account")).click();
        const trigger=await auditText(await auditQuery(".x98-account-page"),"Entrar");
        trigger.focus();
        trigger.click();
        const modal=await auditQuery(".x98-sign-dialog[open]");
        const email=await auditQuery('.x98-sign-dialog input[type="email"]');
        const initialFocus=document.activeElement===email;
        (await auditText(modal,"Criar conta")).click();
        await auditQuery('.x98-sign-dialog input[name="username"]');
        const required=[...modal.querySelectorAll("input[required]")].every(el=>Boolean(el.labels.length));
        (await auditText(modal,"Voltar para entrar")).click();
        (await auditText(modal,"Esqueci a senha")).click();
        await auditQuery('.x98-sign-dialog input[name="code"]');
        modal.dispatchEvent(new Event("cancel",{cancelable:true}));
        await auditWait(()=>!modal.isConnected,"fim do diálogo");
        return {initialFocus,required,restoredFocus:document.activeElement===trigger};
    });
    await check("welcomeSkip",async()=>{
        (await auditQuery(".x98-header-device")).click();
        await auditQuery(".x98-welcome");
        const skip=document.querySelector(".x98-skip");
        skip.focus();skip.click();
        return {target:document.activeElement.className,insideWelcome:Boolean(document.activeElement.closest(".x98-welcome"))};
    });
    await js(async()=>{
        if(auditState.isShowWelcomePage)(await auditQuery(".x98-welcome-device-button")).click();
        (await auditNav("灯光设置")).click();
    });
    report.interactions.rgbReuse=await js(async()=>{
        const page=await auditQuery(".x98-light-workspace");
        const board=await auditQuery(".x98-effect-workbench .x98-inline-effect svg.x98-board");
        const first=board.querySelector("[data-key]");
        const next=[...page.querySelectorAll(".x98-effect-catalog button[aria-pressed=false]")].find(el=>!el.disabled);
        if(!next)return {error:"Sem efeito alternativo"};
        next.click();
        await auditWait(()=>next.getAttribute("aria-pressed")==="true","efeito alternativo");
        return {sameBoard:board===page.querySelector(".x98-inline-effect svg.x98-board"),
            sameKey:first===board.querySelector("[data-key]"), keys:board.querySelectorAll("[data-key]").length};
    }).catch(error=>({error:String(error)}));
    report.interactions.disconnected=await js(async()=>{
        const device=auditState.getCurrentDevice();
        auditState.isShowWelcomePage=true;
        device.isOnline=false;
        const state=await auditQuery(".x98-welcome-disconnected");
        return {title:state.querySelector("h3")?.textContent,legacy:Boolean(document.querySelector(".x98-welcome-native"))};
    }).catch(error=>({error:String(error)}));
    if(!report.interactions.disconnected.error)await save("S00A-desconectado");
    flush();
};
