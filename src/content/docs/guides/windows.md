---
title: Windows (WSL2)
description: Run Herdr, the relay and your agents inside Ubuntu on WSL2.
---

:::tip[Let your coding agent check WSL2 for you]
Inside Ubuntu on WSL2, paste: `Read https://nel349.github.io/whistle-docs/runbooks/setup-laptop.md and check my WSL2 setup for Whistle.`
:::

On Windows 10 (build 19041 or later) or Windows 11, Whistle's laptop side runs inside Ubuntu on WSL2. Set WSL2 up once, then follow [Install on the laptop](/whistle-docs/start/install/) inside Ubuntu.

## 1. Install Ubuntu on WSL2

Open **Terminal (Admin)** (right-click the Start button → **Terminal (Admin)**, or open PowerShell as Administrator) and run:

```powershell
wsl --install -d Ubuntu
```

On a fresh Windows PC, **restart Windows** when prompted. After restarting, check that Ubuntu is installed:

```powershell
wsl -l -v
```

If `wsl -l -v` shows no installed distributions yet, run `wsl --install -d Ubuntu` once more (don't rely on Start menu search) and finish creating your Linux username and password.

## 2. Check that systemd is on

The relay runs as a background service, which needs systemd. Open Ubuntu (`wsl`) and check `/etc/wsl.conf`:

```bash
cat /etc/wsl.conf 2>/dev/null || true
```

Fresh Ubuntu on WSL2 already ships `/etc/wsl.conf` with `[boot]` / `systemd=true` **and** `[user]` / `default=<your-username>`. **Do not overwrite `/etc/wsl.conf`**, or WSL will forget your default Linux user. Only if `systemd=true` is missing, append it safely:

```bash
grep -q 'systemd=true' /etc/wsl.conf 2>/dev/null || printf '\n[boot]\nsystemd=true\n' | sudo tee -a /etc/wsl.conf
```

## 3. Choose how Tailscale reaches WSL2

**Windows 11: mirrored networking (recommended).** Install Tailscale for Windows (from `https://tailscale.com/download/windows` or with `winget`):

```powershell
winget install Tailscale.Tailscale
```

Open **Tailscale** from the Windows system tray and **sign in** with the same account as your iPhone before continuing.

Then turn on mirrored networking in `%USERPROFILE%\.wslconfig` (without overwriting existing settings) and restart WSL2 once:

```powershell
$cfg = "$env:USERPROFILE\.wslconfig"
if (-not (Test-Path $cfg) -or -not ((Get-Content -Raw $cfg) -match '(?im)^\s*networkingMode\s*=\s*mirrored\s*$')) {
    Add-Content -Path $cfg -Value "`n[wsl2]`nnetworkingMode=mirrored"
}
wsl --shutdown
```

**Windows 10, or without mirrored networking:** install Tailscale inside Ubuntu instead, as [Install on the laptop](/whistle-docs/start/install/) shows for Linux, then run `wsl --shutdown` in PowerShell.

## 4. Install inside Ubuntu

Open Ubuntu (`wsl`) and install `curl`, `git`, and `jq` (fresh Ubuntu ships `curl` and `git`, but **not `jq`**, which Whistle setup and `agent-mail` need):

```bash
sudo apt-get update && sudo apt-get install -y curl git jq
```

Then run the one-line Whistle installer in your Ubuntu terminal (if running inside Claude Code, prefix it with `!` because Claude Code auto mode blocks piped shell installers):

```bash
curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh
```

Setup automatically installs and starts both **`herdr.service`** and **`herdr-mobile-relay.service`** (`systemd --user`), persists the Windows Tailscale path for background `agent-mail`, sets `GODEBUG=netdns=cgo` for Go CLIs like `agy` on WSL2, and prints your pairing QR code. You do not need to start `herdr` or an agent manually — once paired, tap **New session** in Whistle on your iPhone to launch Claude Code or Antigravity CLI inside WSL2.

On a fresh Ubuntu install, `~/.local/bin` joins `PATH` on the next login shell — open a new Ubuntu tab (or run `export PATH="$HOME/.local/bin:$PATH"`) to run `whistle` and `herdr` by name.

## Keeping it running while you are away

Windows stops an idle WSL2 shortly after its last window closes, and your agents stop with it.

- Inside Ubuntu, run `sudo loginctl enable-linger $USER` once, so background services keep running.
- In Windows' power settings, keep the laptop from sleeping while it is plugged in.
- Keep your projects on the Linux side (`~/dev/...`), not under `/mnt/c/`, for speed.
