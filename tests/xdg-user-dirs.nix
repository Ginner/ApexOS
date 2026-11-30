{ home }:
let
  inherit ((builtins.getFlake (toString ../.)).inputs) home-manager nixpkgs;
  inherit (nixpkgs) lib;
  # Exercise the same per-user option merge as an ApexOS host.
  user =
    overrides:
    (lib.nixosSystem {
      system = builtins.currentSystem;
      modules = [
        home-manager.nixosModules.home-manager
        {
          users.users.fixture = {
            isNormalUser = true;
            inherit home;
          };
          home-manager.users.fixture = {
            imports = [
              ../homeManagerModules/services/xdg.nix
              overrides
            ];
            home.stateVersion = lib.mkDefault "26.05";
            myHomeModules.services.xdg.enable = true;
          };
        }
      ];
    }).config.home-manager.users.fixture;

  entry = u: u.home.activation.createXdgUserDirectories;
  stock = user { };
  selective = user {
    myHomeModules.services.xdg.externallyManagedRoots = [
      "${home}/Media//"
      "${home}/offline exact"
    ];
    xdg.userDirs = {
      download = "$HOME/offline exact";
      music = "$HOME/./Media/music";
      videos = null;
      projects = "\${HOME}/Media-local";
      extraConfig = {
        DOCUMENTS = "$HOME/it's $(touch INJECTED)";
        PICTURES = "$HOME/dangling";
        OTHER = "$HOME/Media/nested";
        ARCHIVE = "${home}/archive";
      };
    };
  };
  legacy = user {
    home.stateVersion = "25.11";
    myHomeModules.services.xdg.externallyManagedRoots = [ "${home}/legacy" ];
    xdg.userDirs.extraConfig.XDG_DOWNLOAD_DIR = "$HOME/legacy";
  };
  allExternal = user { myHomeModules.services.xdg.externallyManagedRoots = [ "/" ]; };
  disabled = user {
    myHomeModules.services.xdg.externallyManagedRoots = [ "/" ];
    xdg.userDirs.createDirectories = false;
  };
  script = (entry selective).data;
  acceptsRoot =
    root:
    let
      u = user { myHomeModules.services.xdg.externallyManagedRoots = [ root ]; };
    in
    (builtins.tryEval (builtins.deepSeq u.myHomeModules.services.xdg.externallyManagedRoots true))
    .success;
in
assert stock.myHomeModules.services.xdg.externallyManagedRoots == [ ];
assert !(acceptsRoot "relative" || acceptsRoot ../.);
assert lib.hasInfix ''[[ -L "${home}/Inbox" ]]'' (entry stock).data;
assert stock.home.sessionVariables.XDG_MUSIC_DIR == "${home}/Media/Music";
assert (entry selective).after == (entry stock).after;
assert selective.home.sessionVariables.XDG_MUSIC_DIR == "$HOME/./Media/music";
assert lib.hasInfix "offline exact" selective.xdg.configFile."user-dirs.dirs".text;
assert !(lib.hasInfix "offline exact" script || lib.hasInfix "/Media/" script);
assert !(lib.hasInfix "/Inbox" (entry legacy).data || lib.hasInfix "/legacy" (entry legacy).data);
assert (entry allExternal).data == "";
assert !(disabled.home.activation ? createXdgUserDirectories);
''
  source ${home-manager}/lib/bash/home-manager.sh
  ${script}
''
