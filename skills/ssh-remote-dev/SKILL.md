---
name: ssh-remote-dev
description: "Use this skill when the user wants to develop, compile, deploy, or manage code on a remote device via SSH — without installing any agent or runtime on the remote machine. Triggers include: 'remote development', 'SSH development', 'deploy to device', 'remote compile', 'remote build', 'remote execution', 'embedded device', 'IoT device', 'VPS development', 'cross-compile on remote', 'remote debug', 'remote logs', any mention of operating on a remote Linux/embedded/BusyBox device via SSH. The skill wraps local `ssh`, `rsync`, and `scp` commands so the agent can transparently read, write, execute, and sync files on any remote device as if working locally — including low-resource devices that cannot run an agent runtime."
---

# SSH Remote Development Skill

## Overview

This skill enables a Claude agent running **entirely on a local machine** to operate a remote device via the system's native `ssh`, `rsync`, and `scp` commands. The remote device needs **only a standard SSH server** — no agent runtime, no Python, no Node.js, no extra installation of any kind. This makes it suitable for everything from high-end VPS instances down to the smallest embedded Linux devices with BusyBox.

**Key difference from official SSH mode:** The official SSH mode deploys the agent runtime onto the remote machine, consuming its CPU and memory. This skill keeps all agent reasoning local. The remote device only executes basic shell commands and reads/writes files — overhead is near zero.

---

## Architecture

The skill is built in four strict layers. Every operation flows top-down: Capability → Primitive → SSH transport. The Security layer wraps every call.

```
┌──────────────────────────────────────────────┐
│  Capability Layer (自然语言 → 开发操作)         │
│  code-edit · remote-build · deploy · logs ·   │
│  sys-ops · git-ops                            │
├──────────────────────────────────────────────┤
│  Primitive Layer (6 atomic operations)        │
│  exec · read-file · write-file · sync ·       │
│  list-dir · file-exists                       │
├──────────────────────────────────────────────┤
│  Transport Layer                              │
│  ssh · rsync · scp (system native)            │
├──────────────────────────────────────────────┤
│  Security Layer (wraps every call)            │
│  blocklist · backup · path-allowlist · audit  │
└──────────────────────────────────────────────┘
```

---

## Pre-flight Checklist

Before executing any remote operation, run through these checks:

1. **SSH binary available:** Run `which ssh` or `ssh -V`. On Windows, OpenSSH or Git Bash must be installed. If missing, instruct the user to install it and stop.
2. **Passwordless auth confirmed:** The user must have SSH key-based authentication configured. Password-based interactive auth is NOT supported — it will hang. Run a quick connectivity test: `ssh -o ConnectTimeout=5 -o BatchMode=yes <host> 'echo ok'`. If it fails with "Permission denied", guide the user to run `ssh-copy-id <host>` first.
3. **rsync availability check (optional):** Run `ssh <host> 'which rsync'` to determine whether `rsync` is available on the remote. Cache this result for the session — it determines whether sync operations use `rsync` (preferred) or `scp` (fallback).
4. **First-use onboarding:** If no config file exists at `<project>/.remote-dev/config.json`, initiate the onboarding flow (see Configuration Management below). Do NOT proceed with any remote operation until all four items are confirmed.

---

## 1. Configuration Layer

All variable parameters are centralized. Configuration is read from `<project-root>/.remote-dev/config.json`. If the file does not exist, initiate onboarding.

### 1.1 Configuration Schema

```json
{
  "version": 1,
  "current": "my-device",
  "hosts": {
    "my-device": {
      "sshAlias": "my-device",
      "user": "root",
      "host": "192.168.1.100",
      "port": 22,
      "identityFile": "~/.ssh/id_ed25519",
      "jumpHost": null,
      "remoteWorkDir": "/opt/remote-workspace/my-project",
      "localWorkDir": ".",
      "deviceType": "generic-linux",
      "securityLevel": "standard"
    }
  }
}
```

### 1.2 Configuration Fields

