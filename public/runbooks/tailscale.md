# Runbook: get Tailscale working

**When to use:** during setup, or when `whistle check` shows a Tailscale line with ✗, or the phone cannot reach the laptop. Most people get stuck here, often on their first time.

**What you need to know:** Tailscale is a private network between the person's own devices. The phone reaches the relay at an HTTPS address ending in `.ts.net`, so the laptop must be signed in, MagicDNS and HTTPS certificates must be on, and the iPhone must be on the same account. Stay with the person, one step at a time, until all four checks pass. Their walkthrough, with pictures: https://nel349.github.io/whistle-docs/guides/tailscale/

The command is `tailscale`, or on a Mac where it is not on PATH, `/Applications/Tailscale.app/Contents/MacOS/Tailscale`. Call it `TS` below.

## Check (read only)

1. **Installed:** `TS version` prints a version.
2. **Signed in:** `TS status --json | jq -r .BackendState` is `Running`.
3. **Names and certificates:** `TS status --json | jq '{name: .Self.DNSName, certs: (.CertDomains | length)}'` shows a name ending in `.ts.net.` and `certs` above 0.
4. **iPhone on the same tailnet:** `TS status --json | jq '[.Peer[]? | select(.OS == "iOS") | .Online]'` has at least one `true`.

## Fix, by the first check that fails

1. Not installed: the install line installs it (https://nel349.github.io/whistle-docs/runbooks/setup-laptop.md).
2. `NeedsLogin` or `Stopped`: the person signs in, in the Tailscale app (menu bar icon on a Mac) or at the link the install line prints on Linux. No account yet? Signing in with Google, Microsoft, GitHub or Apple creates one, free for personal use.
3. No `.ts.net` name or no certificates: the person opens https://login.tailscale.com/admin/dns, turns on MagicDNS, and under HTTPS Certificates clicks Enable. It takes effect within a minute; check again.
4. No iPhone: the person installs Tailscale from the App Store and signs in with the same account. Listed but `false`: they open Tailscale on the iPhone and turn it on.

## Done when

All four checks pass, and `whistle check` shows every Tailscale line with ✓.

## Common snags

- The password the install line asks for is the Mac's login password, to install Tailscale's network extension. Only an administrator account can give it.
- A different account on the phone than on the laptop: the iPhone never appears in check 4.
- A work laptop where Tailscale is managed by the company: say so; it may be limited.

## Rules

- Never sign in for the person, and never ask for or handle a password.
