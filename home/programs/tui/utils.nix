{ pkgs, ... }:

{
  home.packages = with pkgs; [
    acpi
    ast-grep
    bat
    btop-cuda
    cachix
    cmus
    eza
    fasd
    fd
    fzf
    go-task
    home-assistant-cli
    # jrnl
    jq
    pandoc
    pass
    pciutils
    ranger
    ripgrep
    starship
    tldr
    tree
    typescript
    universal-ctags
    usbutils
    unzip
    which
    yubikey-manager
    zoxide
  ];
}
