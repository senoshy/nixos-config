{
  self,
  config,
  pkgs,
  lib,
  ...
}: let
  inherit (config.lib.theme) cursor;
in {
  audio.enable = true;
  desktop.enable = true;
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
    intellij-idea
    rust-rover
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
    autoSubUidGidRange = true;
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
      intel-compute-runtime-legacy1
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  programs.nix-ld.enable = true;

  hardware.bluetooth.enable = true;
  hardware.logitech.wireless.enable = true;
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;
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
  systemd.oomd.enable = false;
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
  '';

  boot.kernelPackages = pkgs.linuxPackages_zen;

  boot.kernelParams = [
    "i915.enable_psr=0"
    "i915.enable_fbc=1"
  ];
  boot.initrd.luks.devices.crypted.bypassWorkqueues = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "lz4";
  };

  boot.kernelModules = ["tcp_bbr"];

  boot.kernel.sysctl = {
    "vm.swappiness" = 60;
    "vm.vfs_cache_pressure" = 50;
    "vm.page-cluster" = 0;
    "vm.dirty_background_bytes" = 67108864;
    "vm.dirty_bytes" = 268435456;
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  system.stateVersion = "26.05";
}
