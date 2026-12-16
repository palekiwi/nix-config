{
  writeShellApplication,
  symlinkJoin,
  git,
  gh,
}:
let
  wrapper = writeShellApplication {
    name = "gh";
    runtimeInputs = [ git ];
    text = ''
      is_spabreaks() {
        local v="''${1,,}"
        case "$v" in
          spabreaks/* | */spabreaks/* | *:spabreaks/*) return 0 ;;
        esac
        v="''${v#/}"
        case "$v" in
          repos/spabreaks | orgs/spabreaks | users/spabreaks) return 0 ;;
          repos/spabreaks/* | orgs/spabreaks/* | users/spabreaks/*) return 0 ;;
          spabreaks) return 0 ;;
        esac
        return 1
      }

      pick() {
        local explicit="" prev="" arg
        for arg in "$@"; do
          case "$prev" in
            -R | --repo | --owner) explicit="$arg" ;;
          esac
          case "$arg" in
            --repo=* | --owner=*) explicit="''${arg#*=}" ;;
            -R?*) explicit="''${arg#-R}" ;;
          esac
          prev="$arg"
        done
        if [ -n "$explicit" ]; then
          is_spabreaks "$explicit"
          return
        fi
        for arg in "$@"; do
          case "''${arg,,}" in
            spabreaks) continue ;;
          esac
          is_spabreaks "$arg" && return 0
        done
        if [ -n "''${GH_REPO:-}" ]; then
          is_spabreaks "$GH_REPO"
          return
        fi
        local remotes
        remotes=$(git remote -v 2>/dev/null || true)
        case "''${remotes,,}" in
          */spabreaks/* | *:spabreaks/*) return 0 ;;
        esac
        return 1
      }

      token="''${GH_TOKEN:-}"
      if [ -z "$token" ] || [ "$token" = PLACEHOLDER-github ]; then
        if pick "$@"; then
          export GH_TOKEN=PLACEHOLDER-gh-spabreaks
        else
          export GH_TOKEN=PLACEHOLDER-github
        fi
      fi
      exec ${gh}/bin/gh "$@"
    '';
  };
in
symlinkJoin {
  name = "gh-placeholder-${gh.version}";
  paths = [ gh ];
  postBuild = ''
    rm $out/bin/gh
    ln -s ${wrapper}/bin/gh $out/bin/gh
  '';
}
