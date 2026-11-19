{
  pkgs,
  config,
  ...
}:

{
  imports = [ ./repos ];

  home.packages = with pkgs; [ sesh ];

  xdg.configFile."sesh/sesh.toml".source = config.palekiwi.repos.seshToml;
}
