# Every secret the egress proxy can read is declared here and nowhere else.
# Only read-only scoped tokens may be added. Accepted exceptions without
# scopes: typesafe and the model provider API keys (anthropic, gemini, zai).
# airbrake is unscoped and only allowed because the proxy restricts it to
# GET under its read paths (methods/paths). A rule names either a SOPS
# `secret` or a `minted` token from minted-tokens.nix, written by
# agent-proxy-token-refresh and re-read by the proxy on change.
# Never add jira/token (read-write).
{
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
    minted = "gcp";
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
    minted = "gcp";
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
    minted = "ga";
    placeholder = "PLACEHOLDER-ga";
    hosts = [ "analyticsdata.googleapis.com" ];
    methods = [ "POST" ];
    paths = [ "/mcp/v1" "/v1alpha/properties/311767619:runFunnelReport" ];
  };
}
