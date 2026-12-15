{
  _utils,
  config,
  lib,
  ...
}:
let
  secrets = _utils.setupSecrets config {
    namespace = "lego";
    secrets = [ "cf_token" ];
  };
in
{
  # config = lib.mkIf config.gensokyo.presets.certificates (
  config = lib.mkMerge [
    {
      security.acme = {
        acceptTerms = true;

        defaults = {
          # == lego Configuration ==
          keyType = "ec384"; # Ensure we use ec keys
          accountKeyType = "mldsa44";

          # == LE Configuration ==
          email = "me@soopy.moe";
          # server = "https://acme-staging-v02.api.letsencrypt.org/directory";
          server = "https://acme-v02.api.letsencrypt.org/directory";
        };
      };
    }

    (lib.mkIf config.gensokyo.presets.certificates {
      security.acme.defaults = {
        credentialFiles.CLOUDFLARE_DNS_API_TOKEN_FILE = secrets.get "cf_token";
        dnsProvider = "cloudflare";
      };
    })
    (lib.mkIf config.gensokyo.presets.certificates secrets.generate)
  ];
}
