#!/usr/bin/env sh
# Prints fzf --color options matching the current OS appearance.
# Used by zsh's precmd hook and by tmux scripts before invoking fzf-tmux.

appearance=dark
case "$(uname)" in
	Darwin)
		if [ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" != "Dark" ]; then
			appearance=light
		fi
		;;
esac

if [ "$appearance" = "dark" ]; then
	cat <<'EOF'
--color=fg:#abb2bf,bg:-1,hl:#61afef
--color=fg+:#abb2bf,bg+:#2d3139,hl+:#61afef
--color=info:#e5c07b,prompt:#98c379,pointer:#e06c75
--color=marker:#e06c75,spinner:#c678dd,header:#56b6c2
--color=border:#3e4451
EOF
else
	cat <<'EOF'
--color=fg:#383a42,bg:-1,hl:#4078f2
--color=fg+:#383a42,bg+:#d3d3d3,hl+:#4078f2
--color=info:#c18401,prompt:#50a14f,pointer:#d84a3d
--color=marker:#d84a3d,spinner:#a626a4,header:#0070a8
--color=border:#dfdfe0
EOF
fi
