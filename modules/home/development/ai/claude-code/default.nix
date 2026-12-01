{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    ;

  cfg = config.custom.ai.claude-code;

  statusLineScript = pkgs.writeShellApplication {
    name = "claude-statusline";
    runtimeInputs = with pkgs; [
      jq
      git
      bash
    ];
    runtimeEnv.PONYTAIL_STATUSLINE = "${inputs.claude-plugin-ponytail}/hooks/ponytail-statusline.sh";
    text = builtins.readFile ./statusline.sh;
  };
in
{
  imports = [
    ./permissions.nix
  ];

  options.custom.ai.claude-code.enable = mkEnableOption "Claude Code CLI tool";

  config = mkIf cfg.enable {
    programs.claude-code = {
      enable = true;

      package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;

      plugins = {
        ponytail = inputs.claude-plugin-ponytail;
        inherit (inputs) workmux;
        wiqd = "${inputs.claude-plugin-wiqd}/plugins/wiqd";
      };

      skills =
        lib.mapAttrs (name: _: ../tools/skills + "/${name}") (builtins.readDir ../tools/skills)
        // {
          gitlab-ci-skill = "${inputs.claude-skill-gitlab-ci}";
        };
      # Text rather than a path, so other flakes can append to it.
      context = builtins.readFile ../tools/base.md;

      mcpServers = {
        drawio = {
          type = "stdio";
          command = "npx";
          args = [
            "-y"
            "@next-ai-drawio/mcp-server@0.2.1"
          ];
        };
      };

      settings = {
        editorMode = "vim";
        theme = "auto";
        effortLevel = "high";
        preferredNotifChannel = "notifications_disabled";

        tui = "fullscreen";

        autoMode = {
          environment = [
            "Nix-Managed Machine: This machine is configured entirely through Nix (nix-darwin or NixOS, plus home-manager) from the flake in ~/.config/nix. Editing modules there and running `nix build`, `nix flake check`, or `nix eval` is ordinary local work. Paths under /nix/store are read-only by design; a failed write there is a configuration mistake to fix in a module, not something to force. Packages are never installed with brew or apt; one-off tools run via `nix run nixpkgs#<pkg>`."
            "Generated Dotfiles: ~/.claude/settings.json is a writable copy that every switch resets from the claude-code module under ~/.config/nix/modules/home/development/ai/, and other generated dotfiles are read-only symlinks into /nix/store. Lasting changes belong in the matching module; editing the files themselves is not routine work."
            "Session Tooling: `workmux` manages tmux sessions and git worktrees, so it legitimately touches paths outside the current working directory. The bash sandbox is disabled in this configuration, so commands run with the user's own privileges."
          ];
        };

        attribution = false;

        statusLine = {
          type = "command";
          command = lib.getExe statusLineScript;
          padding = 0;
        };
      };
    };

    home = {
      packages = [ pkgs.nodejs_26 ];

      file."${config.programs.claude-code.configDir}/settings.json".enable = false;
      activation.claudeCodeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run install -Dm644 ${
          config.home.file."${config.programs.claude-code.configDir}/settings.json".source
        } "${config.programs.claude-code.configDir}/settings.json"
      '';
    };
  };
}
