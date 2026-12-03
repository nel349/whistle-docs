# Runbook: add another Herdr session to the phone

**When to use:** the person runs Herdr sessions by name (`herdr --session work`) and wants them on the phone too. Each named Herdr session needs its own relay.

## Check (read only)

1. `herdr session list` lists the sessions.
2. `whistle check` says, for each running session, whether it has its relay.

## Fix

1. From a pane inside that Herdr session: `whistle pair`. From anywhere else: `whistle pair <session>`. It gives the session its own relay (own folder, ports and key, as a background service), publishes it on the tailnet, and draws a one-use code.
2. On the phone: Whistle, the session switcher, **Add another**, scan.

## Done when

The session's agents appear in Whistle beside the others.

## Rules

- Never stop or restart a running Herdr server: every agent session in it would stop.
- The pairing code rules in https://nel349.github.io/whistle-docs/runbooks/pair-phone.md apply.
