---
title: Set up Tailscale
description: Your first time with Tailscale, step by step, on your laptop and on iOS or Android.
---

Tailscale makes a private network, called a tailnet, between your own devices. Whistle uses it so your phone (iPhone or Android) can reach your laptop from anywhere, without opening anything to the internet. You set it up once.

The [install line](/whistle-docs/start/install/) does the laptop part for you and waits while you do the steps below. If your coding agent is helping, it checks each step with you until everything works.

## 1. Sign in on the laptop

When the install line opens Tailscale (on a Mac, its icon appears in the menu bar at the top of the screen), click **Log in** and choose how to sign in.

No account yet? Signing in with Google, Microsoft, GitHub or Apple creates one. It is free for personal use.

On Linux, the install line prints a link instead. Open it in a browser and sign in there.

## 2. Turn on HTTPS certificates

Open the [DNS page of the Tailscale admin console](https://login.tailscale.com/admin/dns). The install line opens it for you.

- **MagicDNS:** on. A new tailnet has it on already.
- **HTTPS Certificates:** click **Enable**.

This gives the laptop a private address ending in `.ts.net` with a real certificate, so the phone's connection is encrypted and trusted. You do it once for your tailnet, not once per laptop.

## 3. Sign in on your phone

Install **Tailscale** from the App Store (iOS) or Google Play (Android), open it, and sign in with **the same account** as the laptop. Allow it to add a VPN configuration when asked, and leave it on.

## 4. Check both are there

The [Machines page](https://login.tailscale.com/admin/machines) lists your laptop and your phone, both connected. On the laptop, `whistle check` shows every Tailscale line with a ✓.

Then [pair your phone](/whistle-docs/start/pair/).

## If something is off

| What you see | What to do |
|---|---|
| The install line asks for a password | Your Mac's login password: macOS asks for it to install Tailscale's network extension. Only an administrator account can give it. |
| Your phone is not on the Machines page | Sign in on your phone with the same account as the laptop. |
| Your phone is listed but not connected | Open Tailscale on your phone and turn it on. |
| `whistle check` says HTTPS certificates are off | Step 2. It takes effect within a minute. |
| A work laptop where Tailscale is managed by your company | Ask your IT team; it may be limited. |
