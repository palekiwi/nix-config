# nix-config

NixOS and home-manager configuration of the host and the agent VM system. The
host deploys from master, and casm-home pins master.

- Validate the affected NixOS or home-manager configuration before asking to
  merge.
- The VM's user space lives in casm-home; edit it there. casm-home imports from
  this repository, never the reverse. Move a package between the two in one
  change; never install it in both.
