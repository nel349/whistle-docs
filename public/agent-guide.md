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

1. Tell the person the Tailscale steps that are theirs: signing in when the install line asks (in the Tailscale app on a Mac, at a printed link on Linux), and turning on MagicDNS and HTTPS certificates once at https://login.tailscale.com/admin/dns. The install line installs Tailscale itself. Signing in is the person's step; never try to do it for them.
2. Do not run the install line yourself. Its questions (the person's password, a Tailscale sign-in, one confirmation) would be hidden inside your tool, so run by you it asks nothing and only reports. Ask the person to open their own terminal app (Terminal or iTerm on a Mac, not a terminal inside you or your editor) and run: `curl -fsSL https://nel349.github.io/whistle-docs/install.sh | sh`. It installs the `whistle` command, Herdr, the relay and Tailscale if missing, starts the relay on Tailscale, and ends with the pairing code.
3. If it ended with things still to do, read them back to the person one line each; once they are done, the same line runs again.
4. Stay with the person through Tailscale (next section) until all four checks pass. Confirm with `whistle check`, which only looks. You can run that one yourself.
5. Then tell the person: open Whistle and point the camera at the code on the laptop's screen. The code works once, within 10 minutes; `whistle setup --pair` shows a fresh one.
6. For a named Herdr session (`herdr --session work`): `whistle pair <session>`, or `whistle pair` from a pane inside it; on the phone, session switcher, then **Add another**.

## Stay with the person until Tailscale works

Tailscale is where most people get stuck, often because it is their first time. Do not hand over a list and leave: go one step at a time, check each step yourself with the read-only commands below, say in one line what you see and what the person does next, and keep going until all four checks pass. Full walkthrough for the person, with pictures: https://nel349.github.io/whistle-docs/guides/tailscale/

The Tailscale command is `tailscale`, or on a Mac where it is not on PATH, `/Applications/Tailscale.app/Contents/MacOS/Tailscale`. Call it `TS` below. All four checks only read:

1. **Installed:** `TS version` prints a version. If not, the install line installs it (from the person's own terminal).
2. **Signed in:** `TS status --json | jq -r .BackendState` is `Running`. `NeedsLogin` or `Stopped`: the person signs in, in the Tailscale app (menu bar icon on a Mac) or at the link the install line prints on Linux. No account yet? Signing in with Google, Microsoft, GitHub or Apple creates one, free for personal use.
3. **Names and certificates:** `TS status --json | jq '{name: .Self.DNSName, certs: (.CertDomains | length)}'` shows a name ending in `.ts.net.` and `certs` above 0. If not, the person opens https://login.tailscale.com/admin/dns, turns on MagicDNS, and under HTTPS Certificates clicks Enable. It takes effect within a minute; check again.
4. **The iPhone is on the same tailnet:** `TS status --json | jq '[.Peer[]? | select(.OS == "iOS") | .Online]'` has at least one `true`. If it is empty, the person installs Tailscale from the App Store on the iPhone and signs in with the same account as the laptop; if only `false`, they open Tailscale on the iPhone and turn it on.

When all four pass, `whistle check` should show every Tailscale line with a ✓. Then go on to pairing.

Common snags:

- The password the install line asks for is the Mac's login password, for installing Tailscale's network extension. Only an administrator account can give it. Never ask the person to tell you a password.
- Signed in with a different account on the phone than on the laptop: the iPhone will not appear in check 4. Sign out on one and in with the same account.
- On a work laptop, Tailscale may be managed by the company and limited; say so, and suggest a personal tailnet only if the person's employer allows it.

## Rules for you

- Never sign in to Tailscale for the person, and never ask for or handle their password.
- Never print, copy, paste, log or read back the pairing link or any relay token. The code on the laptop's screen is the only place it belongs. If a command prints the link, do not repeat it.
- Never stop or restart a running Herdr server: every agent session in it would stop.
- Do not invent commands or flags. If something here does not match what you see, say so and point the person to https://nel349.github.io/whistle-docs/help/troubleshooting/
- `whistle check` only looks and changes nothing; use it to confirm the result.
