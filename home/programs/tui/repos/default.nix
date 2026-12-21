{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib) mkOption types;
  cfg = config.palekiwi.repos;
  toml = pkgs.formats.toml { };

  variant = types.submodule {
    options.startupCommand = mkOption { type = types.str; };
  };

  entry = types.submodule ({
    options = {
      path = mkOption {
        type = types.str;
        description = "Absolute or ~/ directory, kept as a string so it is never copied to the store.";
      };
      sesh = {
        enable = mkOption {
          type = types.bool;
          default = true;
        };
        name = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Defaults to <group>/<name>.";
        };
        startupCommand = mkOption {
          type = types.nullOr types.str;
          default = null;
        };
        variants = mkOption {
          type = types.attrsOf variant;
          default = { };
          description = "Extra sesh sessions named <sesh.name>/<variant> in the same path.";
        };
      };
    };
  });

  session = types.submodule {
    options = {
      name = mkOption { type = types.str; };
      path = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
      startupCommand = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
    };
  };

  renderSession =
    s:
    lib.filterAttrs (_: v: v != null) {
      inherit (s) name path;
      startup_command = s.startupCommand;
    };

  entries = lib.concatLists (
    lib.mapAttrsToList (group: lib.mapAttrsToList (name: e: { inherit group name; } // e)) cfg.entries
  );

  seshName = e: if e.sesh.name == null then "${e.group}/${e.name}" else e.sesh.name;

  seshEntries = lib.filter (e: e.sesh.enable) entries;

  sessions =
    lib.concatMap (
      e:
      [
        {
          inherit (e) path;
          inherit (e.sesh) startupCommand;
          name = seshName e;
        }
      ]
      ++ lib.mapAttrsToList (v: x: {
        name = "${seshName e}/${v}";
        inherit (e) path;
        inherit (x) startupCommand;
      }) e.sesh.variants
    ) seshEntries
    ++ cfg.sesh.extraSessions;

  groups = lib.mapAttrs (group: lib.mapAttrs (name: e: e.path)) cfg.entries;

  duplicates =
    names: lib.attrNames (lib.filterAttrs (_: v: lib.length v > 1) (lib.groupBy lib.id names));
  seshDuplicates = duplicates (map (s: s.name) sessions);
in
{
  imports = [ ./registry.nix ];

  options.palekiwi.repos = {
    entries = mkOption {
      type = types.attrsOf (types.attrsOf entry);
      default = { };
      description = "Repositories keyed by picker workspace name.";
    };
    sesh = {
      extraSessions = mkOption {
        type = types.listOf session;
        default = [ ];
        description = "Sesh sessions that are not repositories (ssh hosts, tools).";
      };
      settings = mkOption {
        type = toml.type;
        default = { };
        description = "Top-level sesh.toml settings such as dir_length and default_session.";
      };
    };
    reposToml = mkOption {
      type = types.package;
      readOnly = true;
    };
    seshToml = mkOption {
      type = types.package;
      readOnly = true;
    };
  };

  config = {
    assertions = [
      {
        assertion = seshDuplicates == [ ];
        message = "palekiwi.repos: duplicate sesh session names: ${toString seshDuplicates}";
      }
    ];

    palekiwi.repos = {
      reposToml = toml.generate "repos.toml" { inherit groups; };
      seshToml = toml.generate "sesh.toml" (
        cfg.sesh.settings // { session = map renderSession sessions; }
      );
    };
  };
}
