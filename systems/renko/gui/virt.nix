{
  config,
  lib,
  pkgs,
  inputs,
  _system,
  ...
}:
{
  programs.virt-manager.enable = true;
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };

  virtualisation.waydroid.enable = false;

  # try virtualbox
  virtualisation.virtualbox.host = {
    # for things like win7
    enable = true;
    enableKvm = true;
    enableExtensionPack = false;
    addNetworkInterface = false; # conflicts with KVM
  };

  # environment.systemPackages = lib.singleton pkgs.winboat;
  users.users.cassie.extraGroups = [
    "libvirtd"
    "kvmfr"
  ];

  # security.polkit.extraConfig = ''
  #   // allow unconditional access to libvirt for cassie
  #   polkit.addRule(function (action, subject) {
  #     if (action.id == "org.libvirt.unix.manage" && subject.local && subject.active && subject.user == "cassie")
  #       return polkit.Result.YES;
  #   });
  # '';

  # -- igpu
  # IOMMU Group 25:
  #     0e:00.0 VGA compatible controller [0300]: Advanced Micro Devices, Inc. [AMD/ATI] Raphael [1002:164e] (rev c7)
  # IOMMU Group 26:
  #     0e:00.1 Audio device [0403]: Advanced Micro Devices, Inc. [AMD/ATI] Radeon High Definition Audio Controller [1002:1640]
  # -- dgpu
  # IOMMU Group 14:
  #     03:00.0 VGA compatible controller [0300]: Advanced Micro Devices, Inc. [AMD/ATI] Navi 33 [...] [1002:7480] (rev c0)
  # IOMMU Group 15:
  #     03:00.1 Audio device [0403]: Advanced Micro Devices, Inc. [AMD/ATI] Navi 31 HDMI/DP Audio [1002:ab30]
  # -- ?????
  # IOMMU Group 30:
  #     0e:00.6 Audio device [0403]: Advanced Micro Devices, Inc. [AMD] Ryzen HD Audio Controller [1022:15e3]

  # GPU Passthrough
  boot.extraModulePackages = with config.boot.kernelPackages; [
    kvmfr
    vendor-reset
  ];
  boot.initrd.kernelModules = [
    "vfio_pci"
    "vfio"
    "vfio_iommu_type1"
    "amdgpu"
  ];
  boot.kernelModules = [
    "kvmfr"
  ];
  boot.extraModprobeConfig = ''
    softdep radeon pre: vfio-pci
    softdep amdgpu pre: vfio-pci
    softdep snd_hda_intel pre: vfio-pci

    options kvmfr static_size_mb=32
  '';
  boot.kernelParams = lib.singleton (
    "vfio-pci.ids="
    + lib.concatStringsSep "," [
      # "1002:7480" # GPU video
      # "1002:ab30" # GPU Audio
      "1002:164e" # see above
      "1002:1640"
    ]
  );
  services.udev.extraRules = ''
    SUBSYSTEM=="kvmfr", GROUP="kvmfr", MODE="0660"
  '';
  environment.systemPackages = with pkgs; [
    looking-glass-client
    spice-gtk
  ];
  virtualisation.libvirtd.qemu.verbatimConfig = ''
    namespaces = []
    cgroup_device_acl = [
      "/dev/null", "/dev/full", "/dev/zero",
      "/dev/random", "/dev/urandom",
      "/dev/ptmx", "/dev/kvm", "/dev/kqemu",
      "/dev/rtc","/dev/hpet", "/dev/vfio/vfio",
      "/dev/kvmfr0"
    ]
  '';

  users.groups."kvmfr" = { };

  environment.etc."looking-glass-client.ini".source =
    (pkgs.formats.ini { }).generate "looking-glass-client.ini"
      {
        win.fullscreen = false; # buggy
        input.escapekey = "KEY_RIGHTALT";
      };

  # TODO: upstream after testing, or delete if someone beat me to it
  nixpkgs.overlays = lib.singleton (
    final: prev: {
      kernelPackagesExtensions = prev.kernelPackagesExtensions ++ [
        inputs.mystia.kernelModules.${_system}.vendor-reset
      ];
    }
  );

  # virtualisation.spiceUSBRedirection.enable = true;

  # vm performance is still terrible after pinning
}
