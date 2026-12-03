#!/usr/bin/env bash
# Claude Code's status line for Whistle: how full this session's context is, and how much of the
# plan's 5-hour and weekly limits is used, with when each resets. Claude Code hands these to a
# status line script on stdin; nothing else on the laptop knows them, so the phone reads this line
# off the session's screen. It prints only those numbers: never a path, a name or a key.
#
# Set in each Claude config folder's settings.json as
#   "statusLine": {"type": "command", "command": "<this file>"}
# The words are fixed, because the phone reads them: "context N% of SIZE", "5h N% resets T",
# "week N% resets D T". Anything the input lacks is left out, never guessed.
set -euo pipefail
input=$(cat)
jq -r '
  def size(n): if n >= 1000000 then "\(n / 1000000 | floor)M" elif n >= 1000 then "\(n / 1000 | floor)K" else "\(n)" end;
  def pct(p): "\(p | round)%";
  def at(t): (t | localtime | strftime("%-I:%M %p"));
  def day(t): (t | localtime | strftime("%a %-I:%M %p"));
  [
    (.context_window | select(. != null and .used_percentage != null)
      | "context \(pct(.used_percentage)) of \(size(.context_window_size))"),
    (.rate_limits.five_hour | select(. != null)
      | "5h \(pct(.used_percentage)) resets \(at(.resets_at))"),
    (.rate_limits.seven_day | select(. != null)
      | "week \(pct(.used_percentage)) resets \(day(.resets_at))")
  ] | join(" · ")
' <<<"$input"