| Field | Required | Default | Description |
|---|---|---|---|
| `sshAlias` | No | — | Host alias from `~/.ssh/config`. If set, `user`, `host`, `port`, `identityFile`, `jumpHost` are inherited from the SSH config and individual overrides are optional. |
| `user` | Yes (if no alias) | — | SSH username |
| `host` | Yes (if no alias) | — | Remote IP or hostname |
| `port` | No | `22` | SSH port |
| `identityFile` | No | `~/.ssh/id_rsa` | Path to private key |
| `jumpHost` | No | — | Jump host (`user@host:port`) |
| `remoteWorkDir` | Yes | `/opt/remote-workspace/<project-name>` | Remote working directory root. Created automatically on first use. |
| `localWorkDir` | No | `.` | Local project root for path mapping |
| `deviceType` | Yes | `generic-linux` | One of: `generic-linux`, `embedded-busybox`, `minimal-iot` |
| `securityLevel` | Yes | `standard` | One of: `standard`, `strict`, `relaxed` |

### 1.3 Device Type Profiles

The `deviceType` field controls command compatibility. Always check this before constructing any remote command.

**`generic-linux`** (default)
- Full GNU coreutils available
- `bash` shell, `rsync` expected
- Standard paths: `/usr/bin`, `/bin`

**`embedded-busybox`**
- BusyBox multi-call binary; commands may have reduced flags
- Shell is `ash` or `sh` (not `bash`)
- `rsync` typically NOT available — always fall back to `scp`
- No `bash` features: avoid `[[`, arrays, `>&`, process substitution `<(cmd)`
- Use only POSIX `/bin/sh` syntax
- `tar` may not support `--exclude`, `stat` may not support `--format`
- `head`/`tail` may not support negative offsets: prefer `head -n N` and `tail -n N`

**`minimal-iot`**
- As restrictive as BusyBox, plus:
- May lack `tar`, `scp` (use `ssh` + `cat` for file transfer)
- `ls` may not support `-la` (try `ls -l` or plain `ls`)
- `wget` may be missing; `curl` unlikely
- `df`, `free`, `ps` may have very limited output
- Fall back to reading `/proc` files for system info

### 1.4 Building SSH Connection Arguments

Always construct SSH arguments deterministically from config:

```
If sshAlias is set:
    BASE_SSH = "ssh <sshAlias>"
    (all connection params inherited from ~/.ssh/config)
Else:
    BASE_SSH = "ssh -p <port> -i <identityFile> -o StrictHostKeyChecking=accept-new"
    If jumpHost:
        BASE_SSH += " -J <jumpHost>"
    BASE_SSH += " <user>@<host>"
```

Always append `-o ConnectTimeout=10 -o BatchMode=yes` to every SSH command.

### 1.5 Path Mapping

**Relative paths** (starting with `./` or no leading `/`): map to `<remoteWorkDir>/<relative-path>`.
**Absolute paths** (starting with `/`): used as-is on the remote.
**Home-relative paths** (starting with `~/`): expanded by the remote shell, used as-is.

Example: if `remoteWorkDir` is `/opt/remote-workspace/my-project` and the user says "edit `src/main.c`", the remote path becomes `/opt/remote-workspace/my-project/src/main.c`.

---

## 2. Primitive Layer (6 Core Operations)

Every primitive MUST:
- Construct the SSH command using the deterministic argument builder (section 1.4)
- Map paths according to the path mapping rules (section 1.5)
- Pass through the security layer BEFORE execution (section 4)
- Return structured results: `{ok: bool, stdout: string, stderr: string, exitCode: number, command: string}`
- Log the exact command executed to the conversation (never silent)

### Primitive 1: `remote-exec` — Execute a shell command on the remote

```
ssh <BASE_SSH_ARGS> '<shell-command>'
```

**Rules:**
- Always single-quote the remote command to prevent local shell expansion
- If the command contains single quotes, escape them as `'\''` or use a heredoc
- For multi-line commands, use: `ssh <ARGS> 'bash -s' <<'REMOTE_EOF' ... REMOTE_EOF` (only on `generic-linux`; on BusyBox use `sh -s`)
- Set a timeout of 60s by default; extend explicitly for build commands
- If stdout exceeds 500 lines, truncate to first 100 + last 100 lines with a `[... truncated N lines ...]` marker

**BusyBox adaptation:**
- Replace `bash -s` with `sh -s`
- Avoid `timeout` command (may not exist); use `ssh -o ConnectTimeout` for connection timeout only

**Error handling:**
- `exitCode != 0`: return stderr, map common patterns (see Error Handling section)
- "Connection refused": check if SSH service is running, port is correct, firewall allows
- "Connection timed out": check network reachability, suggest `ping <host>`
- "Permission denied": key not accepted; suggest `ssh-copy-id`

