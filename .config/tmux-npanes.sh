#!/bin/sh
# Make me N panes, for tmux's Ctrl-a N. Lives in a script, not inline in
# .tmux.conf, because tmux 3.4 mangles "$" inside a { } binding.
#   tmux-npanes.sh <answer> <pane_id> <pane_current_path>
# Answer = a count and/or a layout letter: "4", "4t", "6v", "t" (see .tmux.conf).
i="$1"; pane="$2"; dir="$3"
n=$(printf %s "$i" | tr -cd 0-9)
l=$(printf %s "$i" | tr -d 0-9)
[ -n "$i" ] && [ "$n$l" = "$i" ] || exit 0
case "$l" in
  ""|t) layout=tiled ;;
  v) layout=main-vertical ;;
  h) layout=main-horizontal ;;
  c) layout=even-horizontal ;;
  r) layout=even-vertical ;;
  *) exit 0 ;;
esac
c=$(tmux display -p -t "$pane" '#{window_panes}')
while [ -n "$n" ] && [ "$c" -lt "$n" ]; do
  # Tile between splits so there is always room for the next one.
  tmux split-window -d -t "$pane" -c "$dir" && tmux select-layout -t "$pane" tiled || break
  c=$((c + 1))
done
tmux select-layout -t "$pane" "$layout"
