{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  rule = action: resource: effect: { inherit action resource effect; };
in
{
  options.custom.ai.opencode.enable = lib.mkEnableOption "opencode";

  config = lib.mkIf config.custom.ai.opencode.enable {
    programs.opencode = {
      enable = true;
      package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.opencode2.overrideAttrs {
        postInstall = "ln -s opencode2 $out/bin/opencode";
      };

      # Text rather than a path, so other flakes can append to it.
      context = builtins.readFile ../tools/base.md;
      themes.base46-onedark = import ./theme.nix;

      agents.wiqd = "${inputs.claude-plugin-wiqd}/plugins/wiqd/agents/wiqd.agent.md";

      settings = {
        update = "disable";

        # Last match wins.
        permissions = [
          (rule "shell" "git push *" "ask")
          (rule "read" "*.env" "deny")
          (rule "read" "*.env.*" "deny")
          (rule "read" "*.env.example" "allow")
        ];

        plugins = [ "@mohak34/opencode-notifier@1.1.2" ];
      };

      cli = {
        theme = {
          name = "base46-onedark";
          mode = "system";
        };

        keybinds = {
          "session.half.page.up" = "ctrl+u";
          "session.half.page.down" = "ctrl+d";
          "session.page.up" = "pageup";
          "session.page.down" = "pagedown";
          "session.line.up" = "none";
          "session.line.down" = "none";
          "session.first" = "ctrl+g,home";
          "session.last" = "end";

          "app.exit" = "ctrl+c,<leader>q";
          "input.delete" = "delete,shift+delete";
          "input.delete.to.line.start" = "none";
        };

        plugins = [
          "-opencode.notifications"
          {
            package = "vimcode@git+https://github.com/oribarilan/vimcode.git#v0.19.2";
            options.modeIndicator = "none";
          }
        ];
      };
    };

    xdg.configFile = {
      "opencode/cli.json".force = true;

      "opencode/opencode-notifier.json".text = builtins.toJSON {
        notificationSystem = "ghostty";
        suppressGhosttySound = true;
      };
    };
  };
}
