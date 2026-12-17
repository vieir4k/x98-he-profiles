import {spawn} from "node:child_process";
import {createInterface} from "node:readline";
import {fileURLToPath} from "node:url";
import {join} from "node:path";
import {performance} from "node:perf_hooks";
import {createTravelStream} from "./travel-stream.mjs";

export function startLiveTravel({seconds = 120, onStatus, onFrame, startProcess = spawn}) {
    if (!Number.isInteger(seconds) || seconds < 5 || seconds > 120) throw new RangeError("Tempo de telemetria inválido.");
    const child = (executable, script, startupArgs, scriptArgs = []) => startProcess(executable, ["-NoProfile", "-NonInteractive", ...startupArgs,
        "-File", fileURLToPath(new URL(script, import.meta.url)), ...scriptArgs],
    {windowsHide: true, stdio: ["pipe", "pipe", "pipe"]});
    const powershell = join(process.env.SystemRoot, "System32", "WindowsPowerShell", "v1.0", "powershell.exe");
    const watch = child(powershell, "Watch-Travel.ps1", ["-STA", "-ExecutionPolicy", "Bypass"]);
    let controller, stream, slot, finished = false, streaming = false, stopped = false, confirmed = false;
    let inFlight = false, firstSample, markedAt, disabled = false, reason = "finished", lastError = "";
    let resolveClosed;
    const closed = new Promise(resolve => { resolveClosed = resolve; });
    const startup = setTimeout(() => stop("timeout"), 15000);
    let frameTimer;

    function notify(status) { void Promise.resolve(onStatus(status)).catch(() => {}); }
    async function render() {
        if (!streaming || inFlight) return;
        const frame = stream.flush(markedAt===undefined ? -1 : performance.now()-markedAt);
        if (!frame) return;
        inFlight = true;
        try { await onFrame(frame); }
        catch { stop("renderer"); }
        finally { inFlight = false; }
    }
    function finish(ok) {
        if (finished) return;
        finished = true;
        clearTimeout(startup);
        clearInterval(frameTimer);
        watch.stdin.end();
        void Promise.resolve(onFrame(null)).catch(() => {});
        const result = {kind:"closed", slot, streamDisabled: disabled, canStart: !stream || disabled, ok, reason, error:lastError};
        notify(result);
        resolveClosed(result);
    }
    function stop(why) {
        if (finished || stopped) return closed;
        stopped = true;
        streaming = false;
        reason = why;
        clearInterval(frameTimer);
        void Promise.resolve(onFrame(null)).catch(() => {});
        if (controller) controller.stdin.end();
        else finish(false);
        return closed;
    }
    function read(childProcess, callback) {
        childProcess.stdin.on("error", () => {});
        childProcess.stderr.setEncoding("utf8");
        childProcess.stderr.on("data", text => { lastError = text.trim().slice(0, 850); });
        childProcess.on("error", error => { lastError = error.message; stop("process"); });
        createInterface({input:childProcess.stdout}).on("line", line => {
            if (line.length>2048 || finished) return;
            try { callback(JSON.parse(line)); }
            catch (error) { lastError=error.message; stop("invalid"); }
        });
    }

    notify({kind:"starting"});
    read(watch, message => {
        if (message.kind === "ready" && !controller && !stopped) {
            controller = child("pwsh.exe", "Stream-Travel.ps1", [], ["-ObservePhysical", "-Seconds", String(seconds)]);
            read(controller, update => {
                if (update.kind === "disabled") { disabled = true; return; }
                if (update.kind === "closed") { confirmed = disabled && update.reads === 14; return; }
                if (stopped) return;
                if (update.kind === "profile") {
                    if (stream) throw new Error("O controlador repetiu o perfil.");
                    stream = createTravelStream(update);
                    slot = update.slot;
                } else if (update.kind === "active") {
                    if (!stream || streaming) throw new Error("Telemetria iniciada sem um perfil válido.");
                    clearTimeout(startup);
                    streaming = true;
                    frameTimer = setInterval(() => void render(), 16);
                    notify({kind:"active", slot});
                }
            });
            controller.on("close", code => finish(code === 0 && confirmed));
        } else if (message.kind === "invalidated") {
            stop(message.reason === "slot" ? "slot" : "device");
        } else if (message.kind === "sample" && streaming) {
            if (!Number.isInteger(message.Milliseconds)||message.Milliseconds<0) return;
            if (firstSample===undefined) {
                firstSample = message.Milliseconds;
                markedAt = performance.now();
            }
            stream.accept({...message, Milliseconds:message.Milliseconds - firstSample});
        }
    });
    watch.on("close", () => { if (!finished) stop("observer"); });
    return {closed, stop: (reason = "window") => stop(reason)};
}
