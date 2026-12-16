{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.kitty.terminfo
    pkgs.jq
  ];
}
