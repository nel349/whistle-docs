---
title: Windows (WSL2)
description: Run Herdr, the relay and your agents inside Ubuntu on WSL2.
---

On Windows 10 (build 19041 or later) or Windows 11, Whistle's laptop side runs inside Ubuntu on WSL2. Set WSL2 up once, then follow [Install on the laptop](/whistle-docs/start/install/) inside Ubuntu.

## 1. Install Ubuntu on WSL2

In PowerShell:

```powershell
wsl --install -d Ubuntu
```

## 2. Turn on systemd

The relay runs as a background service, which needs systemd. Inside Ubuntu, put this in `/etc/wsl.conf`:

```ini
[boot]
systemd=true
```

## 3. Choose how Tailscale reaches WSL2

**Windows 11: mirrored networking (recommended).** Use the Windows Tailscale app, and let WSL2 share the Windows network. In `%USERPROFILE%\.wslconfig`:

```ini
[wsl2]
networkingMode=mirrored
```

**Windows 10, or without mirrored networking:** install Tailscale inside Ubuntu instead, as [Install on the laptop](/whistle-docs/start/install/) shows for Linux.

Then restart WSL2 once, from PowerShell:

```powershell
wsl --shutdown
```

## 4. Install inside Ubuntu

Open Ubuntu and follow [Install on the laptop](/whistle-docs/start/install/). Herdr's installer needs `curl`; if it is missing: `sudo apt-get update && sudo apt-get install -y curl`.

## Keeping it running while you are away

Windows stops an idle WSL2 shortly after its last window closes, and your agents stop with it.

- Inside Ubuntu, run `sudo loginctl enable-linger $USER` once, so background services keep running.
- In Windows' power settings, keep the laptop from sleeping while it is plugged in.
- Keep your projects on the Linux side (`~/dev/...`), not under `/mnt/c/`, for speed.
