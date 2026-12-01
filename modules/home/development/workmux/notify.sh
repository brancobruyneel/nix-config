#!/usr/bin/env bash
# Notify when Claude finishes, unless the agent's tmux window is active AND
# the terminal hosting it is the focused window in aerospace. Uses
# terminal-notifier so notification permissions live in a stable row in
# System Settings (osascript routes through Script Editor, which macOS
# resets on every update).

CLIENT_PID=""
WINDOW_ACTIVE=""
SESSION_ATTACHED=""
FOCUSED_PID=""
TERM_PID=""
if [ -n "$TMUX" ] && [ -n "$TMUX_PANE" ]; then
  WINDOW_ACTIVE=$(tmux display-message -p -t "$TMUX_PANE" '#{window_active}' 2>/dev/null)
  SESSION_ATTACHED=$(tmux display-message -p -t "$TMUX_PANE" '#{session_attached}' 2>/dev/null)
  CLIENT_PID=$(tmux display-message -p -t "$TMUX_PANE" '#{client_pid}' 2>/dev/null)
  if command -v aerospace >/dev/null 2>&1 && [ -n "$CLIENT_PID" ]; then
    FOCUSED_PID=$(aerospace list-windows --focused --format '%{app-pid}' 2>/dev/null | head -1)
    WIN_LIST=$(aerospace list-windows --all --format '%{app-pid}' 2>/dev/null)
    p=$CLIENT_PID
    while [ -n "$p" ] && [ "$p" -gt 1 ] 2>/dev/null; do
      if printf '%s\n' "$WIN_LIST" | grep -qx "$p"; then
        TERM_PID="$p"
        break
      fi
      p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
    done
  fi
fi

# Skip only with positive evidence the user is looking at this pane: a client
# is attached to the session, the agent window is selected, and the hosting
# terminal is the OS-focused window. Any missing signal => notify.
skip=0
if [ -n "$SESSION_ATTACHED" ] && [ "$SESSION_ATTACHED" != "0" ] \
  && [ "$WINDOW_ACTIVE" = "1" ] \
  && [ -n "$TERM_PID" ] && [ -n "$FOCUSED_PID" ] \
  && [ "$TERM_PID" = "$FOCUSED_PID" ]; then
  skip=1
fi
[ "$skip" = "1" ] && exit 0

INPUT=""
if [ ! -t 0 ]; then
  INPUT=$(@timeout@ 0.5 cat 2>/dev/null || true)
fi
MESSAGE=$(printf '%s' "$INPUT" | @jq@ -r '.message // empty' 2>/dev/null)
if [ -z "$MESSAGE" ]; then
  MESSAGE="Agent finished"
fi

@terminal-notifier@ \
  -title clanker \
  -subtitle "$(basename "$PWD")" \
  -message "$MESSAGE" \
  -sound Frog \
  </dev/null >/dev/null 2>&1 &
disown
exit 0
