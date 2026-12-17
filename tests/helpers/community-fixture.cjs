const { createHash } = require("node:crypto");
const { deflateRawSync, inflateRawSync, unzipSync } = require("node:zlib");

const ui = { Inflate: class {
    constructor(options) {
        this.raw = options.raw;
        this.chunks = [];
    }

    push(data) {
        const inflate = this.raw ? inflateRawSync : unzipSync;
        const result = inflate(data,{maxOutputLength:8*1024*1024+1});
        this.onData(result);
        this.result = Buffer.concat(this.chunks);
    }
} };

function publication(id, model = 2964, overrides = {}) {
    const profile = {deviceType:{id:model},name:"Perfil "+id,fn:false,
        value:[{original:4,type:"ConfigNormal",value:4}],...overrides};
    const data=deflateRawSync(Buffer.from(JSON.stringify(profile)));
    const md5=createHash("md5").update(data).digest("hex");
    return {file:{md5,data},row:{user_name:"Conta de teste",my_score:null,like_count:0,dislike_count:0,
        bit_image:{id,md5,company:"AttackShark",width:model,height:0,screen_type:"config",
            title:profile.name,description:"Amostra sanitizada",download_times:0,create_at:{secs_since_epoch:1750000000}}}};
}

const response = (rows, pages) => ({errCode:0,data:{data:rows,totle_count:pages}});
module.exports = { ui, publication, response };
