{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.custom.zsh.enable = lib.mkEnableOption "zsh configuration";

  config = lib.mkIf config.custom.zsh.enable {
    home.sessionPath = [
      "$HOME/.cargo/bin"
      "$HOME/.local/bin"
      "$HOME/.npm-global/bin"
    ];

    home.packages = [
      (pkgs.writeShellScriptBin "fzf-theme-opts" (builtins.readFile ./fzf-theme-opts.sh))
    ];

    programs = {
      zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
        shellAliases = {
          clanker = "opencode";
          oc = "opencode";
          wm = "workmux";
          wma = "workmux add";
          wmm = "workmux merge";
          wml = "workmux list";
          wmr = "workmux remove";

          gd = "git diff";
          gdc = "git diff --cached";
          gs = "git status --short";
          ga = "git add -vu";
          gA = "git add -vA";
          gc = "git commit";
          gcm = "git commit -m";
          gca = "git commit -a";
          gcam = "git commit -am";
          gco = "git checkout";
          gcob = "git checkout -b";
          gp = "git pull";
          gpp = "git pull && git push";

          gl = "git log --graph --abbrev-commit --decorate --date=relative --format=format:\"%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)\" --all";

          v = "nvim";

          sd = "sudo shutdown -h now";
          rb = "sudo shutdown -r now";

          ls = "eza";

          grep = "grep --color=auto";
          diff = "diff --color=auto";

          ".." = "cd ..";
          "..." = "cd ../..";
          "...." = "cd ../../..";

          f = "y"; # yazi

          t = "tmux new -s";
          ta = "tmux at";
          tk = "pkill tmux";
          tls = "tmux ls";
          tsd = "tmux-sync";

          dps = "docker ps --format \"table {{ .ID }}\t{{.Names}}\t{{.Status}}\t{{.Ports}}\"";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          drb = "sudo darwin-rebuild switch --flake ~/.config/nix";
          # Rex ships its CLI inside the app bundle, not on PATH
          rex = "\"$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex\"";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          nrb = "sudo nixos-rebuild switch --flake ~/.config/nix";
        };

        history = {
          path = "$HOME/.zsh_history";
          ignoreDups = true;
        };

        initContent = lib.mkBefore ''
          bindkey -v
          bindkey -v '^?' backward-delete-char
          autoload edit-command-line; zle -N edit-command-line
          bindkey -M vicmd v edit-command-line

          bindkey -s '^f' 'tmux-sessionizer\n'

          # Re-read on every prompt so fzf follows the OS appearance.
          _fzf_theme_sync() {
            export FZF_DEFAULT_OPTS="$(fzf-theme-opts)"
          }
          autoload -Uz add-zsh-hook
          add-zsh-hook precmd _fzf_theme_sync
          _fzf_theme_sync
        '';
      };

      fzf.enable = true;

      starship.enable = true;
    };
  };
}
