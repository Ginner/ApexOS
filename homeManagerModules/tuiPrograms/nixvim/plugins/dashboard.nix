{ config, lib, ... }:

let
  cfg = config.myHomeModules.tuiPrograms.nixvim;
  dashboardCfg = cfg.dashboard;
in
{
  options.myHomeModules.tuiPrograms.nixvim.dashboard = {
    enable = lib.mkEnableOption "NixVim dashboard" // {
      default = true;
    };

    bookmarks = lib.mkOption {
      type = lib.types.listOf (
        lib.types.submodule {
          options = {
            key = lib.mkOption {
              type = lib.types.str;
              description = "Shortcut key shown in the dashboard.";
            };

            name = lib.mkOption {
              type = lib.types.str;
              description = "Bookmark label shown in the dashboard.";
            };

            path = lib.mkOption {
              type = lib.types.str;
              description = "Path opened by the dashboard bookmark.";
            };
          };
        }
      );
      default = [
        {
          key = "n";
          name = "Vim config";
          path = "${config.xdg.configHome}/nvim/init.lua";
        }
        {
          key = "z";
          name = "Zsh config";
          path = "${config.home.homeDirectory}/.zshrc";
        }
      ];
      description = "Dashboard bookmark entries.";
    };
  };

  config = lib.mkIf (cfg.enable && dashboardCfg.enable) {
    programs.nixvim.plugins.dashboard = {
      enable = true;
      settings = {
        theme = "hyper";
        config = {
          header = [
            "APEXOS"
            "NEOVIM"
          ];
          mru = {
            enable = true;
            limit = 6;
          };
          project = {
            enable = true;
            limit = 4;
            action.__raw = ''function(path) require("telescope.builtin").find_files({ cwd = path }) end'';
          };
          packages.enable = false;
          shortcut = [
            {
              desc = "Files";
              key = "f";
              action = "Telescope find_files";
            }
            {
              desc = "Grep";
              key = "g";
              action = "Telescope live_grep";
            }
          ]
          ++ lib.optionals (cfg.notes.root != null) [
            {
              desc = "Find note";
              key = "w";
              action = "NotesFind";
            }
            {
              desc = "Note grep";
              key = "s";
              action = "NotesGrep";
            }
            {
              desc = "Journal";
              key = "d";
              action = "WikiJournal";
            }
          ]
          ++ map (bookmark: {
            desc = bookmark.name;
            key = bookmark.key;
            action.__raw = "function() vim.cmd.edit(vim.fn.fnameescape(vim.fn.expand(${builtins.toJSON bookmark.path}))) end";
          }) dashboardCfg.bookmarks;
          footer = [ "" ];
        };
      };
    };
  };
}
