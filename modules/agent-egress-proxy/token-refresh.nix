{ tokenDir, group, mintedTokens }:
{ config, lib, pkgs, ... }:
let
  tokenUser = "pl";
  gcloudConfig = "${config.users.users.${tokenUser}.home}/.config/spabreaks/gcloud";
  mintToken = pkgs.writeShellApplication {
    name = "agent-proxy-mint-token";
    runtimeInputs = [ pkgs.google-cloud-sdk pkgs.coreutils ];
    text = builtins.readFile ./mint-token.sh;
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
  _file = ./token-refresh.nix;

  systemd.tmpfiles.rules = [ "d ${tokenDir} 2750 ${tokenUser} ${group} - -" ];

  systemd.services.agent-proxy-token-refresh = {
    description = "Mint short-lived GCP access tokens for the agent egress proxy";
    environment.CLOUDSDK_CONFIG = gcloudConfig;
    script = lib.concatLines (lib.mapAttrsToList mintCommand mintedTokens);
    serviceConfig = {
      Type = "oneshot";
      User = tokenUser;
      UMask = "0077";
      ProtectSystem = "strict";
      ProtectHome = "read-only";
      ReadWritePaths = [ tokenDir "-${gcloudConfig}" ];
      PrivateTmp = true;
      NoNewPrivileges = true;
    };
  };
}
