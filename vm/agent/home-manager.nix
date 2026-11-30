{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.kitty.terminfo
    pkgs.gh
    pkgs.jq
  ];
}
