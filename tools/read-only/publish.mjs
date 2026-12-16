import { readFileSync, writeFileSync, renameSync, unlinkSync, openSync, closeSync } from "node:fs";
import { randomUUID } from "node:crypto";
import { join } from "node:path";
import { validateSnapshot } from "./client.mjs";

const [, , copyRoot, capturePath] = process.argv;
if (!copyRoot || !capturePath || !/x98-read-only-(?:synthetic|physical)$/i.test(copyRoot)) {
    throw new Error("Informe uma cópia dedicada e a nova captura.");
}
const parse = value => JSON.parse(value.replace(/^\uFEFF/, ""));
const snapshot = parse(readFileSync(capturePath, "utf8"));
validateSnapshot(snapshot);
if (!copyRoot.endsWith(snapshot.source)) throw new Error("A origem da captura não corresponde à cópia de ensaio.");

const app = join(copyRoot, "resources", "app");
readFileSync(join(app, "dist", "js", "x98-read-only-snapshot.mjs"), "utf8");
const target = join(app, "x98-read-only-update.json");
const lock = target + ".lock";
const temporary = target + "." + randomUUID();
const fd = openSync(lock, "wx");
try {
    let current = 0;
    try { current = parse(readFileSync(target, "utf8")).revision; }
    catch (error) { if (error.code !== "ENOENT") throw error; }
    if (!Number.isSafeInteger(current) || current < 0 || current >= Number.MAX_SAFE_INTEGER) {
        throw new Error("Revisão anterior inválida.");
    }
    const revision = current + 1;
    writeFileSync(temporary, JSON.stringify({revision, snapshot}), {flag: "wx"});
    renameSync(temporary, target);
    console.log(revision);
} finally {
    closeSync(fd);
    unlinkSync(lock);
    try { unlinkSync(temporary); } catch (error) { if (error.code !== "ENOENT") throw error; }
}
