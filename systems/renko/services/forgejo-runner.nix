{
  _utils,
  config,
  lib,
  pkgs,
  ...
}:
let
  secrets = _utils.setupSecrets config {
    namespace = "forgejo";
    secrets = [ "runner-token" ];
  };
in
{
  imports = lib.singleton secrets.generate;

  # cache action communication
  networking.firewall.trustedInterfaces = [ "br-+" ];

  services.forgejo-runner = {
    package = pkgs.forgejo-runner;
    instances.default = {
      enable = true;

      secrets.server.connections.default.token_url = secrets.get "runner-token";
      settings = {
        server.connections = {
          default = {
            url = "https://patchy.soopy.moe";
            uuid = "c9e50be9-a7c3-4aee-ba35-624c4ff8c519";
          };
        };
        runner.labels = [
          "debian-trixie:docker://node:26-trixie"
        ];
      };
    };
  };
}
