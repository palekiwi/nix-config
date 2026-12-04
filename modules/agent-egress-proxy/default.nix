{ config, lib, pkgs, utils, ... }:
let
  tap = "vm-agent";
  listenAddr = "10.77.0.1";
  guestAddr = "10.77.0.2";
  port = 3128;
  user = "agent-proxy";
  tapUnit = "microvm-tap-interfaces@agent.service";
  guard = import ../agent-port-guard.nix {
    name = "agent-proxy-guard";
    inherit
      port
      tap
      guestAddr
      listenAddr
      ;
  };
  secretsDir = "/run/secrets/agent-proxy";
  tokenDir = "/run/agent-proxy-tokens";
  tokenUser = "pl";
  gcloudConfig = "${config.users.users.${tokenUser}.home}/.config/spabreaks/gcloud";
  tokens = {
    gcp = {
      account = "agent-sandbox-readonly@sb-web-exports.iam.gserviceaccount.com";
      scopes = [ ];
    };
    ga = {
      account = "ga4-readonly@sb-web-exports.iam.gserviceaccount.com";
      scopes = [ "https://www.googleapis.com/auth/analytics.readonly" ];
    };
  };
  # Every secret the egress proxy can read is declared here and nowhere else.
  # Only read-only scoped tokens may be added. Accepted exceptions without
  # scopes: typesafe and the model provider API keys (anthropic, gemini, zai).
  # airbrake is unscoped and only allowed because the proxy restricts it to
  # GET under its read paths (methods/paths). Rules with `token` instead of
  # `secret` read a short-lived access token from tokenDir, minted by
  # agent-proxy-token-refresh and re-read by the proxy on change. gcp is a
  # token of the keyless agent-sandbox-readonly service account (metadata
  # only, no row reads). ga is an analytics.readonly token of the
  # ga4-readonly service account (Viewer on one GA4 property), limited to the
  # hosted MCP endpoint.
  # Never add jira/token (read-write).
  injections = {
    github = {
      secret = "github/palekiwi/gh_cli_readonly";
      placeholder = "PLACEHOLDER-github";
      hosts = [ "github.com" "api.github.com" ];
    };
    github-spabreaks = {
      secret = "spabreaks/github_readonly";
      placeholder = "PLACEHOLDER-gh-spabreaks";
      hosts = [ "github.com" "api.github.com" ];
    };
    typesafe = {
      secret = "typesafe/api_key";
      placeholder = "PLACEHOLDER-typesafe";
      hosts = [ "api.typesafe.ai" ];
    };
    jira = {
      secret = "jira/token_readonly";
      placeholder = "PLACEHOLDER-jira";
      hosts = [ "api.atlassian.com" ];
    };
    zai = {
      secret = "zai_coding_plan/api_key";
      placeholder = "PLACEHOLDER-zai";
      hosts = [ "api.z.ai" ];
    };
    anthropic = {
      secret = "spabreaks/anthropic/dev-02-01";
      placeholder = "PLACEHOLDER-anthropic";
      hosts = [ "api.anthropic.com" ];
      header = "x-api-key";
    };
    gemini = {
      secret = "spabreaks/google_generative_ai_api_key";
      placeholder = "PLACEHOLDER-gemini";
      hosts = [ "generativelanguage.googleapis.com" ];
      header = "x-goog-api-key";
    };
    airbrake = {
      secret = "spabreaks/airbrake_auth_token";
      placeholder = "PLACEHOLDER-airbrake";
      hosts = [ "api.airbrake.io" ];
      methods = [ "GET" ];
      paths = [ "/api/v4/projects" ];
    };
    gcp = {
      token = "gcp";
      placeholder = "PLACEHOLDER-gcp";
      hosts = [
        "geminidataanalytics.googleapis.com"
        "geminidataanalytics.eu.rep.googleapis.com"
        "bigquery.googleapis.com"
      ];
      methods = [ "GET" ];
      paths = [
        "/v1beta/projects/sb-web-exports"
        "/v1/projects/sb-web-exports"
        "/bigquery/v2/projects/sb-web-exports"
      ];
    };
    gcp-chat = {
      token = "gcp";
      placeholder = "PLACEHOLDER-gda-chat";
      hosts = [
        "geminidataanalytics.googleapis.com"
        "geminidataanalytics.eu.rep.googleapis.com"
      ];
      methods = [ "POST" ];
      paths = [
        "/v1beta/projects/sb-web-exports/locations/eu:chat"
        "/v1beta/projects/sb-web-exports/locations/global:chat"
      ];
    };
    ga = {
      token = "ga";
      placeholder = "PLACEHOLDER-ga";
      hosts = [ "analyticsdata.googleapis.com" ];
      methods = [ "POST" ];
      paths = [ "/mcp/v1" "/v1alpha/properties/311767619:runFunnelReport" ];
    };
  };
  headerOf = r: r.header or "authorization";
  secretFileOf = name: r:
    if r ? token then "${tokenDir}/${r.token}" else "${secretsDir}/${name}";
  sopsInjections = lib.filterAttrs (_: r: r ? secret) injections;
  sourceErrors = lib.attrNames (lib.filterAttrs
    (_: r: (r ? secret) == (r ? token) || (r ? token && !(tokens ? ${r.token})))
    injections);
  mintToken = name: t: ''
    token=$(gcloud auth print-access-token \
      --impersonate-service-account=${lib.escapeShellArg t.account}${
        lib.optionalString (t.scopes != [ ])
          " --scopes=${lib.escapeShellArg (lib.concatStringsSep "," t.scopes)}"})
    if [ -z "$token" ]; then
      echo "empty token for ${name}" >&2
      exit 1
    fi
    tmp=$(mktemp ${tokenDir}/.${name}.XXXXXX)
    printf '%s\n' "$token" > "$tmp"
    chmod 0640 "$tmp"
    mv -f "$tmp" ${tokenDir}/${name}
    echo "refreshed ${name}"
  '';
  rulesFile = pkgs.writeText "agent-egress-proxy-rules.json" (builtins.toJSON
    (lib.mapAttrsToList (name: r: {
      inherit name;
      inherit (r) placeholder hosts;
      secret_file = secretFileOf name r;
      reload = r ? token;
      header = headerOf r;
      methods = r.methods or null;
      paths = r.paths or null;
    }) injections));
  interceptHosts = lib.unique (lib.concatMap (r: r.hosts) (lib.attrValues injections));
  allowHosts = "^(${lib.concatMapStringsSep "|" lib.escapeRegex interceptHosts}):443$";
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
  placeholders = lib.mapAttrsToList (_: r: r.placeholder) injections;
  overlapping = lib.filter (a: lib.any (b: a != b && lib.hasInfix a b) placeholders) placeholders;
in
{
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
      assertion = sourceErrors == [ ];
      message = "agent-egress-proxy: rules need exactly one of secret or a known token: ${toString sourceErrors}";
    }

  ];

  sops.secrets = {
    "agent-proxy/ca" = {
      owner = user;
    };
  } // lib.mapAttrs' (name: r: lib.nameValuePair "agent-proxy/${name}" {
    key = r.secret;
    owner = user;
  }) sopsInjections;

  users.users.${user} = {
    isSystemUser = true;
    group = user;
  };
  users.groups.${user} = { };

  systemd.tmpfiles.rules = [ "d ${tokenDir} 2750 ${tokenUser} ${user} - -" ];

  systemd.services.agent-proxy-token-refresh = {
    description = "Mint short-lived GCP access tokens for the agent egress proxy";
    path = [ pkgs.google-cloud-sdk pkgs.coreutils ];
    environment.CLOUDSDK_CONFIG = gcloudConfig;
    script = ''
      set -euo pipefail
      ${lib.concatStrings (lib.mapAttrsToList mintToken tokens)}
    '';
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
