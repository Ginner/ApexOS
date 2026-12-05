{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.myHomeModules.tuiPrograms.nixvim;
  notes = cfg.notes;
  relativeDirectory = lib.types.addCheck lib.types.str (
    directory:
    lib.all (
      part:
      !lib.elem part [
        ""
        "."
        ".."
      ]
    ) (lib.splitString "/" directory)
  );
in
{
  options.myHomeModules.tuiPrograms.nixvim.notes = {
    root = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "~/Notes";
      description = "Root directory of the wiki. A null value disables the wiki workflow.";
    };

    indexName = lib.mkOption {
      type = lib.types.str;
      default = "index";
      description = "Name of the wiki landing page without its extension.";
    };

    journalDirectory = lib.mkOption {
      type = relativeDirectory;
      default = "journal";
      description = "Directory for daily journal entries and their summaries, relative to the wiki root.";
    };

    reviewDirectory = lib.mkOption {
      type = relativeDirectory;
      default = "reviews";
      description = "Directory for weekly reviews, relative to the wiki root.";
    };

    planDirectory = lib.mkOption {
      type = relativeDirectory;
      default = "plans";
      description = "Directory for weekly plans, relative to the wiki root.";
    };

    templates = lib.mkOption {
      default = [ ];
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            pattern = lib.mkOption {
              type = lib.types.str;
              description = "Vim regex matched against the new page's wiki-relative path, including its extension.";
            };
            file = lib.mkOption {
              type = lib.types.str;
              description = "Template file path, absolute or relative to the wiki root.";
            };
          };
        }
      );
      description = "New-note template rules, tried in order before built-in templates.";
    };
  };

  config = lib.mkIf (cfg.enable && notes.root != null) {
    programs.nixvim = {
      extraPlugins = [ pkgs.vimPlugins.wiki-vim ];
      extraFiles."lua/apex/wiki.lua".source = ./wiki.lua;
      plugins.telescope.extensions.ui-select.enable = true;
      extraConfigLuaPre = ''
        require("apex.wiki").setup(${config.lib.nixvim.toLuaObject notes})
      '';
      extraFiles."after/plugin/apex-wiki.lua".text = ''
        require("apex.wiki").attach()
      '';
    };
  };
}
