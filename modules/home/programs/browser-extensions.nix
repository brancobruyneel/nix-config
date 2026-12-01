{ pkgs }:
let
  addons = pkgs.nur.repos.rycee.firefox-addons;
in
[
  addons.ublock-origin
  addons.bitwarden
  addons.vimium
  addons.onepassword-password-manager
]
