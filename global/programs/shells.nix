{ pkgs, lib, ... }:
{
  users.defaultUserShell = pkgs.zsh;
  programs.zsh = {
    enable = true;
    histSize = 50000;

    setOptions = lib.singleton "TRANSIENT_RPROMPT";

    # plugins
    syntaxHighlighting.enable = true;
    autosuggestions = {
      enable = true;
    };

    ohMyZsh = {
      enable = true;
      plugins = [
        "git"
      ];
    };
  };

  programs.starship = {
    enable = true;
    settings = fromTOML (builtins.readFile ./starship.toml);
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.pay-respects = {
    enable = true;
    alias = "fuck";
    aiIntegration = lib.mkForce false;
  };

  # conflicts with comma
  programs.command-not-found.enable = false;
}
