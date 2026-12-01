{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.nvim.homeModule
  ];

  options.custom.neovim.enable = lib.mkEnableOption "neovim";

  config = lib.mkIf config.custom.neovim.enable {
    nvim = {
      enable = true;
    };

    # Edit the Lua in ~/.config/nvim live instead of using the bundled copy.
    home.sessionVariables.NVIM_UNWRAP = "1";
  };
}
