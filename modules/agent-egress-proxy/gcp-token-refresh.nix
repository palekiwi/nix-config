{ tokenDir, group, gcpTokens }:
{ config, lib, pkgs, ... }:
let
  tokenUser = "pl";
  gcloudConfig = "${config.users.users.${tokenUser}.home}/.config/spabreaks/gcloud";
  mintToken = pkgs.writeShellApplication {
    name = "agent-proxy-gcp-mint-token";
    runtimeInputs = [ pkgs.google-cloud-sdk pkgs.coreutils ];
    text = builtins.readFile ./gcp-mint-token.sh;
  };
  mintCommand = name: t: lib.escapeShellArgs [
    (lib.getExe mintToken)
    tokenDir
    name
    t.account
    (lib.concatStringsSep "," t.scopes)
  ];
in
{
  _file = ./gcp-token-refresh.nix;

  systemd.tmpfiles.rules = [ "d ${tokenDir} 2750 ${tokenUser} ${group} - -" ];

  systemd.user.services.agent-proxy-gcp-token-refresh = {
    description = "Mint short-lived GCP access tokens for the agent egress proxy";
    unitConfig.ConditionUser = tokenUser;
    environment.CLOUDSDK_CONFIG = gcloudConfig;
    script = lib.concatLines (lib.mapAttrsToList mintCommand gcpTokens);
    serviceConfig = {
      Type = "oneshot";
      UMask = "0077";
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      ReadWritePaths = [ tokenDir "-${gcloudConfig}" ];
      PrivateTmp = true;
      NoNewPrivileges = true;
    };
  };
}
