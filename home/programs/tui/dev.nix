{ pkgs, ... }:

{
  imports = [ ./python.nix ];

  home.packages = with pkgs; [
    gnumake
    go
    lua
    lua-language-server
    nixd
    nixpkgs-fmt
    prettier
    typescript-language-server
    nodejs_24
    python3
    rustup
    taplo
    tree-sitter
    universal-ctags
    vscode-langservers-extracted
  ];

  home.file.".npmrc".text = ''
    prefix=~/.npm-global
  '';
}
