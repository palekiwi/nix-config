{ pkgs }:

pkgs.writers.writeNuBin "dmenu_remote_projects" ''
  def main [
    host: string
    --prefix: string
    --class: string
  ] {
    let prefix = ($prefix | default $host)
    let class = ($class | default $prefix)

    let remote = (do {
      run-external "ssh" $host "cue context list --scope store --filter metadata.kind=project; echo; tmux list-sessions -F '#S' 2>/dev/null; true"
    } | complete)
    if $remote.exit_code != 0 {
      run-external "notify-send" "Projects" $"Could not retrieve projects from ($host)"
      exit 1
    }

    let parts = ($remote.stdout | split row "\n\n")
    let projects = ($parts | first | lines | where {|l| $l != "" })
    let running = ($parts | skip 1 | str join "\n" | lines)

    if ($projects | is-empty) {
      run-external "notify-send" "Projects" $"No projects on ($host)"
      exit 1
    }

    let rows = ($projects | each {|a|
      let p = ($a | split row "/")
      {
        address: $a
        slug: ($p | last)
        scope: ($p | first 2 | str join "/")
        running: ($a in $running)
      }
    } | sort-by -r running)

    let options = ($rows
      | each {|r| $"($r.slug),($r.scope),(if $r.running { "*" } else { " " })" }
      | str join "\n"
      | run-external "column" "-s," "-t")

    let launcher_args = ["-dmenu" "-i" "-format" "i" "-theme-str" "window { width: 40%; location: center; }" "-p" $"($prefix) projects"]
    let choice = (do { $options | run-external "rofi" ...$launcher_args } | complete)
    if $choice.exit_code != 0 or ($choice.stdout | str trim | is-empty) {
      exit 1
    }

    let address = ($rows | get ($choice.stdout | str trim | into int) | get address)
    let window_title = $"($prefix):($address)"

    let focused = (do { run-external "wmctrl" "-Fa" $window_title } | complete | get exit_code) == 0
    if not $focused {
      run-external "kitty" "--class" $class "-e" "ssh" $host "-t" "cue-project-session" $address
    }
  }
''
