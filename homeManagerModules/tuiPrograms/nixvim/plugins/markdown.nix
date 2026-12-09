{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.myHomeModules.tuiPrograms.nixvim.enable {
    programs.nixvim = {
      extraPlugins = with pkgs.vimPlugins; [
        link-vim
        mkdx
        vim-table-mode
      ];
      globals = {
        link_disable_internal_links = 1;
        table_mode_corner = "|";
        table_mode_syntax = 0;
        "mkdx#settings" = {
          auto_update.enable = 0;
          checkbox.update_tree = 0;
          map.enable = 0;
          highlight.enable = 0;
          links = {
            conceal = 0;
            fragment.complete = 0;
          };
          tokens = {
            enter = [
              "-"
              "*"
              "+"
              ">"
            ];
            italic = "_";
            strike = "~~";
          };
        };
      };
      extraFiles."after/ftplugin/markdown.lua".source = ./markdown.lua;
      extraFiles."lua/apex/markdown-outline.lua".source = ./markdown-outline.lua;
      extraFiles."lua/apex/markdown-tasks.lua".source = ./markdown-tasks.lua;
    };
  };
}
