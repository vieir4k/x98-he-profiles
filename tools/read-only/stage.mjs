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
const expectedHash = "e5b832b3be4781d722a609eb606dc1ca1f381cde9339592ec8580d891a785131";
if (createHash("sha256").update(original).digest("hex") !== expectedHash) {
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
    "async function processX98Snapshot(driver){x98VerifyReadOnlyDesktop(driver);");
for (const [fileName, destination] of [
    ["client.mjs", "x98-read-only-client.mjs"], ["desktop.mjs", "x98-read-only-desktop.mjs"]
]) {
    copyFileSync(fileURLToPath(new URL(fileName, import.meta.url)), join(js, destination));
}
writeFileSync(join(js, "x98-read-only-snapshot.mjs"), "export default " + JSON.stringify(snapshot) + ";\n");
writeFileSync(file, 'import {readOnlyClient as x98ReadOnlyClient,verifyReadOnlyDesktop as x98VerifyReadOnlyDesktop} from "./x98-read-only-desktop.mjs";\n' + bundle);
