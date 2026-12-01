{
  description = "Nix configuration";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    nvim.url = "github:brancobruyneel/nvim";
    nvim.inputs.nixpkgs.follows = "nixpkgs";

    # Not following nixpkgs on purpose: its packages are cached on cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";
    workmux.url = "github:raine/workmux";
    workmux.inputs.nixpkgs.follows = "nixpkgs";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    claude-plugin-ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    claude-plugin-wiqd = {
      url = "github:microsoft/wiqd";
      flake = false;
    };
    claude-skill-gitlab-ci = {
      url = "git+https://gitlab.com/gitlab-org/ci-cd/gitlab-ci-skill.git";
      flake = false;
    };
  };
  outputs =
    { nixpkgs, ... }@inputs:
    let
      lib = import ./lib;
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    in
    {
      nixosConfigurations.nixos = lib.system.mkSystem {
        inherit inputs;
        system = "x86_64-linux";
        hostname = "nixos";
        username = "branco";
      };

      darwinConfigurations.makboek = lib.system.mkDarwin {
        inherit inputs;
        system = "aarch64-darwin";
        hostname = "makboek";
        username = "branco";
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          go = import ./shells/go.nix { inherit pkgs; };
          rust = import ./shells/rust.nix { inherit pkgs; };
        }
      );
    };
}