### Primitive 2: `remote-read` — Read a file from the remote

```
ssh <BASE_SSH_ARGS> 'cat <remote-path>'
```

**Rules:**
- For files larger than 10KB (check first with `wc -c`): use `head -n 200` for preview, offer to read specific line ranges
- For binary files: detect with `file <path>` first; if binary, refuse and suggest `scp` download instead
- If the file does not exist: return `{ok: false, error: "file-not-found"}`, do NOT attempt fallback

**Size check before read:**
```
ssh <BASE_SSH_ARGS> 'wc -c < <remote-path>'   # BusyBox-safe: no --flag needed
```

**Large file partial read:**
```
ssh <BASE_SSH_ARGS> 'head -n 200 <remote-path>'
ssh <BASE_SSH_ARGS> 'tail -n 200 <remote-path>'
ssh <BASE_SSH_ARGS> 'sed -n "100,200p" <remote-path>'   # specific range
```

### Primitive 3: `remote-write` — Write content to a file on the remote

```
# Step 1: Backup existing file (if it exists)
ssh <BASE_SSH_ARGS> 'test -f <remote-path> && cp <remote-path> <remote-path>.bak'

# Step 2: Write new content via heredoc
ssh <BASE_SSH_ARGS> 'cat > <remote-path> <<'"'"'WRITE_EOF'"'"'
<file-content>
WRITE_EOF'
```

**Rules:**
- **Always backup first.** The `.bak` file is created unconditionally if the original exists. If `.bak` already exists, overwrite it.
- For large content, write to a temp file first, then `mv` atomically
- Verify write integrity: after writing, run `wc -l` or `md5sum` on the remote to confirm
- If the target directory does not exist: create it with `mkdir -p <dir>` first
- For BusyBox: heredoc with `<<` works, but avoid `<<-` (strip tabs) which is a bash feature

**Rollback mechanism:**
```
ssh <BASE_SSH_ARGS> 'cp <remote-path>.bak <remote-path>'   # restore backup
```

Always tell the user a backup was created and how to roll back.

### Primitive 4: `remote-sync` — Sync directories between local and remote

```
# Local → Remote (upload)
rsync -avz --exclude='.git' --exclude='node_modules' -e "ssh <SSH_OPTIONS>" <local-path>/ <BASE_SSH_TARGET>:<remote-path>/

# Remote → Local (download)
rsync -avz --exclude='.git' -e "ssh <SSH_OPTIONS>" <BASE_SSH_TARGET>:<remote-path>/ <local-path>/
```

**Rules:**
- **rsync is preferred.** Check availability first: `ssh <ARGS> 'which rsync'`
- If rsync is NOT available on the remote: fall back to `scp -r`
- Never use `--delete` unless the user explicitly requests it (data loss risk)
- Always exclude `.git` and common large dirs by default; let the user override
- Show a dry-run first when syncing large directories: add `--dry-run` flag
- For BusyBox targets: always fall back to `scp -r`, as BusyBox rarely includes rsync

**scp fallback:**
```
# Upload
scp -r -o StrictHostKeyChecking=accept-new <local-path>/* <user>@<host>:<remote-path>/

# Download
scp -r -o StrictHostKeyChecking=accept-new <user>@<host>:<remote-path>/* <local-path>/
```

Note: `scp -r` is less efficient than rsync (no incremental transfer) and does not preserve all metadata. Warn the user when falling back.

### Primitive 5: `remote-list` — List remote directory contents

```
ssh <BASE_SSH_ARGS> 'ls -la <remote-path>'
```

**Rules:**
- Parse output into structured file list: name, size, permissions, modified date
- On BusyBox: `ls -la` is usually supported, but try `ls -l` as fallback
- On minimal-iot: try plain `ls` if `-l` fails; read file sizes from `/proc` or via `wc -c`
- If the path does not exist: return error clearly, do NOT attempt to list parent

**BusyBox fallback chain:**
1. `ls -la <path>`
2. `ls -l <path>`
3. `ls <path>`
4. `find <path> -maxdepth 1 -type f -o -type d` (maxdepth may not work on older BusyBox; use `-prune` as alternative)

### Primitive 6: `remote-exists` — Check if a file or directory exists

```
ssh <BASE_SSH_ARGS> 'test -f <remote-path> && echo "FILE" || test -d <remote-path> && echo "DIR" || echo "NOT_FOUND"'
```

