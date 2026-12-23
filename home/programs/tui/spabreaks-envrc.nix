{ config, lib, ... }:

with lib;

let
  cfg = config.modules.spabreaks.envrc;

  ensureNewline = s: if s == "" || hasSuffix "\n" s then s else "${s}\n";

  envrc =
    s:
    "source_env_if_exists .envrc.local\n"
    + optionalString (s.flake != false) ''

      use flake${optionalString (s.flake != true) " ${s.flake}"}
    '';

  envrcLocal =
    name: s:
    concatStringsSep "\n" (
      filter (p: p != "") (
        map ensureNewline [
          cfg.local.common
          (optionalString (s.rspec != null) "export RSPEC_RUNNER_CMD='${s.rspec}'")
          s.extra
          (cfg.local.repos.${name} or "")
        ]
      )
    );

  files =
    name:
    let
      s = cfg.settings.${name};
    in
    {
      "code/spabreaks/${name}/.envrc.local".text = envrcLocal name s;
    }
    // optionalAttrs (!s.tracked) {
      "code/spabreaks/${name}/.envrc".text = envrc s;
    };

  repoSettings = types.submodule {
    options = {
      flake = mkOption {
        type = types.either types.bool types.str;
        default = false;
      };
      rspec = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
      extra = mkOption {
        type = types.lines;
        default = "";
      };
      tracked = mkOption {
        type = types.bool;
        default = false;
      };
    };
  };
in
{
  options.modules.spabreaks.envrc = {
    enable = mkEnableOption "managed .envrc and .envrc.local for spabreaks repos";

    repos = mkOption {
      type = types.listOf types.str;
      default = [
        "agent-sandbox"
        "agent-sandbox-home"
        "ai-assets"
        "apache-airflow"
        "blog"
        "booking-transform"
        "bq-views"
        "contacts"
        "customer-portal"
        "esign-api"
        "esign-frontend"
        "finance-tools"
        "my-account"
        "reviews"
        "sb-scripts"
        "spabreaks"
        "terraform"
        "voucher-portal"
        "wss"
        "wss-data"
      ];
    };

    settings = mkOption {
      type = types.attrsOf repoSettings;
      default = { };
    };

    local = {
      common = mkOption {
        type = types.lines;
        default = "";
      };
      repos = mkOption {
        type = types.attrsOf types.lines;
        default = { };
      };
    };
  };

  config = mkIf cfg.enable {
    modules.spabreaks.envrc.settings = mkMerge [
      (genAttrs cfg.repos (_: { }))
      {
        agent-sandbox.tracked = mkDefault true;
        booking-transform.flake = mkDefault true;
        contacts.flake = mkDefault true;
        customer-portal.rspec = mkDefault "docker compose exec -it test bundle exec rspec";
        voucher-portal = {
          flake = mkDefault true;
          rspec = mkDefault "docker compose exec -it test bundle exec rspec --require app.rb";
        };
        wss = {
          flake = mkDefault true;
          rspec = mkDefault ''docker compose run --rm --name specs_whitesales whitesales "script/runspecs.sh {files}"'';
        };
        my-account = {
          flake = mkDefault true;
          rspec = mkDefault "docker compose run --rm -T test bundle exec rspec";
        };
        reviews = {
          flake = mkDefault true;
          rspec = mkDefault "docker compose exec -T test bundle exec rspec";
        };
        spabreaks = {
          flake = mkDefault ".#default";
          rspec = mkDefault "docker compose exec -it test bundle exec rspec";
        };
        terraform.extra = mkDefault "export NIXPKGS_ALLOW_UNFREE=1";
        finance-tools.tracked = mkDefault true;
      }
    ];

    home.file = mkMerge (map files cfg.repos);
  };
}
