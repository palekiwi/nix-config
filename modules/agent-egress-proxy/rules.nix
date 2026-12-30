# Read-only credentials only.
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
    placeholder = "SANDBOX-PLACEHOLDER-jira";
    hosts = [ "api.atlassian.com" ];
    methods = [ "GET" ];
    paths = [ "/ex/jira/f9c22791-6b2e-4605-b14a-74ca9f03a46a/rest/" ];
  };
  confluence = {
    secret = "atlassian/confluence/sandbox_token";
    placeholder = "SANDBOX-PLACEHOLDER-confluence";
    hosts = [ "api.atlassian.com" ];
    methods = [ "GET" ];
    paths = [ "/ex/confluence/f9c22791-6b2e-4605-b14a-74ca9f03a46a/wiki/" ];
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
  contentful = {
    secret = "spabreaks/contentful_api_key";
    placeholder = "TODO";
    hosts = [ "graphql.contentful.com" ];
    methods = [ "GET" "POST" ];
    paths = [ "/content/v1/spaces/bu3up4ijy7vs" ];
  };
  gcp = {
    gcpToken = "gcp";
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
    gcpToken = "gcp";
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
    gcpToken = "ga";
    placeholder = "PLACEHOLDER-ga";
    hosts = [ "analyticsdata.googleapis.com" ];
    methods = [ "POST" ];
    paths = [ "/mcp/v1" "/v1alpha/properties/311767619:runFunnelReport" ];
  };
}
