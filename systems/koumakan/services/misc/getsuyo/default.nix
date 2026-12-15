{
  pkgs,
  config,
  lib,
  _utils,
  ...
}:
let
  inherit (pkgs) python3Packages;
  pkg = python3Packages.buildPythonApplication (final: {
    name = "gtck-webhook";
    pyproject = false;
    dontUnpack = true;

    dependencies = with python3Packages; [
      icalendar
      requests
    ];

    installPhase = ''
      runHook preInstall
      install -Dm755 "${./getsuyo.py}" "$out/bin/getsuyo"
      runHook postInstall
    '';
    meta.mainProgram = "getsuyo";
  });

  secrets = _utils.setupSecrets config {
    namespace = "getsuyo";
    secrets = lib.singleton "discord-webhook-url";
  };
in
{
  imports = lib.singleton secrets.generate;

  systemd = {
    services."getsuyobot" = {
      requires = [ "network-online.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = lib.getExe pkg;
        Restart = "on-failure";

        LoadCredential = [
          "discord-webhook-url:${secrets.get "discord-webhook-url"}"
        ];
        DynamicUser = true;
        ProtectSystem = "strict";
        ProtectDevices = true;
        ProtectKernelTunables = true;
      };
    };

    timers."getsuyobot" = {
      wantedBy = lib.singleton "multi-user.target";
      timerConfig = {
        OnCalendar = "Sun,Tue 17:00:00 Etc/GMT-8";
        Persistent = true;
      };
    };
  };
}
