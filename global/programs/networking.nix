{
  lib,
  config,
  pkgs,
  ...
}:
lib.mkMerge [
  {
    networking.networkmanager.enable = lib.mkDefault true;
    networking.domain = "d.soopy.moe";

    services.avahi = {
      enable = true;
      nssmdns4 = true;
    };

    services.tailscale.enable = true;
    services.tailscale.useRoutingFeatures = "both";

    # disable broken services
    systemd.services.NetworkManager-wait-online.enable = false;

    # use tcp bbr for increased throughput
    boot.kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };
  }

  (lib.mkIf config.gensokyo.traits.portable {
    networking.networkmanager.wifi.backend = "wpa_supplicant";
  })

  # TODO: maybe we should move these to /global/gui?
  (lib.mkIf config.gensokyo.traits.gui {
    networking.networkmanager.plugins = with pkgs; [
      networkmanager-openconnect
    ];
  })

  (lib.mkIf (!config.gensokyo.traits.sensitive) {
    services.avahi = {
      openFirewall = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
      };
    };
  })

  {
    networking.hosts = {
      "217.197.84.140" = [ "codeberg.org" ];
    };
  }
]
