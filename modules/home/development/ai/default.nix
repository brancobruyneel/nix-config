{
  config,
  lib,
  ...
}:
{
  imports = [
    ./claude-code
    ./opencode
  ];

  options.custom.ai.enable = lib.mkEnableOption "AI coding tools";

  config = lib.mkIf config.custom.ai.enable {
    custom.ai = {
      claude-code.enable = lib.mkDefault true;
      opencode.enable = lib.mkDefault true;
    };
  };
}
