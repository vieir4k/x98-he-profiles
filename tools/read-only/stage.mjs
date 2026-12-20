import { readFileSync, writeFileSync, copyFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { validateSnapshot } from "./client.mjs";

const [, , copyRoot, snapshotPath] = process.argv;
if (!copyRoot || !snapshotPath || !/x98-read-only-(?:synthetic|physical)$/i.test(copyRoot)) {
    throw new Error("Informe uma cópia dedicada x98-read-only-synthetic ou x98-read-only-physical e o arquivo de captura.");
}
const snapshot = JSON.parse(readFileSync(snapshotPath, "utf8").replace(/^\uFEFF/, ""));
validateSnapshot(snapshot);
if (!copyRoot.endsWith(snapshot.source)) throw new Error("A origem do snapshot deve corresponder à cópia de ensaio.");

const js = join(copyRoot, "resources", "app", "dist", "js");
const file = join(js, "index.b078bf5f.js");
const original = readFileSync(file);
const expectedHashes = new Set([
    "e5b832b3be4781d722a609eb606dc1ca1f381cde9339592ec8580d891a785131",
    "bb745da7e8921fda8fe35c4cc15ac2e0d663865089e15631fad0287cf827ad32",
    "38effd79445815f0404efeb43d116b9d9d0291b5150965391e6d83ed254c759f",
    "3c8150c663082c758d211b49fcbbceffef0467cc18c1b8408e8beb70a011f966",
    "af19b11179bf55e4af150b1577ae779b1c17be4ac30ef48ca727d76363f695d9",
    "041665a9369f0cd73b32f3f560e08cf7b490304eb0673096504c5348a8709fc0",
    "4a38c01c1436bb472bd0d5a428894bdbed7073f05607d168b84cdc2213c499d9",
    "804f5052cc9baf07a2ec4f888da2703b8fb14012039a5ea0ea99211ce0b4e1f9",
    "cdc7b37a11f4778d803aeefdf6870c7080a3f18bd3dcb834cf1a79c5b2bda40c",
    "79c561019494e366d8008128fa9a9348bf6ea9bc54550261012d1d30061632d8",
    "a51aa165ee573ab8ea66ec534ae758713b64c720e97251e3fdb084cc97d3b954",
    "12dddf4c84f4b07b78c4f470ecff0c541e697bf3f4d539ad75cc99428ecc04dd",
    "c2fad03b85594b089dea6a2a9a611cfe308bce512fcf953a4f686859b67d0cfe",
    "4d194773665e66589baaba8a7cc5cd35a450b80b11ab6043182221117db20b76",
    "eceed1434465e15ad09feb5eb126abce03b3bf6a4f9cf3204c14c3c1e98885ee",
    "858c9a419d6359f5538c969f303d4811481b50b9ab71b63929dcc996276b04a3",
    "20b05ad049e10f025d3c6272e9f6131e7632500637fbca4891397bea40f6f931"
]);
if (!expectedHashes.has(createHash("sha256").update(original).digest("hex"))) {
    throw new Error("O bundle da cópia não corresponde à candidata homologada.");
}
const replaceOnce = (source, before, after) => {
    if (source.split(before).length !== 2) throw new Error("Ponto de integração OEM divergente.");
    return source.replace(before, after);
};
let bundle = original.toString("utf8");
bundle = replaceOnce(bundle, "e.client=new kR(i),e.devlistList=[]", "e.client=x98ReadOnlyClient,e.devlistList=[]");
bundle = replaceOnce(bundle, 'e.autoConnect=async a=>{if(Ct){(0,e.killIotProcess)();const o=await n();return o&&await t(a),zn.receiveData(),{result:o}}else return await i()}',
    "e.autoConnect=async a=>{await t(a);zn.receiveData();return {result:!0}}");
bundle = replaceOnce(bundle, "})(Ya||(Ya={}));const wR=", "})(Ya||(Ya={}));Ya.killIotProcess=()=>!0;const wR=");
bundle = replaceOnce(bundle, "async function processX98Snapshot(driver){",
    "async function processX98Snapshot(driver){x98VerifyReadOnlyDesktop(driver,x98ApplyReadOnlyView);");
bundle += `
async function x98ApplyReadOnlyView(driver,slot,he,rgb){
    const device=driver.dj;
    const configs=[];
    for(let layer=0;layer<4;layer++){
        const values=await driver.dev.getKeyConfig(slot,layer);
        if(!values)throw new Error("Configuração da leitura indisponível.");
        configs.push({profile:slot,sonProfile:layer,configs:values});
    }
    const keys=Un.固件读取改键ToDJ改键(configs[0].configs,he);
    const magnetic=Un.固件读取磁轴ListToDJ磁轴List(slot,configs,he);
    const prior=device.light.data[rgb.type];
    device.KB改键设置.所有改键信息=le([{profile:slot,sonProfile:0,configs:keys}]);
    device.磁轴.所有按键=le(magnetic.dj_按键磁轴设置数组);
    device.磁轴.snapKeys=le(magnetic.dj_SnapKey数组);
    device.磁轴.mdsKeys=le([]);
    device.KB改键设置.当前按键层=slot;
    driver.prev按键层索引=slot;
    notifyX98Profile(device,slot);
    device.light.data[rgb.type]={...prior,亮度_value:rgb.bright,速度_value:rgb.speed,
        color_value:rgb.rgb,color_type:rgb.dazzle?"炫彩":"单色",option_value:rgb.option};
    device.light.lightType=rgb.type;
    driver.prevLight=rgb;
}
`;
for (const [fileName, destination] of [
    ["client.mjs", "x98-read-only-client.mjs"], ["desktop.mjs", "x98-read-only-desktop.mjs"]
]) {
    copyFileSync(fileURLToPath(new URL(fileName, import.meta.url)), join(js, destination));
}
writeFileSync(join(js, "x98-read-only-snapshot.mjs"), "export default " + JSON.stringify(snapshot) + ";\n");
writeFileSync(file, 'import {readOnlyClient as x98ReadOnlyClient,verifyReadOnlyDesktop as x98VerifyReadOnlyDesktop} from "./x98-read-only-desktop.mjs";\n' + bundle);
