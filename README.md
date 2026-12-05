# ApexOS

ApexOS is the reusable OS layer for a modular NixOS setup. It provides NixOS
modules, Home Manager modules, hardware-oriented bundles, and a small host
constructor. Concrete machines, users, secrets, and private assets live in
separate flakes that consume this one.

## Repository Role

This repo owns reusable configuration only:

- `nixosModules/` — system-level ApexOS modules and bundles
- `homeManagerModules/` — user-level ApexOS modules and bundles
- `assets/default/` — public fallback assets used by module defaults
- `lib.mkHost` — helper for host flakes that want the standard ApexOS wiring

This repo does not own:

- concrete `nixosConfigurations`
- host hardware files
- user identity configuration
- `.sops.yaml` or encrypted user secret files
- a `secrets/` directory
- ApexMail configuration

## Consumer Shape

A host repo should depend on ApexOS and one or more user repos, then export its
own `nixosConfigurations.<HOSTNAME>`:

```nix
{
  inputs = {
    apex-os.url = "github:Ginner/ApexOS/os-layer";
    user-example.url = "git+ssh://example/user-example.git";
  };

  outputs = { apex-os, user-example, ... }: {
    nixosConfigurations.HOSTNAME = apex-os.lib.mkHost {
      hostname = "HOSTNAME";
      username = "example";
      modules = [
        ./hardware-configuration.nix
        user-example.nixosModules.default
        ./configuration.nix
      ];
      homeModules = [
        user-example.homeManagerModules.default
        ./home.nix
      ];
    };
  };
}
```

While the split is being stabilised, consumers should pin ApexOS to the
`os-layer` branch. After that branch is merged, consumers can use
`github:Ginner/ApexOS`.

Host repos are the rebuild entrypoint:

```bash
sudo nixos-rebuild switch --flake .#HOSTNAME
```

## Split Rule

Use the question: would this setting change if the same user switched machines?

- Yes: put it in the host repo.
- No: put it in the user repo.
- Reusable for many hosts/users: put it in ApexOS.

Examples of host-owned config: hostname, hardware, bundle choice, monitor
profiles, input-device quirks, wallpapers, `system.stateVersion`, and
`home.stateVersion`.

Examples of user-owned config: Git identity, SSH match blocks, email accounts,
personal sops key path, user secrets, and ApexMail integration.

User flakes own user-level `.sops.yaml` and encrypted user secrets. Host flakes
may own host-specific secrets if a machine needs them. ApexOS owns neither.

## Defaults

ApexOS includes public defaults in `assets/default/`. Host repos can override
these through module options, for example:

```nix
myModules.shared.stylix.image = ./assets/wallpaper.jpg;
myHomeModules.guiPrograms.quickshell.logo = ./assets/logo.svg;
```

### XDG directories on external storage

The ApexOS XDG module maps downloads to `~/Inbox` and music, videos, and
pictures to subdirectories of `~/Media`. By default Home Manager creates
these directories as usual. If a mount or another service manages some of
them, set its roots in the consuming user's Home Manager configuration:

```nix
home-manager.users.${username}.myHomeModules.services.xdg.externallyManagedRoots = [
  "/mnt/archive"
];
```

Use absolute **strings**. With roots configured, XDG directory creation skips
the roots and their descendants without checking whether they exist or are
mounted. Matching is lexical: `/mnt/archive-local` is still local, and symlink
aliases need their own entry. The XDG mappings and session variables stay
intact. Other non-null `xdg.userDirs` entries (including `extraConfig`) are
created normally; a leading `$HOME` refers to the configured home directory.
`xdg.userDirs.createDirectories = false;` disables all creation.

### Icon Theme

The ApexOS Stylix module enables Tela icons by default: `Tela-dark` for dark
polarity and `Tela-light` for light polarity. Stylix passes this selection to
Home Manager's GTK and Qt configuration. The Nix package includes Adwaita,
Breeze, and hicolor fallbacks for generic application buttons, including those
used by Inkscape.

Consumers can override `stylix.icons.{package,dark,light}` or disable icon
theming with `stylix.icons.enable = false;`. Restart running applications after
activating a theme change. Inkscape also has a per-application icon selection
under **Preferences → Interface → Theming** if a saved override needs changing.

## Status Bar

The desktop and laptop Home Manager bundles enable the ApexOS Quickshell bar
by default. The desktop bundle omits battery/backlight widgets and shows the
bar on all outputs unless a host selects one. The laptop default is `eDP-1`,
with optional docked-output selection handled by the bar itself.

See [the Quickshell module documentation](homeManagerModules/guiPrograms/quickshell/README.md)
for options, controls, and migration from the removed Waybar module.

## Printing

`myModules.services.printing.enable = true;` enables CUPS with Avahi mDNS
discovery, so network/driverless printers are found automatically. Manage
printers, defaults, and jobs through the CUPS web interface at
`http://localhost:631` — no extra GUI package is installed by default. The
primary user is added to the `lpadmin` group when this module is enabled,
granting access to the web admin UI.

## Scanning

`myModules.services.scanning.enable = true;` enables SANE with the driverless
`sane-airscan` backend. Scanners are discovered automatically on the local
network, or can be declared through `myModules.services.scanning.devices` when
discovery cannot cross a router.

## NixVim

`myHomeModules.tuiPrograms.nixvim.enable = true;` configures Neovim through
NixVim with a reusable, modernized subset of the old Vim setup.

Plugins:

