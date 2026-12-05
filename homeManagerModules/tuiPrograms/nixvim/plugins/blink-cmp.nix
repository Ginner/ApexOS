{ config, lib, ... }:

let
  showCompletion = [
    "show"
    "show_documentation"
    "hide_documentation"
  ];
in
{
  config = lib.mkIf config.myHomeModules.tuiPrograms.nixvim.enable {
    programs.nixvim = {
      extraFiles."snippets/package.json".text = builtins.toJSON {
        name = "apexos-snippets";
        contributes.snippets = [
          {
            language = "markdown";
            path = "./markdown.json";
          }
        ];
      };
      extraFiles."snippets/markdown.json".source = ./markdown-snippets.json;

      plugins.blink-cmp = {
        enable = true;
        setupLspCapabilities = true;
        settings = {
          keymap = {
            preset = "none";
            "<Tab>" = [
              "snippet_forward"
              "select_next"
              "fallback"
            ];
            "<S-Tab>" = [
              "snippet_backward"
              "select_prev"
              "fallback"
            ];
            "<CR>" = [
              "accept"
              "fallback"
            ];
            "<C-Space>" = showCompletion;
            "<C-j>" = showCompletion;
            "<C-n>" = [
              "select_next"
              "fallback"
            ];
            "<C-p>" = [
              "select_prev"
              "fallback"
            ];
            "<C-y>" = [
              "accept"
              "fallback"
            ];
            "<C-e>" = [
              "hide"
              "fallback"
            ];
            "<C-l>" = [
              "snippet_forward"
              "fallback"
            ];
            "<C-h>" = [
              "snippet_backward"
              "fallback"
            ];
          };

          sources = {
            default = [
              "lsp"
              "path"
              "snippets"
              "buffer"
            ];
            # Include buffer words even when an LSP or path provider has matches.
            providers.lsp.fallbacks.__empty = null;
            providers.path.fallbacks.__empty = null;
            providers.snippets.opts = {
              friendly_snippets = false;
              search_paths.__raw = ''vim.tbl_map(vim.fs.dirname, vim.api.nvim_get_runtime_file("snippets/package.json", true))'';
            };
          };

          completion = {
            list = {
              max_items = 12;
              selection = {
                preselect = false;
                auto_insert = true;
              };
            };
            documentation.auto_show = false;
          };
        };
      };
    };
  };
}
