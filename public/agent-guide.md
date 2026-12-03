# Setting up Whistle: a guide for coding agents

You are helping a person connect the coding agents on this laptop to Whistle, an iPhone app. Follow these steps in order, run the commands yourself where you can, and tell the person plainly what you did and what they must do. Human docs: https://nel349.github.io/whistle-docs/

## What Whistle needs

- Herdr 0.7.5 or newer (the terminal the agents run in): https://herdr.dev
- Tailscale on the laptop and on the iPhone, signed in to the same tailnet, with MagicDNS and HTTPS certificates on.
- The relay, herdr-mobile-relay, installed as a Herdr plugin from `nel349/herdr-mobile-relay`.
- The `whistle` command.
- The Whistle app on the iPhone (private TestFlight beta).

Supported: macOS, Linux, and Windows only inside WSL2 (Ubuntu). On Windows, run everything inside WSL2.

## Steps

1. Check what is there: `herdr --version`, `tailscale status`, `command -v whistle`.
2. If Herdr is missing: `curl -fsSL https://herdr.dev/install.sh | sh`
3. If Tailscale is missing or signed out, tell the person. On a Mac they install the app from https://tailscale.com/download and sign in themselves. On Linux or WSL2: `curl -fsSL https://tailscale.com/install.sh | sh`, then `sudo tailscale up` (the person signs in through the link it prints), then `sudo tailscale set --operator=$USER`. Signing in is the person's step; never try to do it for them.
4. Install the relay: `herdr plugin install nel349/herdr-mobile-relay`. Its setup menu is interactive: tell the person to choose **Always on Tailscale** and keep the offered port.
5. Install the whistle command: `curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh`. If `~/.local/bin` is not on PATH, use `~/.local/bin/whistle`.
6. Run `whistle setup`. Report what it found and changed. If it lists something only the person can do, say it in one line each.
7. Pair the phone:
   - For the main Herdr session: `herdr plugin action invoke setup-link --plugin herdr-mobile-relay.events`
   - For a named Herdr session: `whistle pair <session>`, or `whistle pair` from a pane inside it. On Linux and WSL2 it draws the code in the terminal; do not copy or repeat it, and if it prints a link instead, tell the person to open it on the phone without repeating it yourself.
   Then tell the person: open Whistle and point the camera at the code on the laptop's screen (for another session: session switcher, then **Add another**). The code works once, within 10 minutes; run the command again for a fresh one.

## Rules for you

- Never print, copy, paste, log or read back the pairing link or any relay token. The code on the laptop's screen is the only place it belongs. If a command prints the link, do not repeat it.
- Never stop or restart a running Herdr server: every agent session in it would stop.
- Do not invent commands or flags. If something here does not match what you see, say so and point the person to https://nel349.github.io/whistle-docs/help/troubleshooting/
- `whistle check` only looks and changes nothing; use it to confirm the result.
