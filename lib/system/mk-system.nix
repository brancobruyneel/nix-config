{
  inputs,
  system,
  hostname,
  username,
}@args:
let
  inherit (inputs)
    nixpkgs
    home-manager
    agenix
    nur
    ;
in
nixpkgs.lib.nixosSystem {
  modules = [
    {
      networking.hostName = hostname;
      custom.user = username;
      nixpkgs.hostPlatform = system;
      nixpkgs.overlays = [
        agenix.overlays.default
        nur.overlays.default
      ];
    }
    home-manager.nixosModules.home-manager
    agenix.nixosModules.default
    ../../modules/shared.nix
    ../../modules/nixos
    ../../systems/${system}/${hostname}
    (import ./home-manager.nix args)
  ];
}
