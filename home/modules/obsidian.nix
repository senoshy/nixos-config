{obsidian-extensions, ...}: {
  pkgs,
  config,
  lib,
  ...
}: let
  cfg = config.home.obsidian;
  obsidianPlugins = obsidian-extensions.legacyPackages.${pkgs.stdenv.hostPlatform.system}.obsidianPlugins;
in {
  options.home.obsidian = {
    enable = lib.mkEnableOption "Obsidian and declarative community plugins";
  };

  config = lib.mkIf cfg.enable {
    programs.obsidian = {
      enable = true;

      # Register c-learn and install its community plugins declaratively.
      # Core settings stay plain files in the obsidian-vaults repo; only the
      # community plugin list and plugin directories are linked from Nix.
      vaults."c-learn" = {
        target = "obsidian-vaults/c-learn";
        settings.communityPlugins = [
          obsidianPlugins.obsidian-kanban
          obsidianPlugins.templater-obsidian
          obsidianPlugins.dataview
          obsidianPlugins.quickadd
          obsidianPlugins.calendar
          obsidianPlugins.table-editor-obsidian
          obsidianPlugins.obsidian-git
        ];
      };
    };

    # The main obsidian-vaults vault is already registered in Obsidian under its
    # own id, so declaring it as an HM vault would add a duplicate obsidian.json
    # entry. Install Kanban into it directly instead.
    home.file = {
      "obsidian-vaults/.obsidian/community-plugins.json".text = builtins.toJSON ["obsidian-kanban"];
      "obsidian-vaults/.obsidian/plugins/obsidian-kanban" = {
        source = obsidianPlugins.obsidian-kanban;
        recursive = true;
      };
    };
  };
}
