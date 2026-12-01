{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Same expression as in zsh.nix, so both resolve to one store path.
  fzfThemeOpts = pkgs.writeShellScriptBin "fzf-theme-opts" (builtins.readFile ../fzf-theme-opts.sh);

  # Ship each script with what it calls, so they work without the zsh module.
  mkScript =
    name:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        pkgs.fzf
        config.programs.tmux.package
        fzfThemeOpts
      ];
      bashOptions = [ ];
      text = builtins.readFile ./${name}.sh;
    };
in
{
  options.custom.tmux.enable = lib.mkEnableOption "tmux configuration";

  config = lib.mkIf config.custom.tmux.enable {
    home.packages = map mkScript [
      "tmux-sessionizer"
      "tmux-switch-session"
      "tmux-sync"
    ];

    programs.tmux = {
      enable = true;
      shortcut = "a";
      keyMode = "vi";
      terminal = "tmux-256color";
      baseIndex = 1;
      mouse = true;
      focusEvents = true;
      plugins = with pkgs.tmuxPlugins; [
        yank
        resurrect
        {
          plugin = pkgs.tmuxPlugins.mkTmuxPlugin {
            name = "onedark-tmux";
            pluginName = "onedark-theme";
            rtpFilePath = "onedark.tmux";
            src = pkgs.fetchFromGitHub {
              owner = "brancobruyneel";
              repo = "onedark-tmux";
              rev = "a04faaf994d30afaf19525de157063adc01815a3";
              hash = "sha256-uO0SckljSQxnK+LbNoPfItZmQ+kq5Bm9spzSY0Gv9jA=";
            };
          };
          # Must be set BEFORE the plugin's run-shell, otherwise the script
          # defaults to "dark" on fresh tmux startup.
          extraConfig = ''
            set -g @onedark_flavour 'auto'
          '';
        }
      ];
      extraConfig = ''
        set-option -sa terminal-overrides ",xterm*:Tc"
        set-option -g renumber-windows on

        # tmux 3.8 themed defaults: grey popup bg (breaks fzf's bg:-1) and an
        # underlined current window. Restore the pre-3.8 look for onedark.
        set -g popup-style default
        set -g popup-border-style default
        setw -g window-status-current-style default

        # Forward modified keys (Shift+Enter, Ctrl+Enter) to apps that ask
        set -g extended-keys on
        set -g extended-keys-format csi-u

        bind h select-pane -L
        bind j select-pane -D
        bind k select-pane -U
        bind l select-pane -R

        bind < resize-pane -L 10
        bind > resize-pane -R 10
        bind - resize-pane -D 10
        bind + resize-pane -U 10

        bind @ choose-window 'join-pane -h -s "%%"'
        bind C-@ choose-window 'join-pane    -s "%%"'

        bind s run-shell -b tmux-switch-session
        bind f run-shell -b tmux-sessionizer

        bind b set-option status

        bind r source-file ~/.config/tmux/tmux.conf \; display "tmux reloaded"

        bind C-d display-popup -h 80% -w 90% -E "workmux dashboard"
        bind C-t run-shell "workmux sidebar"
        bind C-n run-shell "workmux last-done"
        bind Tab run-shell "workmux last-agent"

        # Image preview, and OSC 9 notifications from agents in background
        # windows ("on" only passes through from visible panes).
        set -g allow-passthrough all
        set -ga update-environment TERM
        set -ga update-environment TERM_PROGRAM

        # Vi copy mode; the yank plugin binds y with the platform's clipboard tool
        bind-key -T copy-mode-vi v send-keys -X begin-selection

        set -g allow-rename on

        # Fix Nix-wrapped binary names in window titles (e.g. .claude-wrapped -> claude)
        set -g automatic-rename-format "#{s/^\\.//;s/-wrapped$//:pane_current_command}"
      '';
    };
  };
}
