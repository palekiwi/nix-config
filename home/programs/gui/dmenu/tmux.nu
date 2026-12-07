def run_rofi []: list<string> -> string {
    $in
    | uniq
    | str join "\n"
    | column -s, -t
    | rofi -dmenu -i -theme-str "window { width: 40%; height: 50%; location: center; }" -p "Tmux sessions"
}

def build_options [tmux: bool] {
    let tmux_flag = if $tmux { "--tmux" } else { "" }
    let sessions = sesh list --json $tmux_flag | from json

    $sessions
    | each { |session|
        $"($session.Score),($session.Name),($session.Src),($session.Path)"
    }
    | each {|item| $item | split row "," | skip 1 | str join ","}
}

def main [
    --tmux
] {
    let choice = (build_options $tmux | run_rofi)

    if ($choice | is-empty) {
        exit 1
    }

    let session_name = ($choice | split row " " | get 0)

    let window_title = $"(^hostname -s | str trim):($session_name | str replace --all --regex '[.:]' '_')"

    if (do { wmctrl -Fa $window_title } | complete | get exit_code) != 0 {
        kitty --class host -e sesh connect $session_name
    }
}
