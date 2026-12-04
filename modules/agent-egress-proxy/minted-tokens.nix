# Short-lived access tokens minted by agent-proxy-token-refresh through
# impersonation of keyless service accounts. gcp is a token of
# agent-sandbox-readonly (metadata only, no row reads). ga is an
# analytics.readonly token of ga4-readonly (Viewer on one GA4 property),
# limited to the hosted MCP endpoint.
{
  gcp = {
    account = "agent-sandbox-readonly@sb-web-exports.iam.gserviceaccount.com";
    scopes = [ ];
  };
  ga = {
    account = "ga4-readonly@sb-web-exports.iam.gserviceaccount.com";
    scopes = [ "https://www.googleapis.com/auth/analytics.readonly" ];
  };
}
