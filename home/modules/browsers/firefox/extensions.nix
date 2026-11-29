{
  ExtensionSettings = let
    extension = shortId: uuid: {
      name = uuid;
      value = {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${shortId}/latest.xpi";
        installation_mode = "force_installed";
      };
    };
  in
    builtins.listToAttrs [
      (extension "ublock-origin" "uBlock0@raymondhill.net")
      (extension "material-icons-for-github" "{eac6e624-97fa-4f28-9d24-c06c9b8aa713}")
    ];
}
