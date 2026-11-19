{
  pkgs,
  config,
  ...
}:

{
  imports = [ ./repos ];

  home.packages = with pkgs; [ sesh ];

  palekiwi.repos.entries.palekiwi.sesh.name = "palekiwi-legacy";

  xdg.configFile."sesh/sesh.toml".source = config.palekiwi.repos.seshToml;
}
