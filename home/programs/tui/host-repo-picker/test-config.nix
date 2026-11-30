{ pkgs, home-manager }:

let
  home = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      ../tmux.nix
      ../sesh.nix
      ../../gui/sxhkd.nix
      {
        home.username = "picker-test";
        home.homeDirectory = "/home/picker-test";
        home.stateVersion = "24.11";
        programs.tmux.extraConfig = ''
          bind-key -n C-f display-message old-picker
          bind-key w display-message old-picker
        '';
      }
    ];
  };
  vm =
    (home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs.inputs.cue-platform.packages.${pkgs.stdenv.hostPlatform.system}.tmux-window-picker =
        pkgs.emptyDirectory;
      modules = [
        ../../../../vm/agent/home/tmux.nix
        {
          home.username = "picker-test";
          home.homeDirectory = "/home/picker-test";
          home.stateVersion = "24.11";
          home.sessionVariables = {
            EDITOR = "nvim";
            DISABLE_AUTOUPDATER = "1";
          };
        }
      ];
    }).config;
  picker = import ./. { inherit pkgs; };
in
pkgs.linkFarm "host-repo-picker-test-config" [
  {
    name = "tmux.conf";
    path = home.config.xdg.configFile."tmux/tmux.conf".source;
  }
  {
    name = "vm-tmux.conf";
    path = pkgs.writeText "vm-tmux-test.conf" vm.programs.tmux.extraConfig;
  }
  {
    name = "repos.toml";
    path = home.config.xdg.configFile."tmux/repos.toml".source;
  }
  {
    name = "sxhkdrc";
    path = home.config.xdg.configFile."sxhkd/sxhkdrc".source;
  }
  {
    name = "sesh.toml";
    path = home.config.xdg.configFile."sesh/sesh.toml".source;
  }
  {
    name = "vm-sesh.toml";
    path = vm.palekiwi.repos.seshToml;
  }
  {
    name = "status";
    path = import ../tmux/status-repo.nix { inherit pkgs; };
  }
  {
    name = "picker";
    path = picker;
  }
]