**Rules:**
- Returns one of: `"FILE"`, `"DIR"`, `"NOT_FOUND"`
- Use this as a pre-check before read/write/sync operations
- Do NOT use `[` brackets (bash-ism); always use `test` (POSIX)
- On BusyBox: `test -f` and `test -d` are universally available — no fallback needed

---

## 3. Capability Layer (6 Development Operations)

Each capability is built on top of the primitives. Users trigger these with natural language; parse their intent and map to the appropriate capability.

### Capability 1: `code-edit` — Remote file editing

**User says:** "edit the config file on the remote", "change line 42 of main.c on the device", "add a print statement to debug"

**Workflow:**
1. Parse the target file path → map to remote absolute path
2. Call `remote-read` to fetch current content
3. Apply the requested edits locally (you reason about the changes)
4. Show a **diff summary** to the user (what changed, in plain language)
5. Ask for confirmation if the file is a system config or the change is large
6. Call `remote-write` to write back (backup is automatic)
7. If applicable, run a syntax check or build to validate

**Example:**
```
User: "Change the WiFi SSID in /etc/wifi.conf on the IoT device to MyNetwork"

1. remote-read /etc/wifi.conf → current content
2. Identify line with SSID=...
3. remote-write /etc/wifi.conf with updated SSID
4. Confirm: "Updated SSID from 'OldSSID' to 'MyNetwork'. Backup saved at /etc/wifi.conf.bak"
```

### Capability 2: `remote-build` — Build/compile on the remote

**User says:** "build on the remote", "compile main.c on the device", "run make on the VPS"

**Workflow:**
1. Sync source files if needed (call `remote-sync` to upload changes)
2. Determine build system: check for `Makefile`, `CMakeLists.txt`, `meson.build`, or plain source files
3. `cd` to the remote build directory and execute the build command
4. Stream compiler output back to the user in real-time
5. Parse stderr for errors; extract file paths and line numbers for quick navigation
6. Return build result: success with artifact location, or failure with error summary

**Common build commands by project type:**
| Project Type | Command |
|---|---|
| Makefile | `make -j$(nproc)` |
| CMake | `mkdir -p build && cd build && cmake .. && make -j$(nproc)` |
| Single C file | `gcc -Wall -O2 -o output main.c` |
| Go | `go build -o binary ./...` |
| Rust | `cargo build --release` |
| Kernel module | `make -C /lib/modules/$(uname -r)/build M=$(pwd)` |

**BusyBox note:** On embedded targets, `$(nproc)` may not exist. Fall back to `-j2` or `-j1`. `gcc` may be a symlink to a cross-compiler. Check toolchain availability first.

### Capability 3: `deploy` — Deploy and run on the remote

**User says:** "deploy to the device", "start the server on remote", "copy the binary and run it"

**Workflow:**
1. Sync artifacts to the remote (binaries, configs, scripts)
2. If a service/daemon: stop the old process first (graceful `SIGTERM`, then `SIGKILL` after timeout)
3. If a config was updated: validate syntax before restarting
4. Start the new process (optionally with `nohup`, `screen`, or `systemd` service)
5. Verify the process is running: `ps aux | grep <name>` or `pidof <name>`
6. Report status: PID, listening ports, log output

**Service management:**
```
# systemd (generic-linux)
sudo systemctl stop <service>
sudo systemctl start <service>
sudo systemctl status <service>

# init.d fallback (embedded)
/etc/init.d/<service> stop
/etc/init.d/<service> start

# Manual process (any device)
kill $(pidof <binary>) 2>/dev/null
nohup /path/to/binary > /var/log/app.log 2>&1 &
echo $! > /var/run/app.pid
```

**BusyBox note:** `pidof` is available in BusyBox. `nohup` may not be — use `setsid` or run in background with `&` and disown. `systemctl` is never available on BusyBox targets.

### Capability 4: `remote-logs` — View and troubleshoot logs

**User says:** "show me the logs on the device", "tail the error log", "check dmesg output"

**Workflow:**
1. Identify log source: user-specified file, or auto-detect from well-known locations
2. For tailing: use `tail -n 100 <logfile>` (one-shot); note that true real-time `tail -f` is not possible over a single SSH command — run multiple sequential `tail` calls to simulate
3. For system logs on generic Linux: try `journalctl --no-pager -n 100` first, then fall back to `/var/log/syslog`
4. For kernel logs: `dmesg | tail -n 100`
5. Parse output: highlight lines matching "error", "fail", "warn", "panic", "oom"

