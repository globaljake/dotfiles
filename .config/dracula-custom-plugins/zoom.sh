#!/usr/bin/env bash
# Dracula custom plugin: zoom indicator.
# Outputs a tmux format conditional. Tmux recursively evaluates #(...) output,
# so the conditional is re-evaluated on every status redraw — instant toggle,
# no shell-cache lag.
echo '#{?window_zoomed_flag,🔍,🌍}'
