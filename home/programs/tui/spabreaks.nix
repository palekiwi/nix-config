{ config, pkgs, lib, ... }:

with lib;

let
  cfg = config.modules.spabreaks;

  projectConfigs = {
    booking-transform = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    customer-portal = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    esign-api = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    esign-frontend = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    my-account = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    voucher-portal = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    spabreaks = {
      gitHooks = {
        pre-commit = ../../config/spabreaks/spabreaks/git/hooks/pre-commit;
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    terraform = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };

    wss = {
      gitHooks = {
        post-checkout = ../../config/spabreaks/git/hooks/post-checkout;
        post-merge = ../../config/spabreaks/git/hooks/post-merge;
      };
    };
  };

  mkProjectFiles = projectName: config: let
    basePath = "code/spabreaks/${projectName}";
  in
    lib.optionalAttrs (config ? gitHooks) (
      lib.mapAttrs' (hookName: hookPath:
        lib.nameValuePair "${basePath}/.git/hooks/${hookName}" { source = hookPath; }
      ) config.gitHooks
    );

  allProjectFiles = lib.foldl' (acc: name:
    acc // (mkProjectFiles name projectConfigs.${name})
  ) {} (builtins.attrNames projectConfigs);
in
{
  options.modules.spabreaks = {
    enable = mkEnableOption "enable Spabreaks";
  };

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      docker-compose
      gcc
      gnumake
      (google-cloud-sdk.withExtraComponents [google-cloud-sdk.components.gke-gcloud-auth-plugin])
      lastpass-cli
      sb-scripts
      sops
      terraform-ls
    ] ++ lib.optionals config.gui [
      slack
    ] ++ (import ./scripts/spabreaks/default.nix { inherit pkgs; });

    # home.file = allProjectFiles;
  };
}
