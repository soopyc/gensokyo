{
  inputs,
  config,
  _utils,
  _system,
  ...
}:
let
  secrets = _utils.setupSecrets config {
    namespace = "pds";
    secrets = [
      "email/address"
      "email/url"
    ];
    config.owner = config.services.bsky-pds.user;
  };
in
{
  imports = [ secrets.generate ];
  gensokyo.ports.bsky-pds = 2583;

  services.bsky-pds = {
    enable = true;
    package = inputs.mystia.packages.${_system}.bsky-pds;

    # because sensible settings are already defined in the module, we can keep this simple :)
    settings = {
      PDS_PORT = config.gensokyo.ports.bsky-pds;
      PDS_HOSTNAME = "bsky.soopy.moe";
      PDS_CONTACT_EMAIL_ADDRESS = "me@soopy.moe";

      # random undocumented shit, disabled to see if this does anything useful
      # PDS_SPACES_MIGRATION_JITTER_WINDOW_MS = "0"; # the window for a random initial publishing delay, defaulting to 24 hours.
    };
    credentials = {
      PDS_EMAIL_SMTP_URL = secrets.get "email/url";
      PDS_EMAIL_FROM_ADDRESS = secrets.get "email/address";
    };
  };

  services.nginx.virtualHosts.".bsky.soopy.moe" = _utils.mkSimpleProxy {
    port = config.gensokyo.ports.bsky-pds;
    websockets = true;
    extraConfig = {
      useACMEHost = "bsky.c.soopy.moe";
    };
  };
}
