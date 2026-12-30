{ lib, pkgs, utils, ... }:
let
  tap = "vm-agent";
  listenAddr = "10.77.0.1";
  guestAddr = "10.77.0.2";
  port = 3128;
  user = "agent-proxy";
  tapUnit = "microvm-tap-interfaces@agent.service";
  secretsDir = "/run/secrets/agent-proxy";
  tokenDir = "/run/agent-proxy-gcp-tokens";
  deniedUpstream = [
    "0.0.0.0/8"
    "10.0.0.0/8"
    "100.64.0.0/10"
    "127.0.0.0/8"
    "169.254.0.0/16"
    "172.16.0.0/12"
    "192.168.0.0/16"
    "224.0.0.0/4"
    "192.0.0.0/24"
    "192.0.2.0/24"
    "198.18.0.0/15"
    "198.51.100.0/24"
    "203.0.113.0/24"
    "240.0.0.0/4"
    "::/0"
  ];
  guard = import ../agent-port-guard.nix {
    name = "agent-proxy-guard";
    inherit
      port
      tap
      guestAddr
      listenAddr
      ;
  };

  rules = import ./rules.nix;
  gcpTokens = import ./gcp-tokens.nix;

  headerOf = r: r.header or "authorization";
  secretFileOf = name: r:
    if r ? gcpToken then "${tokenDir}/${r.gcpToken}" else "${secretsDir}/${name}";
  rulesFile = pkgs.writeText "agent-egress-proxy-rules.json" (builtins.toJSON
    (lib.mapAttrsToList (name: r: {
      inherit name;
      inherit (r) placeholder hosts;
      secret_file = secretFileOf name r;
      reload = r ? gcpToken;
      header = headerOf r;
      methods = r.methods or null;
      paths = r.paths or null;
      basic_user = r.basicUser or null;
    }) rules));
  interceptHosts = lib.unique (lib.concatMap (r: r.hosts) (lib.attrValues rules));
  allowHosts = "^(${lib.concatMapStringsSep "|" lib.escapeRegex interceptHosts}):443$";

  sopsRules = lib.filterAttrs (_: r: r ? secret) rules;
  gcpRules = lib.filterAttrs (_: r: r ? gcpToken) rules;
  ambiguousRules = lib.attrNames (lib.filterAttrs (_: r: (r ? secret) == (r ? gcpToken)) rules);
  unknownGcpTokens = lib.subtractLists (lib.attrNames gcpTokens)
    (lib.mapAttrsToList (_: r: r.gcpToken) gcpRules);
  placeholders = lib.mapAttrsToList (_: r: r.placeholder) rules;
  overlapping = lib.filter (a: lib.any (b: a != b && lib.hasInfix a b) placeholders) placeholders;
in
{
  imports = [
    (import ./gcp-token-refresh.nix {
      inherit tokenDir gcpTokens;
      group = user;
    })
  ];

  assertions = [
    {
      assertion = overlapping == [ ];
      message = "agent-egress-proxy: placeholder is a substring of another: ${toString overlapping}";
    }
    {
      assertion = lib.length (lib.unique placeholders) == lib.length placeholders;
      message = "agent-egress-proxy: duplicate placeholders";
    }
    {
      assertion = ambiguousRules == [ ];
      message = "agent-egress-proxy: rules need exactly one of secret or gcpToken: ${toString ambiguousRules}";
    }
    {
      assertion = unknownGcpTokens == [ ];
      message = "agent-egress-proxy: rules use undeclared gcp tokens: ${toString unknownGcpTokens}";
    }
  ];

  sops.secrets = {
    "agent-proxy/ca" = {
      owner = user;
    };
  } // lib.mapAttrs' (name: r: lib.nameValuePair "agent-proxy/${name}" {
    key = r.secret;
    owner = user;
  }) sopsRules;

  users.users.${user} = {
    isSystemUser = true;
    group = user;
  };
  users.groups.${user} = { };

  systemd.services.agent-egress-proxy = {
    description = "Egress proxy for the agent microVM";
    bindsTo = [ tapUnit ];
    after = [ tapUnit ];
    before = [ "microvm@agent.service" ];
    wantedBy = [ "microvm@agent.service" ];
    environment = {
      AGENT_PROXY_RULES = rulesFile;
    };
    serviceConfig = {
      User = user;
      Group = user;
      RuntimeDirectory = "agent-egress-proxy";
      RuntimeDirectoryMode = "0700";
      ExecStartPre = pkgs.writeShellScript "agent-egress-proxy-confdir" ''
        install -m 0600 ${secretsDir}/ca "$RUNTIME_DIRECTORY/mitmproxy-ca.pem"
      '';
      ExecStart = utils.escapeSystemdExecArgs [
        (lib.getExe' pkgs.mitmproxy "mitmdump")
        "--mode" "regular@${toString port}"
        "--listen-host" listenAddr
        "--set" "confdir=/run/agent-egress-proxy"
        "--set" "allow_hosts=${allowHosts}"
        "--set" "flow_detail=0"
        "--set" "termlog_verbosity=warn"
        "--set" "stream_large_bodies=1m"
        "-s" "${./egress.py}"
      ];
      Restart = "on-failure";
      RestartSec = 2;

      IPAddressAllow = [ "${guestAddr}/32" ];
      IPAddressDeny = deniedUpstream;

      CapabilityBoundingSet = "";
      NoNewPrivileges = true;
      PrivateTmp = true;
      PrivateDevices = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectKernelLogs = true;
      ProtectControlGroups = true;
      ProtectClock = true;
      ProtectHostname = true;
      ProtectProc = "invisible";
      ProcSubset = "pid";
      RestrictAddressFamilies = [ "AF_INET" "AF_UNIX" ];
      MemoryMax = "1G";
      TasksMax = 256;
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      LockPersonality = true;
      SystemCallArchitectures = "native";
      SystemCallFilter = [ "@system-service" "~@privileged" ];
      UMask = "0077";
    };
  };

  networking.firewall.extraCommands = lib.mkAfter guard.start;
  networking.firewall.extraStopCommands = guard.stop;
}
