{
  description = "Rea's unified NixOS & nix-darwin configuration";

  inputs = {
    # Unified nixpkgs for both NixOS and macOS
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.11";

    # nix-darwin for macOS system configuration
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home Manager for user environment (cross-platform)
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Unified launcher and version pin for coding-agent CLIs.
    agent-distro = {
      url = "github:juspay/agent-distro";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Track agent-distro's Codex recipe independently while its pin lags.
    codex-cli-nix = {
      url = "github:sadjow/codex-cli-nix";
      flake = false;
    };

    # SOPS for secrets management
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Rime input method configuration
    rime-keytao = {
      url = "github:xkinput/KeyTao";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Follow upstream main, including the release pin maintained by its CI.
    # `nix flake update` refreshes this input; rebuild activates the new package.
    keytao-app = {
      url = "github:xkinput/keytao-app";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin theme
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # AstroNvim user configuration
    astro-nvim-config = {
      url = "github:reaink/astro-nvim-config";
      flake = false;
    };

  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      # Upstream discovers both the launchers and the picker menu from harness directories.
      agentDistroSrc = builtins.path {
        path = inputs.agent-distro.outPath;
        filter = path: _: baseNameOf (dirOf path) != "harnesses"
          || !(builtins.elem (baseNameOf path) [ "pi" "omp" ]);
      };
      stablePkgsFor =
        system:
        import inputs.nixpkgs-stable {
          inherit system;
          config.allowUnfree = true;
        };
    in
    {
      # ChatGPT login with GPT-6.3 Astra requires Codex >= 0.177.1.
      packages = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (system: {
        agent-distro = (import "${agentDistroSrc}/lib/mk-launchers.nix" {
          inherit nixpkgs;
          pkgs = nixpkgs.legacyPackages.${system};
          sources = name: pkgs:
            if name == "codex" then
              pkgs.callPackage "${inputs.codex-cli-nix}/package.nix" { }
            else
              inputs.agent-distro.harnesses.${system}.${name};
        }).package;
      });

      # NixOS configuration
      nixosConfigurations = {
        nixos = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            # Apply custom overlays
            {
              nixpkgs.overlays = [
                (import ./overlays/fix-openldap-tests.nix)
                (import ./overlays/fix-libkgapi-gcc15-ice.nix)
                (import ./overlays/onlyoffice-cjk-fonts.nix)
                # sunshine/gearlever(dwarfs) are broken in unstable (boost 1.89 regression), use stable
                (_: _: { sunshine = (stablePkgsFor "x86_64-linux").sunshine; })
                (_: _: { gearlever = (stablePkgsFor "x86_64-linux").gearlever; })
                # keytao-app-bin bundles a libglog linked against gflags 2.2; unstable's
                # gflags 2.3 bumped the soname to libgflags.so.2.3, so satisfy the
                # bundled lib's libgflags.so.2.2 with stable's gflags 2.2.
                (_: _: {
                  keytao-app-bin = inputs.keytao-app.packages.x86_64-linux.keytao-app-bin.overrideAttrs (old: {
                    buildInputs = old.buildInputs ++ [ (stablePkgsFor "x86_64-linux").gflags ];
                  });
                })
              ];
            }

            inputs.keytao-app.nixosModules.default


            # Host-specific configuration
            ./hosts/nixos

            # Home Manager integration
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.rea = {
                imports = [
                  ./home/rea/linux-home.nix
                  inputs.rime-keytao.homeManagerModules.default
                  inputs.catppuccin.homeModules.catppuccin
                ];
              };
            }
          ];
        };
      };

      # macOS configuration
      darwinConfigurations = {
        mac = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs self; };
          modules = [
            # Apply custom overlays
            {
              nixpkgs.overlays = [
                (import ./overlays/vercel-cli.nix)
              ];
            }

            # Host-specific configuration
            ./hosts/mac

            # Home Manager integration
            home-manager.darwinModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.rea = {
                imports = [
                  ./home/rea/darwin-home.nix
                  inputs.rime-keytao.homeManagerModules.default
                  inputs.catppuccin.homeModules.catppuccin
                ];
              };
            }
          ];
        };
      };
    };
}
