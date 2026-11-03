#!/usr/bin/env bash
# Save tmux sessions before shutdown via resurrect.
RESURRECT_SAVE="$HOME/.tmux/plugins/tmux-resurrect/scripts/save.sh"
if [ -x "$RESURRECT_SAVE" ] && tmux list-sessions &>/dev/null; then
    "$RESURRECT_SAVE" quiet
    sleep 1
fi
/usr/bin/tmux kill-server 2>/dev/null || true