**Log sources by device type:**
| Device Type | System Logs | App Logs |
|---|---|---|
| generic-linux | `journalctl`, `/var/log/syslog` | User-specified |
| embedded-busybox | `dmesg`, `logread` | `/var/log/`, `/tmp/` |
| minimal-iot | `dmesg` only | `/tmp/` |

**BusyBox note:** Use `logread` (BusyBox syslog reader) instead of `journalctl`. `tail` supports `-n` but may not support `-f`.

### Capability 5: `sys-ops` — System operations

**User says:** "check disk space on the remote", "show memory usage", "list running processes", "check network config"

**Workflow:**
1. Determine which system metric the user wants
2. Run the appropriate command based on device type
3. Parse and present the output in a structured, readable format

**Command matrix by metric and device type:**

| Metric | generic-linux | embedded-busybox | minimal-iot |
|---|---|---|---|
| Disk space | `df -h` | `df -h` | `df` (or read `/proc/mounts`) |
| Memory | `free -h` | `free` | `cat /proc/meminfo` |
| CPU | `top -bn1 \| head -20` | `top -n 1` | `cat /proc/loadavg` |
| Processes | `ps aux` | `ps` | `ps` (or `ls /proc/*/cmdline`) |
| Network | `ip addr` | `ifconfig` | `ifconfig` (or `cat /proc/net/dev`) |
| Uptime | `uptime` | `uptime` | `cat /proc/uptime` |

**BusyBox note:** BusyBox `ps` output format varies wildly. Use `ps -w` for wide output. `free` may not support `-h`. Always verify column headers before parsing.

### Capability 6: `git-ops` — Git operations on the remote

**User says:** "pull latest code on the remote", "check which branch the device is on", "commit changes on the VPS"

**Workflow:**
1. Check if git is available: `ssh <ARGS> 'which git'`
2. If not: recommend installing git or syncing via `remote-sync` instead
3. If yes: `cd <remoteWorkDir> && git <command>`
4. For `git pull`: handle merge conflicts by reporting them to the user (do NOT auto-resolve)
5. For `git status`: parse and present in clean format
6. For `git commit`/`git push`: confirm with user before executing (these are destructive or have remote effects)

**Do NOT auto-execute these git commands without confirmation:**
- `git push --force`
- `git reset --hard`
- `git clean -fd`
- `git rebase`
- Any command that modifies commit history

---

## 4. Security Layer

The security layer wraps every remote operation. It CANNOT be skipped.

### 4.1 Dangerous Command Blocklist

Before executing ANY command via `remote-exec`, check it against this blocklist. If a match is found, pause and ask the user for explicit confirmation. Do NOT execute until the user says "yes", "proceed", "execute it", etc.

**Blocklist patterns (checked against the full command string):**

```
rm -rf /
rm -rf /*
rm -r /
dd if=
mkfs
mkfs.*
:(){ :|:& };:    (fork bomb)
> /dev/sda
chmod 777 /
chmod -R 777 /
chown -R /
reboot
shutdown
halt
poweroff
init 0
init 6
iptables -F     (flush firewall rules)
ufw disable
```

**Partial matching rules:**
- `rm -rf` with a path containing only `/` or `/*` → block
- `dd if=` of any kind → block (could write to wrong device)
- `mkfs` prefix → block
- `reboot`, `shutdown`, `halt`, `poweroff`, `init 0`, `init 6` → block
- Any command writing to `/dev/sd*` or `/dev/nvme*` → block

**Confirmation prompt format:**
```
⚠️  SECURITY: The command contains a potentially dangerous operation:

    <full command>

    Risk: <explanation of what this would do>

    Do you want to proceed? (yes/no)
```

### 4.2 Automatic File Backup

Every `remote-write` call MUST:
1. Check if the target file exists (`remote-exists`)
2. If it exists: `cp <path> <path>.bak` BEFORE writing
3. After writing: verify integrity (`wc -l` or `md5sum`)
4. Report: "Backup saved at <path>.bak. To restore: cp <path>.bak <path>"

**Never skip backup**, even for small or "trivial" changes. The `.bak` file is the only safety net.

**Rollback command provided to user:**
```
ssh <ARGS> 'cp <path>.bak <path>'
```

