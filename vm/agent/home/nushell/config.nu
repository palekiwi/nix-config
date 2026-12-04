source ($nu.default-config-dir | path join "common.nu")

rm -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

def prompt-git-ref [] {
  let branch = (do { ^git symbolic-ref --short -q HEAD } | complete)
  if $branch.exit_code == 0 {
    return ($branch.stdout | str trim)
  }
  let rev = (do { ^git rev-parse --short -q HEAD } | complete)
  if $rev.exit_code == 0 {
    return $"@($rev.stdout | str trim)"
  }
  ""
}

$env.PROMPT_COMMAND = {||
  let dir = (pwd | str replace $nu.home-dir "~")
  let ref = (prompt-git-ref)
  let git = if ($ref | is-empty) { "" } else { $" (ansi green_bold)($ref)(ansi reset)" }
  $"(ansi blue_bold)casm(ansi reset) (ansi cyan)($dir)(ansi reset)($git)\n"
}
$env.PROMPT_COMMAND_RIGHT = ""
$env.PROMPT_INDICATOR_VI_INSERT = "> "
$env.PROMPT_INDICATOR_VI_NORMAL = ": "
