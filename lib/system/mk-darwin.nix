{
  inputs,
  system,
  hostname,
  username,
}@args:
let
  inherit (inputs)
    nix-darwin
    home-manager
    agenix
    nur
    nix-homebrew
    ;
in
nix-darwin.lib.darwinSystem {
  modules = [
    {
      networking.localHostName = hostname;
      custom.user = username;
      nixpkgs.hostPlatform = system;
      nixpkgs.overlays = [
        agenix.overlays.default
        nur.overlays.default
      ];
    }
    home-manager.darwinModules.home-manager
    nix-homebrew.darwinModules.nix-homebrew
    agenix.darwinModules.default
    ../../modules/shared.nix
    ../../modules/darwin
    ../../systems/${system}/${hostname}
    (import ./home-manager.nix args)
  ];
}
