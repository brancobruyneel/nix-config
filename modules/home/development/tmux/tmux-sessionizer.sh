#!/usr/bin/env bash

FZF_DEFAULT_OPTS="$(fzf-theme-opts)"
export FZF_DEFAULT_OPTS

if [[ -n $TMUX ]]; then
  path=$(fzf-tmux -w 100 -h 30 <~/.cache/tmux-dirs/paths)
else
  path=$(fzf --height=30 --scheme=path <~/.cache/tmux-dirs/paths)
fi

session=$(basename "$path" | tr . _)

if [ -z "$session" ]; then
  exit 0
fi

# Only a session created here gets nvim. `=name:` targets that exact session
# rather than a same-named window in the current one.
tmux new-session -d -c "$path" -s "$session" 2>/dev/null &&
  tmux send-keys -t "=$session:" nvim ENTER

if [[ -n $TMUX ]]; then
  tmux switch-client -t "$session"
  exit 0
fi

tmux attach -t "$session"
