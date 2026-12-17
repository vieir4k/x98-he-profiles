const assert=require("node:assert/strict");
const fs=require("node:fs");
const path=require("node:path");
const { createServer }=require("node:http");
const { gzipSync,deflateSync,deflateRawSync }=require("node:zlib");
const { ui,publication,response }=require("./helpers/community-fixture.cjs");
const source=fs.readFileSync(path.join(__dirname,"../Instalar-Perfis.ps1"),"utf8");
function section(a,b){
    const start=source.indexOf(a),end=source.indexOf(b,start+1);
    assert(start>=0&&end>start,a);
    return source.slice(start,end);
}
const make=Function("v","At","Sr","Xi","w0","ui","BP","fetch",
    section("const x98ProfileModels","function openX98Publication(")+
    section("function decodeProfileX98Record(","async function publishX98Profile")+
    "return {createX98ProfileFeed,displayX98CommunityPage,listX98CommunityProfiles,readX98CommunityProfile,decodeProfileX98Record,downloadX98CommunityFile}");
const compatible=publication(1), wrong=publication(2,4321), unavailable=publication(3), legacy=publication(4), mislabeled=publication(5,999);
mislabeled.row.bit_image.width=2964;
legacy.row.bit_image.width=0;
const recent=[compatible,wrong,unavailable,legacy,mislabeled];
const chunks=new Map(recent.filter(x=>x!==unavailable).map(x=>[x.file.md5,x.file]));
let queries=[], slow, expired=false;
const accountSend=query=>{
    queries.push(["account",query]);
    return expired?{errCode:-1,response:{data:{code:1}}}:response(recent.map(x=>x.row),1);
};
const At={
    getListByID:(query,models)=>{
        queries.push(["public",query,models]);
        return query.page===1?response(recent.map(x=>x.row),1):response([],1);
    },
    getUserLikes:accountSend,
    getUserBitImageList:accountSend
};
const v={currentUser:{},getCurrentCompany:()=>"AttackShark",getCurrentDevice:()=>({deviceType:{id:2964}})};
async function fixtureFetch(url,options){
    assert(options.signal instanceof AbortSignal);
    if(slow)await slow;
    const file=chunks.get(url.split("/").at(-1));
    return file?new Response(file.data):new Response(null,{status:404});
}
const api=(fetch=fixtureFetch,base="https://profiles.invalid/bit_image_file")=>make(v,At,"AttackShark",{config:"config"},x=>x,ui,base,fetch);

async function testTransferLimit(){
    const limit=8*1024*1024, block=Buffer.alloc(256*1024,65);
    const fixed="a".repeat(32), streamed="b".repeat(32);
    let written=0, headerClosed, streamClosed;
    const headerStopped=new Promise(resolve=>{headerClosed=resolve});
    const streamStopped=new Promise(resolve=>{streamClosed=resolve});
    const server=createServer((request,response)=>{
        if(request.url==="/"+fixed){
            response.on("close",headerClosed);
            response.writeHead(200,{"Content-Length":String(limit+1)});
            response.flushHeaders();
            return;
        }
        assert.equal(request.url,"/"+streamed);
        const timer=setInterval(()=>{
            response.write(block);
            written+=block.length;
            if(written===limit*2)response.end();
        },8);
        response.on("close",()=>{clearInterval(timer);streamClosed()});
        response.writeHead(200,{"Content-Type":"application/octet-stream"});
        response.flushHeaders();
    });
    await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
    const bridge=api(globalThis.fetch,"http://127.0.0.1:"+server.address().port);
    try{
        await assert.rejects(bridge.downloadX98CommunityFile(fixed),/ultrapassa 8 MB/);
        await headerStopped;
        await assert.rejects(bridge.downloadX98CommunityFile(streamed),/ultrapassa 8 MB/);
        await streamStopped;
        assert(written>limit && written<limit*2,"O servidor deve observar o cancelamento antes de concluir.");
        const exactly=api(async()=>new Response(Buffer.alloc(limit)));
        assert.equal((await exactly.downloadX98CommunityFile(fixed)).data.length,limit);
    }finally{
        server.closeAllConnections();
        await new Promise(resolve=>server.close(resolve));
    }
}

async function test(){
    await testTransferLimit();
    const bridge=api();
    const fetchRows=async images=>images.flatMap(image=>{
        const file=chunks.get(image.bit_image.md5);
        return file?[{image,data:file.data}]:[];
    });
    const state={};
    await bridge.displayX98CommunityPage(bridge.createX98ProfileFeed(),"new",1,state,()=>true,fetchRows);
    assert.deepEqual(state.sharedDataList.map(x=>x.image.bit_image.id),[1,4]);
    assert.equal(state.totalPages,1);
    assert.deepEqual(queries[0][1].screen_type,["config"]);
    assert.deepEqual(queries[0][2],[2964]);
    assert.equal(queries[0][1].order_by_date,true);
    assert.deepEqual((await bridge.listX98CommunityProfiles("like",1)).items.map(x=>x.id),[1,4]);
    assert.equal(queries.at(-1)[1].screen_type,"config");
    expired=true;
    await assert.rejects(bridge.listX98CommunityProfiles("arts",1),/expirou/);
    expired=false;
    let release, current=true;
    slow=new Promise(resolve=>release=resolve);
    const stale={sentinel:true};
    const staleRun=api().displayX98CommunityPage(api().createX98ProfileFeed(),"like",1,stale,()=>current,fetchRows);
    await new Promise(resolve=>setImmediate(resolve));
    current=false;
    release();
    await staleRun;
    assert.deepEqual(stale,{sentinel:true});
    slow=null;
    v.currentUser=null;
    await assert.rejects(bridge.listX98CommunityProfiles("like",1),/conta/);
    assert.equal((await bridge.listX98CommunityProfiles("hot",1)).items.length,2);
    const plain=Buffer.from('{"deviceType":{"id":2964}}');
    for(const buffer of [plain,deflateSync(plain),deflateRawSync(plain),gzipSync(plain)]) {
        assert.equal(bridge.decodeProfileX98Record(buffer).deviceType.id,2964);
    }
    assert.throws(()=>bridge.decodeProfileX98Record(deflateRawSync(Buffer.alloc(9*1024*1024,65))));
    console.log("PASS real-shaped list_v2/account contracts, mixed models, missing binary, stale response, streaming limits and compressed legacy fixtures");
}
test().catch(error=>{console.error(error);process.exitCode=1});
