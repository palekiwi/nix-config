{ pkgs, ... }:
{
  home.packages = [
    pkgs.uv
    (pkgs.writeShellApplication {
      name = "py-init";
      runtimeInputs = [ pkgs.uv ];
      text = builtins.readFile ./py-init.sh;
    })
  ];

  xdg.configFile."uv/uv.toml".text = ''
    python-preference = "only-managed"
  '';

  xdg.configFile."direnv/lib/uv.sh".source = ./uv.sh;
}
