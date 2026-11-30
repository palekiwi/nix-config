{
  pkgs,
  inputs,
  config,
  ...
}:
let
  runEnvironment = (pkgs.formats.keyValue { }).generate "cue-supervisor-environment" {
    EDITOR = config.home.sessionVariables.EDITOR;
    DISABLE_AUTOUPDATER = config.home.sessionVariables.DISABLE_AUTOUPDATER;
  };
in
{
  imports = [ inputs.cue-platform.homeModules.cue-platform ];

  programs.cue-platform = {
    enable = true;
    supervisor.environmentFiles = [
      "/etc/agent-vm/environment"
      runEnvironment
    ];
  };
}
