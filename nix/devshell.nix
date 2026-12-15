{
  pkgs,
  inputs,
  system,
  ...
}:
{
  default = pkgs.mkShellNoCC {
    packages = with pkgs; [
      nixVersions.latest

      nixos-rebuild
      just-lsp
      nixfmt
      compose2nix

      age # needed for tagpq interop
      age-plugin-yubikey

      (inputs.nixpkgs-unstable.legacyPackages.${system}.python3.withPackages (
        p: with p; [
          ipython
          requests
          icalendar
        ]
      ))
      inputs.nixpkgs-unstable.legacyPackages.${system}.dix
      inputs.nixpkgs-unstable.legacyPackages.${system}.just
      inputs.nixpkgs-unstable.legacyPackages.${system}.rom
      inputs.niks3.packages.${system}.default
    ];
  };

  docs = pkgs.mkShellNoCC {
    packages = with pkgs; [
      mdbook
      mdbook-admonish
      mdbook-pagetoc
    ];
  };
}