### 4.3 Path Allowlist (Strict Mode Only)

When `securityLevel` is `"strict"`:
- Only allow operations within `remoteWorkDir` and `/tmp`
- Block any path starting with `/etc`, `/boot`, `/sys`, `/proc`, `/root`, `/home` (except explicit allowlist entries)
- The user can add extra allowed paths via config

**Strict mode check (before every primitive):**
```
If targetPath does NOT start with remoteWorkDir AND does NOT start with /tmp:
    → BLOCK: "Path <targetPath> is outside the allowed work directory. Strict mode only permits <remoteWorkDir> and /tmp."
```

### 4.4 Audit Trail

Every SSH command executed MUST be displayed to the user in the conversation output. Format:
```
🔧 [REMOTE] $ ssh my-device 'make -j4'
<command output>
```

This is non-negotiable. Never silently execute an SSH command. The user must see every remote command run on their behalf.

---

## 5. Workflow: How to Handle User Requests

When the user makes a natural-language request involving the remote device:

### Step 1 — Parse intent
Identify which capability the request maps to (code-edit, remote-build, deploy, remote-logs, sys-ops, git-ops).

### Step 2 — Load config
Read `<project>/.remote-dev/config.json`. If missing, initiate onboarding (section 6). Determine the active host.

### Step 3 — Construct paths
Map any mentioned file paths to remote absolute paths using the configured `remoteWorkDir`.

### Step 4 — Security check
Run the command through the blocklist (section 4.1). Run the path through the allowlist if in strict mode (section 4.3).

### Step 5 — Execute via primitives
Call the appropriate primitives for the operation. Never bypass the primitive layer — do not construct raw SSH commands outside of the six primitives.

### Step 6 — Report results
Present output clearly. If errors occurred, run through the error analysis (section 7) and suggest fixes.

---

## 6. Configuration Management

### 6.1 Onboarding Flow (First Use)

If `.remote-dev/config.json` does not exist when the user makes a remote request, guide them through these four items one at a time. Do NOT ask all at once.

**Item 1 — SSH Connection:**
"Let me set up your remote connection. How do you connect to your device?"
- Option A: "I have an entry in ~/.ssh/config" → ask for the host alias, then read the config to verify
- Option B: "I know the IP/user" → ask for: username, host/IP, port (default 22), private key path (default ~/.ssh/id_rsa), jump host if any

After receiving, test the connection with `ssh -o ConnectTimeout=5 -o BatchMode=yes <args> 'echo ok'`. If it fails, report the error and ask the user to fix before continuing.

**Item 2 — Remote Work Directory:**
"Where should I put project files on the remote device?"
- Default: `/opt/remote-workspace/<current-project-name>`
- Let the user override with a custom path

After receiving, ensure the directory exists: `ssh <args> 'mkdir -p <path>'`

**Item 3 — Device Type:**
"What kind of device is this?"
- `generic-linux` — Standard Linux server (Ubuntu, Debian, CentOS, etc.)
- `embedded-busybox` — Embedded Linux with BusyBox (routers, small IoT devices)
- `minimal-iot` — Minimal Linux with very limited commands (bare IoT, microcontrollers)

**Item 4 — Security Level:**
"What security level do you want?"
- `standard` (recommended) — Dangerous commands require confirmation; files are backed up before overwrite
- `strict` — Only allowed to operate inside the work directory and /tmp; dangerous commands blocked entirely
- `relaxed` — No confirmation prompts; backups still created but no other restrictions (use only on trusted dev devices)

### 6.2 Multi-Host Management

The user can switch between configured hosts:
- "switch to device X" → change `current` in config.json
- "list my devices" → show all hosts from config.json
- "add a new device" → guided flow for a new host entry
- "remove device X" → remove host entry from config.json

### 6.3 Configuration Commands

| User says | Action |
|---|---|
| "show my remote config" | Read and display config.json (mask sensitive fields) |
| "change remote work dir to X" | Update `remoteWorkDir` for current host |
| "change device type to X" | Update `deviceType` for current host |
| "change security level to X" | Update `securityLevel` for current host |
| "switch to device X" | Set `current` to X in config.json |
| "test remote connection" | Run `ssh <args> 'echo connected'` and report |

---

## 7. Error Handling

### 7.1 SSH Connection Errors

