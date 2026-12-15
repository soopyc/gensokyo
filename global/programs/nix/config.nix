{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
# some items are sourced from https://jackson.dev/post/nix-reasonable-defaults/
lib.mkMerge [
  {
    nix.package = pkgs.nixVersions.latest;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
        "ca-derivations"
      ];

      allowed-uris = [
        "github:"
        "git+https://patchy.soopy.moe/"
        "git+https://github.com/"
        "git+ssh://github.com/"
      ];

      substituters = [
        "https://cache.soopy.moe"
      ];

      trusted-substituters = [
        "https://cache.soopy.moe"
      ]
      # our own proxies
      ++ (map (loc: "https://${loc}.cno.proxy.soopy.moe") [
        "syd"
        "nbg"
        "osa"
      ]);

      trusted-public-keys = [
        "cache.soopy.moe-1:0RZVsQeR+GOh0VQI9rvnHz55nVXkFardDqfm4+afjPo="

        # CI deployment keys
        "deploy-tree+20261219@devops.soopy.moe:HcjZPdVHxf2Zs35BIhre8Go941nEJhbgUqLKURBRuZ8="
      ];

      fallback = true;
      connect-timeout = 30;
      max-jobs = "auto";
      auto-optimise-store = false; # this slows down building by a lot. do manual optimize from now on
      download-buffer-size = 536870912; # 512 MiB

      flake-registry = ""; # use explicitly defined registry values below
      log-lines = 5; # rarely useful > 5, we have to scroll to find the error anyways if set to 25.

      # future proofing
      trace-import-from-derivation = true;
      use-xdg-base-directories = true;
      lint-url-literals = "warn";
      # lint-short-path-literals = "warn"; # nixpkgs has them, quite annoying
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
    };

    nix.registry =
      let
        mkTarball = name: url: {
          ${name} = {
            from = {
              type = "indirect";
              id = name;
            };
            to = {
              inherit url;
              type = "tarball";
            };
          };
        };
      in
      {
        self.flake = inputs.self;
        n.flake = inputs.nixpkgs;
        nu.flake = inputs.nixpkgs-unstable;
        nixpkgs = lib.mkForce { flake = inputs.nixpkgs-unstable; };
      }
      // mkTarball "nixpkgs-stable" "https://channels.nixos.org/nixos-26.05/nixexprs.tar.zst"
      // mkTarball "nixpkgs-unstable" "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # // (builtins.mapAttrs (_: flake: { inherit flake; }) (
    #   lib.filterAttrs (n: _: n != "nixpkgs") inputs
    # ));

    # nix-index[-database]
    programs.nix-index.enable = true;
    programs.nix-index-database.comma.enable = true;
  }

  (lib.mkIf (!config.gensokyo.traits.sensitive) {
    nix.settings.trusted-users = [
      "@wheel"
      "builder"
    ];
  })
]
