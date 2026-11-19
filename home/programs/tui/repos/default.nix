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

  entry = types.submodule (
    { name, ... }:
    {
      options = {
        path = mkOption {
          type = types.str;
          description = "Absolute or ~/ directory, kept as a string so it is never copied to the store.";
        };
        group = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Host repo picker workspace; null leaves the repo out of repos.toml.";
        };
        host.name = mkOption {
          type = types.strMatching "[a-zA-Z0-9_-]+";
          default = name;
        };
        sesh = {
          enable = mkOption {
            type = types.bool;
            default = true;
          };
          name = mkOption {
            type = types.str;
            default = name;
          };
          startupCommand = mkOption {
            type = types.nullOr types.str;
            default = "_tmux_git-repo";
          };
          variants = mkOption {
            type = types.attrsOf variant;
            default = { };
            description = "Extra sesh sessions named <sesh.name>/<variant> in the same path.";
          };
        };
      };
    }
  );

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

  seshEntries = lib.filter (e: e.sesh.enable) (lib.attrValues cfg.entries);

  sessions =
    lib.concatMap (
      e:
      [
        {
          inherit (e.sesh) name startupCommand;
          inherit (e) path;
        }
      ]
      ++ lib.mapAttrsToList (v: x: {
        name = "${e.sesh.name}/${v}";
        inherit (e) path;
        inherit (x) startupCommand;
      }) e.sesh.variants
    ) seshEntries
    ++ cfg.sesh.extraSessions;

  hostEntries = lib.filter (e: e.group != null) (lib.attrValues cfg.entries);

  groups = lib.foldl' (
    acc: e: lib.recursiveUpdate acc { ${e.group}.${e.host.name} = e.path; }
  ) { } hostEntries;

  duplicates =
    names: lib.attrNames (lib.filterAttrs (_: v: lib.length v > 1) (lib.groupBy lib.id names));
  seshDuplicates = duplicates (map (s: s.name) sessions);
  hostDuplicates = duplicates (map (e: "${e.group}/${e.host.name}") hostEntries);
in
{
  imports = [ ./registry.nix ];

  options.palekiwi.repos = {
    entries = mkOption {
      type = types.attrsOf entry;
      default = { };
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
      {
        assertion = hostDuplicates == [ ];
        message = "palekiwi.repos: duplicate host repo names: ${toString hostDuplicates}";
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
