# Editable config files, linked from your repo into ~/.config. Like modules and
# hosts, there are two folders: config/ for files every host uses, and
# <configDir> (hosts/<host>/config/) for one host's own. For each path, the
# host's file wins when it exists. Links point at the checkout, not the Nix
# store, so edits apply at once and show up in git.
#
# Other modules use the same lookup through config.lib.dotfiles:
#   resolve "AGENTS.md"  repo-relative path of the file that wins, or null
#   files "opencode"     every file under that folder, in either place
#   dirs "skills"        every subfolder of that folder, in either place
#   link path            an out-of-store link to a repo-relative path
{
  config,
  lib,
  flake,
  ...
}:
let
  cfg = config.dotfiles;

  # Host first, so its files win. `flake` is the flake that defines the host,
  # so these read your repo.
  places = map (dir: "${flake}/${dir}") dirs;
  dirs = [
    cfg.configDir
    "config"
  ];

  resolve =
    path:
    lib.mapNullable (dir: "${dir}/${path}") (
      lib.findFirst (dir: builtins.pathExists "${flake}/${dir}/${path}") null dirs
    );

  # Names found under `folder` in both places, without the store path.
  inBoth =
    list: folder:
    lib.unique (
      lib.concatMap (
        place:
        let
          root = "${place}/${folder}";
        in
        lib.optionals (builtins.pathExists root) (
          map (p: builtins.unsafeDiscardStringContext (lib.removePrefix "${root}/" (toString p))) (list root)
        )
      ) places
    );
in
{
  options.dotfiles = {
    flakeDir = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.dotfiles";
      description = "Where your repo is checked out.";
    };

    configDir = lib.mkOption {
      type = lib.types.str;
      defaultText = lib.literalExpression ''"hosts/<host>/config"'';
      description = "Folder in your repo, relative to its root, with this host's own editable config files; they win over config/. darwinModules.default sets it.";
    };

    configLinks = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "starship.toml" ];
      description = "Paths to link into ~/.config, from configDir or else config/.";
    };
  };

  config = {
    lib.dotfiles = {
      inherit resolve;
      files = inBoth lib.filesystem.listFilesRecursive;
      dirs = inBoth (
        root:
        map (name: "${root}/${name}") (
          lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir root))
        )
      );
      link = path: config.lib.file.mkOutOfStoreSymlink "${cfg.flakeDir}/${path}";
    };

    # A missing file links to the host's path, and the assertion below says so.
    xdg.configFile = lib.genAttrs cfg.configLinks (path: {
      source = config.lib.dotfiles.link (
        if resolve path != null then resolve path else "${cfg.configDir}/${path}"
      );
    });

    assertions = map (path: {
      assertion = resolve path != null;
      message = "~/.config/${path} links to ${cfg.configDir}/${path} or config/${path}, but neither is in your repo.";
    }) cfg.configLinks;
  };
}
