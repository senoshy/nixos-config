{self, ...} @ inputs: {
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (config.lib.theme) cursor;
in {
  audio.enable = true;
  gaming.enable = true;
  programs.zsh.enable = true;
  browsers.chromium.enable = true;
  fonts.preset.enable = true;

  environment.systemPackages = with pkgs; [
    git
    sops
    ntfs3g
    exfat
    eza
    curl
    wget
    unzip
    ripgrep
    zoxide
    zip
    cursor.package
    gnome-epub-thumbnailer
    libva-utils
    config.boot.kernelPackages.cpupower
    android-tools
    # Minecraft / Prism Launcher: stable JDK 21 path for /run/current-system/sw/bin/java
    jdk21
    # GPU/CPU measurement for game tuning
    mangohud
    lm_sensors
    intel-gpu-tools
    config.boot.kernelPackages.turbostat
  ];

  sops = {
    defaultSopsFile = "${self}/secrets/secrets.yaml";
    age = {
      keyFile = "/var/lib/sops-nix/key.txt";
      sshKeyPaths = [];
    };

    secrets = {
      password_senoshy = {
        key = "senoshy_password";
        neededForUsers = true;
      };

      ssh_private_key = {
        owner = config.users.users.senoshy.name;
      };

      senoshy_gpg = {
        owner = config.users.users.senoshy.name;
        mode = "0600";
      };
    };
  };

  users.mutableUsers = false;

  users.users.senoshy = {
    hashedPasswordFile = config.sops.secrets.password_senoshy.path;
    home = "/home/senoshy";
    isNormalUser = true;
    description = "senoshy";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "docker"
      "adbusers"
      "gamemode"
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      intel-compute-runtime-legacy1
      libva-vdpau-driver
      libvdpau-va-gl
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  xdg.portal.enable = true;

  services.dbus = {
    packages = [pkgs.dconf];
    implementation = lib.mkDefault "broker";
  };

  programs.dconf.enable = true;
  programs.xfconf.enable = true;
  programs.nix-ld.enable = true;

  hardware.bluetooth.enable = true;
  hardware.logitech.wireless.enable = true;
  services.blueman.enable = true;
  services.ratbagd.enable = true;
  services.flatpak.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
  services.irqbalance.enable = true;
  services.upower.enable = true;
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
  services.fwupd.enable = true;
  services.earlyoom.enable = true;
  services.smartd.enable = true;
  services.journald.settings.Journal.SystemMaxUse = "500M";

  programs.nh.flake = "/home/senoshy/nixos-config";

  hardware.enableRedistributableFirmware = true;

  powerManagement.enable = true;

  time.timeZone = "America/Cuiaba";
  i18n.defaultLocale = "en_US.UTF-8";

  console.keyMap = "us-intl";

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    XCURSOR_THEME = cursor.name;
    XCURSOR_SIZE = toString cursor.size;
  };

  networking.networkmanager = {
    enable = true;
    # Put these before the DNS servers received via DHCP.
    insertNameservers = ["9.9.9.9" "1.1.1.2"];
  };

  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
    KERNEL=="hidraw*", ATTRS{idVendor}=="0c45", ATTRS{idProduct}=="8009", MODE="0660", GROUP="users", TAG+="uaccess"
    KERNEL=="hidraw*", ATTRS{idVendor}=="0c45", ATTRS{idProduct}=="800a", MODE="0660", GROUP="users", TAG+="uaccess"
    KERNEL=="hidraw*", ATTRS{idVendor}=="0c45", ATTRS{idProduct}=="fdfd", MODE="0660", GROUP="users", TAG+="uaccess"
    # Prevent USB autosuspend from wedging the Ajazz AK820 Pro 2.4 GHz receiver
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0c45", ATTR{idProduct}=="fdfd", TEST=="power/control", ATTR{power/control}="on"
  '';

  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_fbc=1"
    # HID_QUIRK_ALWAYS_POLL (0x0400) keeps the 0c45:fdfd 2.4 GHz dongle from silently stalling
    "usbhid.quirks=0x0c45:0xfdfd:0x00000400"
  ];
  boot.initrd.luks.devices.crypted.bypassWorkqueues = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "lz4";
  };

  boot.kernelModules = ["tcp_bbr"];

  boot.kernel.sysctl = {
    "vm.swappiness" = 150;
    "vm.vfs_cache_pressure" = 50;
    "vm.page-cluster" = 0;
    "vm.dirty_background_ratio" = 5;
    "vm.dirty_ratio" = 10;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  services.displayManager.defaultSession = lib.mkDefault "hyprland-uwsm";

  services.displayManager.sddm = {
    enable = lib.mkDefault true;
    wayland = {
      enable = lib.mkDefault true;
      compositor = lib.mkDefault "kwin";
    };
    settings = {
      Theme = {
        CursorTheme = cursor.name;
        CursorSize = cursor.size;
      };
    };
  };

  systemd.services.display-manager.environment = {
    XCURSOR_PATH = "${cursor.package}/share/icons:/run/current-system/sw/share/icons";
    XCURSOR_THEME = cursor.name;
    XCURSOR_SIZE = toString cursor.size;
  };

  programs.qylock = {
    enable = true;
    theme = "nier-automata";
  };

  services.gnome.gnome-keyring.enable = lib.mkDefault true;

  security.pam.services = {
    sddm.enableGnomeKeyring = true;
    login.enableGnomeKeyring = true;
    login.gnupg.enable = true;
  };

  programs.hyprland.enable = lib.mkDefault true;
  programs.hyprland.withUWSM = lib.mkDefault true;

  system.stateVersion = "26.05";
}
