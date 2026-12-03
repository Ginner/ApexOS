{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.myHomeModules.services.xdg;
  dirs = config.xdg.userDirs;
  createLocalDirectories = import ./xdg-create-directories.nix {
    inherit lib dirs;
    inherit (config.home) homeDirectory stateVersion;
    inherit (cfg) externallyManagedRoots;
  };
in
{
  options.myHomeModules.services.xdg = {
    enable = lib.mkEnableOption "enable xdg portals";
    externallyManagedRoots = lib.mkOption {
      type = lib.types.listOf (lib.types.strMatching "/.*");
      default = [ ];
      example = [ "/mnt/archive" ];
      description = ''
        Absolute directory names to exclude from XDG user directory creation.
        Activation skips each root and its descendants without probing them.
        An empty list uses Home Manager's stock directory creation.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-gtk
      ];
      config = {
        common.default = [
          "hyprland"
          "gtk"
        ];
      };
    };

    xdg.userDirs = lib.mapAttrs (_: lib.mkDefault) {
      enable = true;
      createDirectories = true;
      setSessionVariables = true;
      download = "${config.home.homeDirectory}/Inbox";
      music = "${config.home.homeDirectory}/Media/Music";
      videos = "${config.home.homeDirectory}/Media/Videos";
      pictures = "${config.home.homeDirectory}/Media/Pictures";
      projects = null;
      desktop = null;
      documents = null;
      publicShare = null;
      templates = null;
    };

    home.activation.createXdgUserDirectories = lib.mkIf (
      cfg.externallyManagedRoots != [ ] && dirs.enable && dirs.createDirectories
    ) (lib.mkForce (lib.hm.dag.entryAfter [ "linkGeneration" ] createLocalDirectories));

    xdg.desktopEntries.nvim = {
      name = "Neovim";
      genericName = "Text Editor";
      icon = lib.mkDefault "${../../assets/default/icons/neovim.svg}";
      exec = "kitty -e nvim %F";
      terminal = false;
      type = "Application";
      categories = [
        "Utility"
        "TextEditor"
      ];
      mimeType = [
        "text/plain"
        "text/markdown"
        "application/x-shellscript"
      ];
    };

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "text/plain" = [ "nvim.desktop" ];
        "text/markdown" = [ "nvim.desktop" ];
        "application/x-shellscript" = [ "nvim.desktop" ];
        "application/pdf" = [
          "org.pwmt.zathura-pdf-mupdf.desktop"
          "org.pwmt.zathura.desktop"
        ];
        "image/png" = [ "swayimg.desktop" ];
        "image/jpeg" = [ "swayimg.desktop" ];
        "image/webp" = [ "swayimg.desktop" ];
        "image/svg+xml" = [ "swayimg.desktop" ];
        "video/mp4" = [ "mpv.desktop" ];
      };
      # Example. swayimg is already the default.
      associations.added = {
        "text/*" = [ "nvim.desktop" ];
        "image/*" = [ "swayimg.desktop" ];
        "image/png" = [ "swayimg.desktop" ];
        "image/jpeg" = [ "swayimg.desktop" ];
        "image/webp" = [ "swayimg.desktop" ];
        "image/svg+xml" = [
          "swayimg.desktop"
        ]
        ++ lib.optionals (config.myHomeModules.guiPrograms.inkscape.enable or false) [
          "org.inkscape.Inkscape.desktop"
        ];
        "video/*" = [ "mpv.desktop" ];
      };
    };
  };
}
