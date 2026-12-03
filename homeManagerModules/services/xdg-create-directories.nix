{
  lib,
  dirs,
  homeDirectory,
  stateVersion,
  externallyManagedRoots,
}:
let
  # Match HM's modules/misc/xdg/user-dirs.nix: extraConfig wins over the
  # standard entries, including legacy XDG_*_DIR keys before 26.05.
  extra =
    if lib.versionOlder stateVersion "26.05" then
      lib.mapAttrs' (
        key: value:
        let
          match = builtins.match "XDG_(.*)_DIR" key;
        in
        lib.nameValuePair (if match == null then key else builtins.head match) value
      ) dirs.extraConfig
    else
      dirs.extraConfig;
  directories = {
    DESKTOP = dirs.desktop;
    DOCUMENTS = dirs.documents;
    DOWNLOAD = dirs.download;
    MUSIC = dirs.music;
    PICTURES = dirs.pictures;
    PROJECTS = dirs.projects;
    PUBLICSHARE = dirs.publicShare;
    TEMPLATES = dirs.templates;
    VIDEOS = dirs.videos;
  }
  // extra;

  # Work only on strings: even realpath or a symlink test could trigger an
  # automount. Use the same normalized path for comparison and creation.
  normalize =
    path:
    lib.foldl' (
      parent: part:
      if part == ".." then builtins.dirOf parent else "${lib.removeSuffix "/" parent}/${part}"
    ) "/" (lib.filter (s: s != "" && s != ".") (lib.splitString "/" path));
  expandHome =
    path:
    let
      prefix = lib.findFirst (p: path == p || lib.hasPrefix "${p}/" path) null [
        "$HOME"
        "\${HOME}"
      ];
    in
    if prefix != null then
      homeDirectory + lib.removePrefix prefix path
    else if lib.hasPrefix "/" path then
      path
    else
      "${homeDirectory}/${path}";
  roots = map normalize externallyManagedRoots;
  isLocal =
    path: !(lib.any (root: path == root || lib.hasPrefix "${lib.removeSuffix "/" root}/" path) roots);
  paths = map (dir: normalize (expandHome dir)) (
    lib.filter (dir: dir != null) (lib.attrValues directories)
  );
  mkdir =
    path:
    let
      arg = lib.escapeShellArg path;
    in
    "[[ -L ${arg} ]] || run mkdir -p $VERBOSE_ARG -- ${arg}";
in
lib.concatMapStringsSep "\n" mkdir (lib.unique (lib.filter isLocal paths))
