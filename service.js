import Gio from 'gi://Gio';

const NBFC = 'nbfc';
const SUBPROCESS_FLAGS = Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_PIPE;

// Run the nbfc client CLI and resolve with its stdout. The promise rejects with
// the client's stderr message when the command fails or the daemon is absent.
function run(args) {
    return new Promise((resolve, reject) => {
        let proc;
        try {
            proc = Gio.Subprocess.new([NBFC, ...args], SUBPROCESS_FLAGS);
        } catch (e) {
            reject(e);
            return;
        }
        proc.communicate_async(null, null, (proc, res) => {
            const [ok, stdout, stderr] = proc.communicate_finish(res);
            const status = proc.get_exit_status();
            if (!ok || status !== 0) {
                const msg = stderr ? new TextDecoder().decode(stderr.toArray()).trim() : '';
                reject(new Error(msg || `nbfc ${args.join(' ')} exited with status ${status}`));
                return;
            }
            resolve(stdout ? new TextDecoder().decode(stdout.toArray()) : '');
        });
    });
}

export function getStatus() {
    return run(['status', '--json']);
}

export function setFanSpeed(index, speed) {
    // Fan speed is whole percent (0-100, step 1); round defensively so a
    // float can never reach the nbfc client.
    const pct = Math.min(100, Math.max(0, Math.round(speed)));
    return run(['set', '--speed', String(pct), '--fan', String(index)]);
}

export function setAuto(index) {
    return run(['set', '--auto', '--fan', String(index)]);
}