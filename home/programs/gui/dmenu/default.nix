{ pkgs, lib, ... }:

[
  (import ./activity_log.nix { inherit pkgs; })
  (import ./audio-sinks.nix { inherit pkgs; })
  (import ./hass.nix { inherit pkgs lib; })
  (import ./process.nix { inherit pkgs; })
  (import ./quit.nix { inherit pkgs; })
  (import ./remote-tmux.nix { inherit pkgs; })
  (import ./remote-projects.nix { inherit pkgs; })
  (import ./dmenu_wrapped_run.nix { inherit pkgs; })
  (import ./tmux.nix { inherit pkgs; })
  (import ./windows.nix { inherit pkgs; })
  (import ./xrandr.nix { inherit pkgs; })
]
