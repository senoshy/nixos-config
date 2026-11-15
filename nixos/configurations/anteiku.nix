{self, ...} @ inputs: {
  config,
  pkgs,
  lib,
  ...
}: let
  cursorPackage = pkgs.macos-tahoe-cursors;
  cursorThemeName = "MacOS-Tahoe-Cursors";
in {
  environment.systemPackages = with pkgs; [
    ntfs3g
    exfat
    eza
    curl
    wget
    unzip
    ripgrep
    zoxide
    zip
  ];

  sops.secrets.password_senoshy = {
    key = "senoshy_password";
    neededForUsers = true;
  };

  sops.secrets.ssh_private_key = {
    owner = config.users.users.senoshy.name;
  };

  sops.secrets.senoshy_gpg = {
    owner = config.users.users.senoshy.name;
    mode = "0600";
  };

  sops.age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];

  sops.defaultSopsFile = "${self}/secrets/secrets.yaml";

  services.openssh.enable = true;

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
  };

  xdg.portal.enable = true;

  services.dbus.packages = [pkgs.dconf];

  services = {
    bluetooth.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
  };
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  hardware.enableRedistributableFirmware = true;

  powerManagement.enable = true;

  time.timeZone = "America/Cuiaba";
  i18n.defaultLocale = "en_US.UTF-8";

  console.keyMap = "us-intl";

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  networking = {
    hostName = "anteiku";
    networkmanager.enable = true;
  };

  services = {
    power-profiles-daemon.enable = true;
    thermald.enable = true;
    upower.enable = true;
    fstrim = {
      enable = true;
      interval = "weekly";
    };
  };

  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
  '';

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 100;
    "vm.vfs_cache_pressure" = 50;
    "vm.page-cluster" = 0;
    "vm.dirty_background_ratio" = 5;
    "vm.dirty_ratio" = 10;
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
        CursorTheme = cursorThemeName;
        CursorSize = 24;
      };
    };
  };

  systemd.services.display-manager.environment = {
    XCURSOR_PATH = "${cursorPackage}/share/icons:/run/current-system/sw/share/icons";
    XCURSOR_THEME = cursorThemeName;
    XCURSOR_SIZE = "24";
  };

  programs.qylock = {
    enable = true;
    theme = "nier-automata";
  };

  services.gnome.gnome-keyring.enable = lib.mkDefault true;
  services.dbus.implementation = lib.mkDefault "broker";

  security.pam.services = {
    sddm.enableGnomeKeyring = true;
    login.enableGnomeKeyring = true;
  };

  environment.systemPackages = with pkgs; [
    cursorPackage
    gnome-epub-thumbnailer
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = cursorThemeName;
    XCURSOR_SIZE = "24";
  };

  programs.hyprland.enable = lib.mkDefault true;
  programs.hyprland.withUWSM = lib.mkDefault true;

  system.stateVersion = "26.05";
}
