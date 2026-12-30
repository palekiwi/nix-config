{
  description = "NixOS flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    notifications-server = {
      url = "github:palekiwi-labs/notifications-server";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cue = {
      url = "github:palekiwi-labs/cue";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    git-pr-sync = {
      url = "github:palekiwi-labs/git-pr-sync";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cast-haze = {
      # Pinned to a specific rev so the claude-ping service and the haze
      # systemwide cast use one reproducible version. Bump deliberately.
      url = "github:palekiwi-labs/cast/20201aa8c6a919a53d5798c2c36e8f2ab9ede7f9";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      nixosConfigurations = {
        deck = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./hosts/deck
            inputs.notifications-server.nixosModules.default
            inputs.sops-nix.nixosModules.sops
          ];
        };

        pale = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/pale
            ./modules/agent-microvm.nix
            ./modules/agent-egress-proxy
            ./modules/agent-speech-guard.nix
            ./modules/agent-nats
            inputs.microvm.nixosModules.host
            inputs.notifications-server.nixosModules.default
            inputs.sops-nix.nixosModules.sops
          ];
        };

        haze = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./hosts/haze
            ./users/pl
            ./users/git
            inputs.sops-nix.nixosModules.sops
          ];

          specialArgs = {
            z2m = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux.zigbee2mqtt;
            cast-haze = inputs.cast-haze.packages.x86_64-linux.cast;
          };
        };

        kyomu = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./hosts/kyomu
            inputs.notifications-server.nixosModules.default
            inputs.sops-nix.nixosModules.sops
          ];
        };
      };

    packages.x86_64-linux = {
        local-tts = pkgs.callPackage ./home/programs/local-tts/package.nix { };
      };

      checks.x86_64-linux = {
        local-tts = self.packages.x86_64-linux.local-tts;
        speech-bridge = pkgs.writeText "speech-bridge-check.json" (
          builtins.unsafeDiscardStringContext (
            builtins.toJSON (import ./hosts/pale/test-speech-bridge.nix { flake = self; })
          )
        );
        agent-egress-proxy = pkgs.runCommand "agent-egress-proxy-tests" {
          nativeBuildInputs = [
            ((pkgs.python3.override {
              # nixpkgs marks mitmproxy broken with aioquic >= 1.3; drop this once
              # mitmproxy supports it, as pkgs.mitmproxy does the same override.
              packageOverrides = final: prev: { aioquic = final.aioquic_1_2; };
            }).withPackages (p: [ p.mitmproxy p.pytest ]))
          ];
        } ''
          cp ${./modules/agent-egress-proxy/egress.py} egress.py
          cp ${./modules/agent-egress-proxy/test_egress.py} test_egress.py
          pytest -q -p no:cacheprovider test_egress.py
          touch $out
        '';
        agent-nats-nixos = pkgs.testers.runNixOSTest (import ./hosts/pale/test-agent-nats-nixos.nix);
      };

      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          luajit
          lua-language-server
          nixd
          nixfmt-rfc-style
          nushell
        ];
      };
    };
}
