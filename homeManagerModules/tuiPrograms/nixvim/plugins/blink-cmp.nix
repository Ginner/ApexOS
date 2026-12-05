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
              { __raw = ''function(cmp) return vim.bo.filetype ~= "markdown" and cmp.select_next() end''; }
              "fallback"
            ];
            "<S-Tab>" = [
              { __raw = ''function(cmp) return vim.bo.filetype ~= "markdown" and cmp.select_prev() end''; }
              "fallback"
            ];
            "<CR>" = [
              { __raw = ''function(cmp) return vim.bo.filetype ~= "markdown" and cmp.accept() end''; }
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
            per_filetype.markdown = [
              "lsp"
              "path"
              "snippets"
            ];
            providers.snippets.opts = {
              friendly_snippets = false;
              search_paths.__raw = ''vim.tbl_map(vim.fs.dirname, vim.api.nvim_get_runtime_file("snippets/package.json", true))'';
            };
          };

          completion = {
            list = {
              max_items = 6;
              selection = {
                preselect = false;
                auto_insert = false;
              };
            };
            documentation.auto_show = false;
          };
        };
      };
    };
  };
}
