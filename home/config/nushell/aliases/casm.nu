# casm: host-side commands for the agent microVM workspace.

def "casm up" [] { sudo systemctl start microvm@agent }

def "casm down" [] { sudo systemctl stop microvm@agent }

def "casm restart" [] { sudo systemctl restart microvm@agent }

def "casm status" [] { systemctl status microvm@agent }

# Follow the guest console and boot log.
def "casm logs" [] { journalctl -u microvm@agent -f }

def "casm ip" [] { "10.77.0.2" }

# Interactive shell in the guest, or run a command: casm shell -- uptime.
# Starts in the guest path matching the host cwd; --home starts in ~.
# An interactive shell falls back to ~ when the path is missing in the guest.
def --wrapped "casm shell" [--home, ...args] {
  let dir = $env.PWD | str replace -a "'" "'\\''"
  if $home {
    ssh pl@agent-vm ...$args
  } else if ($args | is-empty) {
    let cd = $"cd '($dir)' 2>/dev/null || echo 'casm: ($dir) not in guest, using ~'"
    ssh -t pl@agent-vm $"($cd); exec bash -il"
  } else {
    ssh pl@agent-vm $"cd '($dir)' || exit 1; ($args | str join ' ')"
  }
}

const CASM_FORWARD_APPS = {
  spabreaks: [3030 8080]
}

# Forward host localhost ports to the guest: casm forward spabreaks, casm forward 3030 8080
def "casm forward" [...targets: string] {
  if ($targets | is-empty) {
    error make { msg: $"usage: casm forward <app|port>...; apps: ($CASM_FORWARD_APPS | columns | str join ', ')" }
  }
  mut ports = []
  for t in $targets {
    if $t in $CASM_FORWARD_APPS {
      $ports = $ports ++ ($CASM_FORWARD_APPS | get $t)
    } else if ($t =~ '^\d+$') {
      $ports = $ports ++ [($t | into int)]
    } else {
      error make { msg: $"unknown app or port: ($t)" }
    }
  }
  let ports = $ports | uniq
  let taken = $ports | where {|p| (^ss -Hltn $"sport = :($p)" | str trim) != "" }
  if ($taken | is-not-empty) {
    error make { msg: $"local ports already in use: ($taken | str join ', ')" }
  }
  let flags = $ports | each {|p| [-L $"($p):localhost:($p)"] } | flatten
  print $"forwarding ($ports | str join ', ') to casm, Ctrl-C to stop"
  ^ssh -N -o ExitOnForwardFailure=yes -o ControlMaster=no -o ControlPath=none ...$flags pl@agent-vm
}

def "casm proxy status" [] { systemctl status agent-egress-proxy }

def "casm proxy restart" [] { sudo systemctl restart agent-egress-proxy }

def "casm proxy logs" [] { journalctl -u agent-egress-proxy -f }

def "cx up" [] { casm up }
def "cx down" [] { casm down }
def "cx restart" [] { casm restart }
def "cx status" [] { casm status }
def "cx logs" [] { casm logs }
def "cx ip" [] { casm ip }
def --wrapped "cx shell" [--home, ...args] {
  if $home { casm shell --home ...$args } else { casm shell ...$args }
}
def "cx forward" [...targets: string] { casm forward ...$targets }
def "cx proxy status" [] { casm proxy status }
def "cx proxy restart" [] { casm proxy restart }
def "cx proxy logs" [] { casm proxy logs }

def casm-vm-repo [] {
  let url = (do -i { ^git remote get-url vm } | complete)
  if $url.exit_code != 0 {
    error make --unspanned { msg: $"no vm remote in (pwd): ($url.stderr | str trim)" }
  }
  let parts = ($url.stdout | str trim | split row ":" --number 2)
  if ($parts | length) < 2 {
    error make --unspanned { msg: $"vm remote '($parts.0)' is not host:path" }
  }
  { host: $parts.0, path: $parts.1 }
}

def casm-vm-branch [] {
  let repo = (casm-vm-repo)
  let r = (do -i { ^ssh -n $repo.host $"git -C '($repo.path)' symbolic-ref --short HEAD" } | complete)
  if $r.exit_code != 0 {
    error make --unspanned { msg: $"vm HEAD is detached or casm unreachable: ($r.stderr | str trim)" }
  }
  $r.stdout | str trim
}

def casm-local-branch [] {
  let b = (^git branch --show-current | str trim)
  if ($b | is-empty) {
    error make --unspanned { msg: "local HEAD is detached" }
  }
  $b
}

def casm-has-ref [ref: string] {
  (^git show-ref --verify --quiet $ref | complete).exit_code == 0
}

# Fast-forward the current branch to the same branch in the guest.
def "cx pull" [] {
  let b = (casm-local-branch)
  ^git fetch vm
  ^git log --oneline $"HEAD..vm/($b)"
  ^git merge --ff-only $"vm/($b)"
}

# Switch to the branch the guest's root checkout is on and fast-forward it.
def "cx follow" [] {
  let b = (casm-vm-branch)
  ^git fetch vm
  if (casm-has-ref $"refs/heads/($b)") {
    ^git switch $b
  } else {
    ^git switch -c $b --no-track $"vm/($b)"
  }
  ^git merge --ff-only $"vm/($b)"
}

# Commits and root working-tree changes that differ between host and guest.
def "cx diff" [] {
  let repo = (casm-vm-repo)
  let b = (casm-local-branch)
  ^git fetch vm --quiet
  if not (casm-has-ref $"refs/remotes/vm/($b)") {
    error make --unspanned { msg: $"vm has no branch ($b)" }
  }
  print "== host only (vm behind):"
  ^git log --oneline $"vm/($b)..HEAD"
  print "== vm only (host behind):"
  ^git log --oneline $"HEAD..vm/($b)"
  print "== host working tree:"
  ^git status --short
  print "== vm working tree:"
  ^ssh -n $repo.host $"git -C '($repo.path)' status --short"
}
