{
  config,
  lib,
  ...
}:
{
  options.custom.git.enable = lib.mkEnableOption "git configuration";

  config = lib.mkIf config.custom.git.enable {
    programs.gh = {
      enable = true;
      settings.git_protocol = "ssh";
    };

    xdg.configFile."gh/config.yml".force = true;

    programs.git = {
      enable = true;
      signing.format = null;
      settings = {
        user.name = "brancobruyneel";
        user.email = "43569324+brancobruyneel@users.noreply.github.com";
        init.defaultBranch = "main";
        branch.autosetuprebase = "always";
        pull.rebase = true;
        rebase.autoStash = true;
        push.autoSetupRemote = true;
        core.autocrlf = "input";
      };

      ignores = [
        ".DS_Store"
        ".data"
        ".direnv"
        ".envrc"
        ".dir-locals.el"
      ];
    };
  };
}
