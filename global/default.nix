# This is a NixOS module, you cannot use this as a standalone file.
# Other files may be though, but things that starts with {...}: most definitely aren't.
#
# 2026-12-11: frankly, most of the files in this repo are nixos module files. the one exception is utils.nix.
#             basically, you can ignore that text and treat everything as nixos modules.
{ inputs, ... }:
{
  imports = [
    ./core.nix
    ./gensokyo
    ./programs
    ./sops.nix
    ./disk.nix

    ./home.nix
    ../users

    ./gui

    inputs.arion.nixosModules.arion
    inputs.sops-nix.nixosModules.sops
    inputs.catppuccin.nixosModules.catppuccin
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.hjem.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-index-database.nixosModules.nix-index
    inputs.impermanence.nixosModules.default
    inputs.disko.nixosModules.default
    inputs.nixvim.nixosModules.default
  ];
}
