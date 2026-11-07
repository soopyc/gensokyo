{
  pkgs,
  pkgs-unstable,
  inputs,
  _system,
  ...
}:
{
  # Miscellaneous packages that do not have an option.
  # It is recommended to use packages.<package>.enable when possible.

  environment.systemPackages = with pkgs; [
    # junk
    wget
    curl
    xh
    gh
    dix
    nix-output-monitor
    pkgs-unstable.rom
    python3
    vim.xxd
    mergiraf

    # irc
    catgirl
    pounce

    # basic sysadmin utils
    jq
    file
    ripgrep
    ack
    dust
    parallel
    q
    doggo
    libarchive
    unar
    man-pages
    htop-vim

    # security
    openssl
    yubikey-manager
    sops
    opensc

    # deno
    deno

    # command runners and utilities
    just
    inotify-tools

    # very distant remote hosts
    mosh # nixos module not needed; only accessible within tailscale

    # external stuff
    pkgs-unstable.ghostty.terminfo
    inputs.niks3.packages.${_system}.default
  ];

  programs.mtr.enable = true;
}
