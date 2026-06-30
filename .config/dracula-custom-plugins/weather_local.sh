#!/usr/bin/env bash
# Dracula custom plugin: weather based on the Mac's *real* location.
#
# Why this exists: the built-in dracula `weather` plugin asks wttr.in, which
# only sees your IP and geolocates to your ISP's exit point (often the wrong
# city). This instead reads the Mac's actual CoreLocation fix (CoreLocationCLI)
# and feeds those coordinates to wttr.in, so the location is accurate anywhere.
#
# tmux runs this on every status redraw (status-interval = 1s), so the hot path
# only ever reads cached files. The expensive work (CoreLocation fix + wttr.in
# fetch) is thrown into the background on its own interval and never blocks the
# statusbar.
export LC_ALL=en_US.UTF-8

CACHE="/tmp/.dracula-weather-local"             # rendered output we print
LOC_CACHE="/tmp/.dracula-weather-local-coords"  # "lat,long|City|ST" from CoreLocation
STAMP="/tmp/.dracula-weather-local-stamp"       # last weather-refresh epoch
LOCK="/tmp/.dracula-weather-local.lock"         # prevents overlapping bg refreshes
INTERVAL=1200      # refresh weather every 20 min
LOC_INTERVAL=900   # refresh location every 15 min

CLCLI="/opt/homebrew/bin/CoreLocationCLI"

now=$(date +%s)
last=$(cat "$STAMP" 2>/dev/null || echo 0)

# Hot path: print whatever we have cached, immediately, every redraw.
[ -s "$CACHE" ] && printf '%s' "$(cat "$CACHE")"

# Cold path: if a refresh is due and none is already running, kick one off in
# the background and return right away.
if (( now - last >= INTERVAL )); then
  if mkdir "$LOCK" 2>/dev/null; then
    # Stamp immediately so we don't re-trigger every second while bg job runs.
    printf '%s' "$now" > "$STAMP"
    (
      trap 'rmdir "$LOCK" 2>/dev/null' EXIT

      # Refresh coordinates on their own (slower) interval.
      loc_last=$(stat -f %m "$LOC_CACHE" 2>/dev/null || echo 0)
      if [ ! -s "$LOC_CACHE" ] || (( now - loc_last >= LOC_INTERVAL )); then
        c=$("$CLCLI" -once -f "%latitude,%longitude|%locality|%administrativeArea" 2>/dev/null)
        [ -n "$c" ] && printf '%s' "$c" > "$LOC_CACHE"
      fi

      IFS='|' read -r coords city state < "$LOC_CACHE" 2>/dev/null
      [ -z "$coords" ] && exit 0

      resp=$(curl -L --silent --fail --max-time 5 "https://wttr.in/${coords}?format=%C:%t&u" 2>/dev/null)
      [ -z "$resp" ] && exit 0

      cond=${resp%%:*}
      temp=${resp#*:}
      temp=${temp/+/}

      lc=$(printf '%s' "$cond" | tr '[:upper:]' '[:lower:]')
      case "$lc" in
        *snow*)                       icon='❄' ;;
        *rain*|*shower*|*drizzle*)    icon='☂' ;;
        *overcast*|*cloud*|*fog*|*mist*) icon='☁' ;;
        *)                            icon='☀' ;;
      esac

      loc="$city"
      [ -n "$state" ] && loc="$city, $state"

      printf '%s %s %s' "$icon" "$temp" "$loc" > "$CACHE"
    ) >/dev/null 2>&1 &
  fi
fi
