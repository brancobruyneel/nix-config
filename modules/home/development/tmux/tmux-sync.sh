#!/usr/bin/env bash

echo "finding projects..."

git=$(find ~/dev ~/work -name .git -type d -prune -exec dirname {} \;)
config=$(find ~/.config -mindepth 1 -maxdepth 1 -type d)

mkdir -p ~/.cache/tmux-dirs/

echo "writing paths to cache..."

printf '%s\n%s\n' "$git" "$config" | sort -u >~/.cache/tmux-dirs/paths

echo "done"
