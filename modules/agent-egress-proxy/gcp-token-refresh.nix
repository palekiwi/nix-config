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
  unit = "agent-proxy-gcp-token-refresh";
  onFailure = pkgs.writeShellApplication {
    name = "agent-proxy-gcp-token-refresh-failed";
    runtimeInputs = [ config.systemd.package pkgs.libnotify ];
    text = builtins.readFile ./gcp-token-refresh-failed.sh;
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

  systemd.user.services.${unit} = {
    description = "Mint short-lived GCP access tokens for the agent egress proxy";
    unitConfig.ConditionUser = tokenUser;
    after = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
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
      ExecStartPost = "${config.systemd.package}/bin/systemctl --user start --no-block ${unit}.timer";
      ExecStopPost = "${lib.getExe onFailure} ${unit}.timer ${unit}.path";
    };
  };

  systemd.user.timers.${unit} = {
    description = "Periodic GCP token refresh for the agent egress proxy";
    unitConfig.ConditionUser = tokenUser;
    timerConfig.OnUnitActiveSec = "45min";
  };

  systemd.user.paths.${unit} = {
    description = "GCP token refresh on spabreaks gcloud login";
    unitConfig.ConditionUser = tokenUser;
    wantedBy = [ "default.target" ];
    pathConfig.PathChanged = "${gcloudConfig}/credentials.db";
  };
}
