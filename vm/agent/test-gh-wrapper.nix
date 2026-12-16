{ pkgs }:
let
  stub = pkgs.writeShellScriptBin "gh" ''printf %s "$GH_TOKEN"'' // {
    version = "stub";
  };
  wrapped = pkgs.callPackage ./gh-wrapper.nix { gh = stub; };
in
pkgs.runCommand "test-gh-wrapper"
  {
    nativeBuildInputs = [ pkgs.git ];
  }
  ''
    export HOME=$TMPDIR
    unset GH_TOKEN GH_REPO
    gh=${wrapped}/bin/gh
    S=PLACEHOLDER-gh-spabreaks
    G=PLACEHOLDER-github
    fail=0

    expect() {
      local want=$1 got
      shift
      got=$("$@")
      if [ "$got" != "$want" ]; then
        echo "FAIL: $* -> $got (want $want)"
        fail=1
      fi
    }

    mkdir none && cd none
    expect $S $gh -R spabreaks/x pr list
    expect $S $gh pr list --repo=SpaBreaks/x
    expect $S $gh -Rspabreaks/x pr list
    expect $G $gh -R palekiwi/x pr list --body spabreaks/y
    expect $S $gh repo view spabreaks/foo
    expect $S $gh pr view https://github.com/spabreaks/foo/pull/1
    expect $S $gh api repos/spabreaks/x
    expect $S $gh api /orgs/spabreaks
    expect $S $gh api users/spabreaks
    expect $G $gh api repos/palekiwi/x
    expect $G $gh api repos/spabreaksfoo/x
    expect $S $gh project list --owner spabreaks
    expect $G $gh project list --owner palekiwi
    expect $S env GH_REPO=spabreaks/x $gh
    expect $G $gh
    expect $S env GH_TOKEN=$S $gh -R palekiwi/x
    expect $S env GH_TOKEN=$G $gh -R spabreaks/x
    expect PLACEHOLDER-other env GH_TOKEN=PLACEHOLDER-other $gh -R spabreaks/x
    cd ..

    repo() {
      rm -rf r && git init -q r && cd r
      while [ $# -gt 0 ]; do git remote add "$1" "$2"; shift 2; done
    }

    repo origin ssh://git@github.com:22/spabreaks/x.git
    expect $S $gh pr list
    cd ..
    repo origin git@github.com:SpaBreaks/x.git
    expect $S $gh pr list
    cd ..
    repo origin https://github.com/palekiwi/x upstream https://github.com/spabreaks/x
    expect $S $gh pr list
    cd ..
    repo origin https://github.com/palekiwi/x
    expect $G $gh pr list
    expect $S $gh api repos/spabreaks/x
    cd ..

    [ $fail = 0 ] || exit 1
    touch $out
  ''
