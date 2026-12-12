{ pkgs, ... }:
{
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      bzip2
      expat
      glib
      libffi
      ncurses
      openssl
      sqlite
      stdenv.cc.cc.lib
      util-linux
      xz
      zlib
      zstd
    ];
  };
}
