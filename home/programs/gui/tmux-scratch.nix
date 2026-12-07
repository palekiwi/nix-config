{ pkgs }:

pkgs.writeShellApplication {
  name = "tmux-scratch";
  runtimeInputs = with pkgs; [
    tmux
    kitty
    wmctrl
    hostname
  ];
  text = builtins.readFile ./tmux-scratch.sh;
}
