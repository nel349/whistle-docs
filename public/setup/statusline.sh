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
  def reset_ts(o):
    if (o.resets_at | type) == "number" then o.resets_at
    elif (o.reset_in_seconds | type) == "number" then (now + o.reset_in_seconds)
    elif (o.reset_time | type) == "string" then (try (o.reset_time | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601) catch null)
    else null end;
  def used_pct(o):
    if (o.used_percentage | type) == "number" then o.used_percentage
    elif (o.remaining_fraction | type) == "number" then ((1 - o.remaining_fraction) * 100)
    else null end;
  def agy_buckets:
    if (.quota | type) != "object" then []
    elif (.quota.remaining_fraction != null or .quota.used_percentage != null) then [{key: "week", value: .quota}]
    else (.quota | to_entries | map(select((.value | type) == "object" and .value.disabled != true)))
    end;
  def agy_pick(re):
    [agy_buckets[]
      | select(.key | test(re; "i"))
      | {u: used_pct(.value), t: reset_ts(.value)}
      | select(.u != null and .t != null)]
    | sort_by(.u) | last // empty;
  [
    (.context_window | select(. != null and .used_percentage != null)
      | (.context_window_size // .size // .max_tokens) as $sz
      | if $sz != null then "context \(pct(.used_percentage)) of \(size($sz))" else "context \(pct(.used_percentage))" end),
    (.rate_limits.five_hour | select(. != null and .used_percentage != null and (.resets_at | type == "number"))
      | "5h \(pct(.used_percentage)) resets \(at(.resets_at))"),
    (.rate_limits.seven_day | select(. != null and .used_percentage != null and (.resets_at | type == "number"))
      | "week \(pct(.used_percentage)) resets \(day(.resets_at))"),
    (if .rate_limits.five_hour == null then (agy_pick("5h|five|session|hour") | "5h \(pct(.u)) resets \(at(.t))") else empty end),
    (if .rate_limits.seven_day == null then (agy_pick("week|7d|seven") | "week \(pct(.u)) resets \(day(.t))") else empty end)
  ] | join(" · ")
' <<<"$input"
