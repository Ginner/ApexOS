{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.myHomeModules.tuiPrograms.nixvim;
in
{
  options.myHomeModules.tuiPrograms.nixvim = {
    enable = lib.mkEnableOption "Neovim via nixvim";
  };

  imports = [
    ./options.nix
    ./autocommands.nix
    ./keymaps.nix
    ./spelling.nix
    ./plugins/lualine.nix
    ./plugins/lsp.nix
    ./plugins/autoclose.nix
    ./plugins/blink-cmp.nix
    ./plugins/dashboard.nix
    ./plugins/git.nix
    ./plugins/treesitter.nix
    ./plugins/latex.nix
    ./plugins/mkdnflow.nix
    ./plugins/wiki.nix
  ];

  config = lib.mkIf cfg.enable {
    programs.nixvim = {
      enable = true;
      nixpkgs.source = pkgs.path;

      # colorschemes.gruvbox.enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;
      globals.mapleader = " ";
      clipboard = {
        register = "unnamed";
        providers.wl-copy.enable = true;
      };
      plugins = {
        telescope.enable = true;
        undotree.enable = true;
        web-devicons.enable = true;
        vim-surround.enable = true;
      };
      dependencies.ripgrep.enable = true;
      extraFiles."after/queries/markdown/highlights.scm".text = ''
        ;; extends
        (list_item [
          (list_marker_plus)
          (list_marker_minus)
          (list_marker_star)
          (list_marker_dot)
          (list_marker_parenthesis)
        ] @conceal [
          (task_list_marker_checked)
          (task_list_marker_unchecked)
        ](#set! conceal ""))
        ((task_list_marker_checked) @my_checked (#set! conceal "󰄵"))
        ((task_list_marker_unchecked) @my_unchecked (#set! conceal "󰄱"))
      '';
      extraFiles."after/queries/markdown_inline/highlights.scm".text = ''
        ;; extends
        (shortcut_link (link_text) @my_partial (#lua-match? @my_partial "^/$") (#offset! @my_partial 0 -3 0 0)(#set! conceal "󱗝"))
        (shortcut_link (link_text) @my_wont_do (#lua-match? @my_wont_do "^[-w]$") (#offset! @my_wont_do 0 -3 0 0)(#set! conceal "󰅘"))
      '';
    };
  };
}
