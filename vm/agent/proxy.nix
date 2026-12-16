{ pkgs, ... }:
let
  ghWrapper = pkgs.writeShellScript "gh" ''
    owner_of() {
      local ref="''${1%.git}"
      ref="''${ref#*://}"
      ref="''${ref#*@}"
      ref="''${ref/://}"
      ref="''${ref#github.com/}"
      printf '%s' "''${ref%%/*}"
    }

    if [ -z "$GH_TOKEN" ] || [ "$GH_TOKEN" = PLACEHOLDER-github ]; then
      owner=
      prev=
      for arg in "$@"; do
        case "$prev" in
          -R|--repo|--owner) owner=$(owner_of "$arg") ;;
        esac
        case "$arg" in
          --repo=*|--owner=*) owner=$(owner_of "''${arg#*=}") ;;
          -R?*) owner=$(owner_of "''${arg#-R}") ;;
          repos/*|/repos/*|orgs/*|/orgs/*|users/*|/users/*)
            [ -n "$owner" ] || { a="''${arg#/}"; owner=$(owner_of "''${a#*/}"); } ;;
        esac
        prev="$arg"
      done
      if [ -z "$owner" ] && [ -n "$GH_REPO" ]; then
        owner=$(owner_of "$GH_REPO")
      fi
      if [ -z "$owner" ]; then
        owner=$(owner_of "$(git remote get-url origin 2>/dev/null)")
      fi
      case "''${owner,,}" in
        spabreaks) export GH_TOKEN=PLACEHOLDER-gh-spabreaks ;;
        *) export GH_TOKEN=PLACEHOLDER-github ;;
      esac
    fi
    exec ${pkgs.gh}/bin/gh "$@"
  '';

  gh = pkgs.symlinkJoin {
    name = "gh-placeholder-${pkgs.gh.version}";
    paths = [ pkgs.gh ];
    postBuild = ''
      rm $out/bin/gh
      ln -s ${ghWrapper} $out/bin/gh
    '';
  };

  credentialHelper = pkgs.writeShellScript "git-credential-placeholder" ''
    [ "$1" = get ] || exit 0
    path=
    while IFS= read -r line && [ -n "$line" ]; do
      case "$line" in path=*) path="''${line#path=}" ;; esac
    done
    case "''${path,,}" in
      spabreaks/*) token=PLACEHOLDER-gh-spabreaks ;;
      *) token=PLACEHOLDER-github ;;
    esac
    printf 'username=x-access-token\npassword=%s\n' "$token"
  '';
in
{
  environment.systemPackages = [ gh ];

  security.pki.certificateFiles = [ ./proxy-ca.crt ];

  environment.variables = import ./proxy-env.nix // {
    GH_TOKEN = "PLACEHOLDER-github";
    TYPESAFE_API_KEY = "PLACEHOLDER-typesafe";
    ZAI_API_KEY = "PLACEHOLDER-zai";
    GEMINI_API_KEY = "PLACEHOLDER-gemini";
    GOOGLE_GENERATIVE_AI_API_KEY = "PLACEHOLDER-gemini";
    SB_AIRBRAKE_AUTH_TOKEN = "PLACEHOLDER-airbrake";
    GDA_TOKEN = "PLACEHOLDER-gcp";
    GDA_CHAT_TOKEN = "PLACEHOLDER-gda-chat";
    GA_TOKEN = "PLACEHOLDER-ga";
    CUE_DELEGATE_BACKEND = "supervisor";
    CUE_NATS_URL = "nats://127.0.0.1:4222";
    CUE_NATS_JS_DOMAIN = "pale";
    NINEROUTER_URL = "http://127.0.0.1:20128";
    NINEROUTER_PASSWORD = "123456";
  };

  programs.git = {
    enable = true;
    config = {
      url."https://github.com/".insteadOf = [
        "git@github.com:"
        "ssh://git@github.com/"
      ];
      credential."https://github.com" = {
        helper = "${credentialHelper}";
        useHttpPath = true;
      };
    };
  };
}
