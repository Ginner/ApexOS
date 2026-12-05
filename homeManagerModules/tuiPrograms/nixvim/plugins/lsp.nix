{ config, lib, ... }:

let
  cfg = config.myHomeModules.tuiPrograms.nixvim;
in

{
  config = lib.mkIf cfg.enable {
    # Mkdnflow can detect the command-line buffer before the LSP is enabled.
    programs.nixvim.autoCmd = [
      {
        event = [ "VimEnter" ];
        once = true;
        desc = "Attach Marksman to Markdown opened during startup";
        callback.__raw = ''
          function()
            if vim.bo.filetype == "markdown" and vim.lsp.is_enabled("marksman") then
              vim.lsp.enable("marksman")
            end
          end
        '';
      }
    ];
    programs.nixvim.plugins.lsp = {
      enable = true;
      servers = {
        nixd.enable = true;
        marksman.enable = true;
        texlab = lib.mkIf cfg.latex.enable {
          enable = true;
          settings = {
            texlab = {
              build = {
                executable = "latexmk";
                args = [
                  "-xelatex"
                  "-interaction=nonstopmode"
                  "-synctex=1"
                  "-auxdir=${cfg.latex.auxDirectory}"
                  "%f"
                ];
                onSave = false;
                forwardSearchAfter = false;
              };
              forwardSearch.executable = "zathura";
            };
          };
        };
      };
    };
  };
}
