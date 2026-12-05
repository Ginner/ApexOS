{ config, lib, ... }:

let
  cfg = config.myHomeModules.tuiPrograms.nixvim;
  wikiEnabled = cfg.notes.root != null;
in
{
  config = lib.mkIf cfg.enable {
    programs.nixvim.plugins.mkdnflow = {
      enable = true;
      settings = {
        silent = true;
        wrap = true;
        path_resolution.primary = "current";
        modules = {
          bib = false;
          buffers = !wikiEnabled;
          conceal = false;
          cursor = !wikiEnabled;
          folds = !wikiEnabled;
          foldtext = !wikiEnabled;
          links = !wikiEnabled;
          paths = !wikiEnabled;
          templates = !wikiEnabled;
          notebook = !wikiEnabled;
          backlinks = !wikiEnabled;
        };
        to_do = {
          create_on_toggle = false;
          status_propagation = {
            up = false;
            down = false;
          };
          statuses = {
            in_progress.marker = "/";
            wont_do.marker = [
              "-"
              "w"
            ];
            complete.marker = [
              "x"
              "X"
            ];
          };
          status_order = [
            "not_started"
            "in_progress"
            "complete"
            "wont_do"
          ];
        };
        tables = {
          format_on_move = false;
        };
        mappings = {
          MkdnEnter = [
            (
              [ "i" ]
              ++ lib.optionals (!wikiEnabled) [
                "n"
                "v"
              ]
            )
            "<CR>"
          ];
          MkdnCreateLink =
            if wikiEnabled then
              false
            else
              [
                "n"
                "<leader>ln"
              ];
          MkdnToggleToDo = [
            [
              "n"
              "v"
            ]
            "<C-Space>"
          ];
          MkdnTableNextCell = false;
          MkdnTablePrevCell = false;
          MkdnTab = [
            "i"
            "<Tab>"
          ];
          MkdnSTab = [
            "i"
            "<S-Tab>"
          ];
          MkdnTableFormat = [
            "n"
            "<leader>tf"
          ];
        };
      };
    };
  };
}
