{ ... }:

{
  programs.readline = {
    enable = true;
    bindings."Control-o" = "edit-and-execute-command";
  };
}