| Plugin         | Use case                                                                                   |
| -------------- | ------------------------------------------------------------------------------------------ |
| `autoclose`    | Lightweight automatic pair insertion, disabled for quotes/backticks in Markdown and LaTeX. |
| `blink-cmp`    | Short completion menus for LSP results, paths, snippets, and buffer words.                  |
| `dashboard`    | Start screen for empty Neovim sessions with search actions and bookmarks.                  |
| `gitsigns`     | Git change signs in the sign column.                                                       |
| `lsp`          | Language servers for Nix, Markdown, and optionally LaTeX.                                  |
| `lualine`      | Statusline and buffer/tab display.                                                         |
| `mkdx`         | Markdown list continuation and indentation.                                                |
| `telescope`    | File and text search UI.                                                                   |
| `treesitter`   | Syntax highlighting, indentation, and optional LaTeX textobjects.                          |
| `undotree`     | Visual undo history browser.                                                               |
| `vim-surround` | Add/change/delete surrounding delimiters.                                                  |
| `vim-table-mode` | Create and align pipe tables as you type.                                                |
| `vimtex`       | Optional LaTeX editing, build, and viewer integration.                                     |
| `web-devicons` | Filetype icons for plugins that support them.                                              |
| `wiki.vim`     | Optional note navigation, backlinks, journals, and page templates.                        |

Dashboard bookmarks default to generated NixVim config and `.zshrc`. Override
them with `myHomeModules.tuiPrograms.nixvim.dashboard.bookmarks`.

See the [Neovim notes cheatsheet](docs/neovim-notes.md) for wiki setup,
journaling, completion, snippets, and Markdown table commands.

Spelling is declarative and optional. English is enabled by default:

```nix
myHomeModules.tuiPrograms.nixvim.spelling = {
  enable = true;
  languages = [ "en_us" ];
};
```

Each enabled language installs its Vim `.spl` and `.sug` files and gets a
mapping under `myHomeModules.tuiPrograms.nixvim.spelling.mappingPrefix`, which
defaults to `<leader>s`. Add more languages in host or user config with
`spelling.additionalLanguageDefinitions`; those languages are enabled
automatically.

Custom keybindings:

| Key                                    | Mode   | Action                                                  |     |
| -------------------------------------- | ------ | ------------------------------------------------------- | --- |
| `<leader>g`                            | N      | Telescope live grep.                                    |     |
| `<leader>ff`                           | N      | Telescope file picker.                                  |     |
| `<leader>u`                            | N      | Toggle undo tree.                                       |     |
| `gb` / `gB`                            | N      | Next / previous buffer.                                 |     |
| `<leader>bb`                           | N      | Return to alternate buffer.                             |     |
| `<C-h/j/k/l>`                          | N      | Move between windows.                                   |     |
| `n` / `N`                              | N      | Next / previous search result, centered and unfolded.   |     |
| `J`                                    | N      | Join lines while preserving cursor position.            |     |
| `gV`                                   | N      | Reselect the last changed/inserted text.                |     |
| `J` / `K`                              | V      | Move selected lines down / up.                          |     |
| `<leader>j` / `<leader>k`              | N      | Move current line down / up.                            |     |
| `<leader>d`                            | N      | Insert today's date as `YYYY.MM.DD`.                    |     |
| `<leader>ss`                           | N/V/O  | Toggle spell checking with the current language.         |     |
| `<leader>se`                           | N/V/O  | Toggle English spelling, generated by spelling config.   |     |
| `<leader>s<key>`                       | N/V/O  | Toggle a user-defined spelling language.                 |     |
| `j` / `k` with count > 5               | N      | Add large jumps to the jumplist.                        |     |
| `cn` / `cN`                            | N      | Change next / previous occurrence of word under cursor. |     |
| `<leader>tn` / `<leader>tc`            | N      | New tab / close tab.                                    |     |
| `<leader>1` ... `<leader>9`            | N      | Jump to numbered tab.                                   |     |
| `<leader><Tab>`                        | N      | Cycle windows.                                          |     |
| `                           \| ` / `-` | N      | Vertical / horizontal split.                            |     |
| `,`, `.`, `!`, `?`                     | Insert | Add undo breakpoints after punctuation.                 |     |

Custom commands:

| Command  | Action                                                        |
| -------- | ------------------------------------------------------------- |
| `:Wrap`  | Enable soft wrapping with word breaks and no list characters. |
| `:W`     | Alias for `:w`.                                               |
| `:Q`     | Alias for `:q`.                                               |
| `:Right` | Right-align text from the cursor position.                    |


## LaTeX In Neovim

Enable the Home Manager LaTeX module to install TeX Live tools and enable the
NixVim LaTeX layer by default:

```nix
myHomeModules.cliPrograms.latex.enable = true;
myHomeModules.cliPrograms.latex.scheme = "medium"; # "small", "medium", or "full"
myHomeModules.tuiPrograms.nixvim.enable = true;
myHomeModules.guiPrograms.zathura.enable = true;
```

This configures VimTeX with `latexmk`, XeLaTeX, SyncTeX, Zathura viewing, Texlab
LSP, LaTeX/BibTeX Treesitter support, and `aux/` for auxiliary files while
keeping the final PDF next to the `.tex` file. Override with
`myHomeModules.tuiPrograms.nixvim.latex.enable = false;` if needed.

Add missing TeX Live packages without switching to `full`:

```nix
myHomeModules.cliPrograms.latex.extraPackages = texlive: {
  inherit (texlive) wallpaper enumitem <etc.>;
};
```
