{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.custom.workmux;
  yaml = pkgs.formats.yaml { };

  notifyScript = pkgs.writeShellScript "claude-notify" (
    builtins.replaceStrings
      [ "@terminal-notifier@" "@jq@" "@timeout@" ]
      [
        "${pkgs.terminal-notifier}/bin/terminal-notifier"
        "${pkgs.jq}/bin/jq"
        "${pkgs.coreutils}/bin/timeout"
      ]
      (builtins.readFile ./notify.sh)
  );

  workmuxPackage =
    inputs.workmux.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
      (_: {
        doCheck = false;
      });
in
{
  options.custom.workmux = {
    enable = lib.mkEnableOption "workmux";

    settings = lib.mkOption {
      inherit (yaml) type;
      default = { };
      description = "Contents of workmux's config.yaml.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ workmuxPackage ];

    custom.workmux.settings = {
      agent = "opencode";
      merge_strategy = "rebase";
      nerdfont = true;
      mode = "session";

      worktree_dir = ".claude";

      windows = [
        {
          name = "editor";
          panes = [
            {
              command = "nvim";
              focus = true;
            }
          ];
        }
        {
          name = "clanker";
          panes = [ { command = "<agent>"; } ];
        }
      ];

      sidebar = {
        width = 40;
        layout = "tiles";
      };

      dashboard.preview_size = 50;

      # New worktrees are clean checkouts, so gitignored node_modules must be
      # copied in. Patterns are globbed from the repo root and ones that match
      # nothing are skipped. List monorepo package dirs by name: a bare
      # `**/node_modules` also matches the nested node_modules inside each
      # package and recopies them.
      files.copy = [ "node_modules" ];
    };

    xdg.configFile."workmux/config.yaml".source = yaml.generate "workmux-config.yaml" cfg.settings;

    xdg.configFile."opencode/plugins/workmux-status" = lib.mkIf config.custom.ai.opencode.enable {
      source = "${inputs.workmux}/resources/opencode/v2/workmux-status";
      recursive = true;
    };
    programs.opencode.skills = lib.mkIf config.custom.ai.opencode.enable "${inputs.workmux}/skills";

    programs.claude-code.settings.hooks = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      Notification = [
        {
          matcher = "";
          hooks = [
            {
              type = "command";
              command = "${notifyScript}";
            }
          ];
        }
      ];
      Stop = [
        {
          matcher = "";
          hooks = [
            {
              type = "command";
              command = "${notifyScript}";
            }
          ];
        }
      ];
    };
  };
}
