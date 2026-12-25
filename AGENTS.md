# nix-config

NixOS and home-manager configuration of the host and the agent VM
system (`vm/agent/`). The host deploys from master, and casm-home pins
master.

- Merging to master and deploying need the operator's approval.
  Integrate by merge; never rebase or force-push master.
- Validate the affected NixOS or home-manager configuration before
  asking to merge.
- Never point an input at a feature branch.
- Host and guest checkouts are independent. Before advancing a host
  branch, fast-forward only; on divergence stop and agree with the
  operator. Never reset away host work, and never delete a branch or
  worktree without approval.
- The VM's user space lives in casm-home; edit it there. casm-home
  imports from this repository, never the reverse. Move a package
  between the two in one change; never install it in both.
