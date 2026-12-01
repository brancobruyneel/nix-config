{
  inputs,
  system,
  hostname,
  username,
}:
{
  home-manager = {
    backupFileExtension = "backup";
    # An app that rewrites a managed dotfile leaves a stale *.backup behind,
    # which would otherwise abort the next activation that has to back up.
    overwriteBackup = true;
    useGlobalPkgs = true;
    # The root-run nix.gc never prunes the user's own nix profile.
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.${username} = {
      imports = [
        ../../modules/home
        (../../homes + "/${system}/${username}@${hostname}")
      ];
    };
  };
}
