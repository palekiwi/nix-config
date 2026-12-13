{ pkgs }:

pkgs.writeShellApplication {
  name = "dmenu_xrandr";
  runtimeInputs = with pkgs; [
    xrandr
    coreutils
  ];
  text = ''
    exec ${pkgs.nushell}/bin/nu ${./xrandr.nu} "$@"
  '';
}