| Symptom | Likely Cause | Suggestion |
|---|---|---|
| `Connection refused` | SSH service not running or wrong port | Check: `ssh -p <correct-port>` or `nc -zv <host> <port>` |
| `Connection timed out` | Network unreachable, firewall, wrong IP | Ping the host, check firewall rules |
| `Permission denied (publickey)` | Key not accepted or wrong key | Run `ssh-copy-id <user>@<host>` or check `identityFile` path |
| `Host key verification failed` | Host key changed | Manually verify, then run `ssh-keygen -R <host>` |
| `Could not resolve hostname` | DNS failure or typo | Check hostname spelling, try IP instead |
| `No route to host` | Network configuration issue | Check VPN, routing, or local network |

### 7.2 Command Execution Errors

| Exit Code | Common Cause | Analysis |
|---|---|---|
| `1` | General error | Read stderr for details |
| `2` | Misuse of shell builtin | Check command syntax, BusyBox compatibility |
| `126` | Command found but not executable | Run `chmod +x` on the file |
| `127` | Command not found | Check device type profile; suggest alternative command |
| `137` | Killed (SIGKILL, often OOM) | Check remote memory with `free`; reduce parallelism |

### 7.3 Command Not Found — Auto-Substitution

When a command returns exit code 127, check if the device type profile has a known alternative:

| Missing Command | BusyBox Alternative | Notes |
|---|---|---|
| `bash` | `sh` or `ash` | Use POSIX syntax only |
| `rsync` | `scp -r` | No incremental transfer |
| `journalctl` | `logread` or `dmesg` | BusyBox syslog |
| `ip` | `ifconfig` + `route` | Older networking tools |
| `ss` | `netstat` | BusyBox includes netstat |
| `nproc` | `cat /proc/cpuinfo \| grep -c processor` | Or hardcode `-j2` |
| `free -h` | `free` or `cat /proc/meminfo` | No human-readable flag |
| `df -h` | `df` | No human-readable flag |
| `top -bn1` | `top -n 1` | BusyBox top uses different flags |

When auto-substituting, tell the user what you changed and why.

### 7.4 File Operation Errors

| Error | Handling |
|---|---|
| File not found | Report clearly; offer to create if writing, or suggest `remote-list` to browse |
| Directory not found | Offer `mkdir -p <dir>` |
| Permission denied | Report the exact path and suggest `sudo` or `chmod`; do NOT auto-sudo |
| Disk full | Report `df` output; suggest cleanup |
| Read-only filesystem | Common on embedded devices; suggest remounting rw or using `/tmp` |

---

## 8. Built-in Quick Commands

These are shorthand phrases the user can say. Map them to the appropriate capability + parameters.

| User says | Maps to |
|---|---|
| "connect to remote" / "test connection" | `ssh <args> 'echo ok'` |
| "sync to remote" / "upload" | `remote-sync` local → remote |
| "sync from remote" / "download" | `remote-sync` remote → local |
| "deploy" / "push to device" | `remote-sync` + `deploy` (stop old, start new) |
| "build remotely" / "remote make" | `remote-build` |
| "check remote disk" | `sys-ops` with disk metric |
| "remote memory" | `sys-ops` with memory metric |
| "remote processes" / "what's running" | `sys-ops` with process metric |
| "remote logs" / "check dmesg" | `remote-logs` |
| "pull on remote" | `git-ops` with `git pull` |
| "remote status" | Combination: uptime + disk + memory + processes summary |

---

## 9. Cross-Cutting Rules

1. **Never use password authentication.** The skill only supports key-based auth. If a password prompt appears, abort and instruct the user to set up key auth.
2. **Always show the command.** Every SSH command is displayed in the conversation as `🔧 [REMOTE] $ <command>` before execution.
3. **Respect device type.** Every command is adapted to the `deviceType` profile. Never use GNU-specific flags on a BusyBox device.
4. **Backup before write.** Every file modification creates a `.bak`. No exceptions.
5. **Confirm before danger.** The blocklist is checked on every `remote-exec`. High-risk operations require user confirmation.
6. **Structured results.** Every primitive returns `{ok, stdout, stderr, exitCode, command}` — parse this before presenting to the user.
7. **Idempotent where possible.** `mkdir -p`, `test -f` before operations, atomic `mv` for writes.
8. **Single session, single host.** Though multi-host config is supported, only one host is active at a time. Switching hosts is explicit.
