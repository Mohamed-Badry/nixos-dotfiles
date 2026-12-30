{
  description = "Declarative NixOS and Home Manager configuration";

  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents.url = "github:numtide/llm-agents.nix";

    niri-float-sticky = {
      url = "github:probeldev/niri-float-sticky";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    metrolist = {
      url = "github:MetrolistGroup/Metrolist";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, home-manager, ... }:
    let
      hosts = {
        nixos = {
          system = "x86_64-linux";
          username = "crim";
          fullName = "Mohamed Badry";
          email = "m.badry.fl@gmail.com";
        };
      };

      systems = nixpkgs.lib.unique (map (host: host.system) (builtins.attrValues hosts));
      forAllSystems = f: nixpkgs.lib.genAttrs systems f;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };

      mkHost =
        hostname:
        {
          system,
          username,
          fullName ? username,
          email ? null,
        }:
        let
          commonArgs = {
            inherit
              email
              fullName
              inputs
              hostname
              username
              ;
          };
        in
        nixpkgs.lib.nixosSystem {
          specialArgs = commonArgs;
          modules = [
            {
              nixpkgs = {
                hostPlatform = system;
                overlays = [ (import ./overlays) ];
              };
            }
            ./hosts/${hostname}
            ./modules/nixos
            inputs.nix-index-database.nixosModules.nix-index
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = commonArgs;
                users.${username} = import ./modules/home;
              };
            }
          ];
        };

      mkTemplate = name: title: description: {
        path = ./templates/${name};
        inherit description;
        welcomeText = ''
          # ${title}
          Run `direnv allow` to activate, then `just --list` for commands.
        '';
      };
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;

      packages = forAllSystems (system: import ./packages { pkgs = pkgsFor system; });

      overlays.default = import ./overlays;

      formatter = forAllSystems (system: (pkgsFor system).nixfmt-tree);

      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nixfmt
              nil
              statix
              just
            ];
          };

          rust = pkgs.mkShell {
            packages = with pkgs; [
              rustc
              cargo
              clippy
              rustfmt
              rust-analyzer
              pkg-config
              openssl
              just
            ];
            RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
          };

          python = pkgs.mkShell {
            packages = with pkgs; [
              python3
              uv
              ruff
              ty
              just
            ];
          };

          typst = pkgs.mkShell {
            packages = with pkgs; [
              typst
              tinymist
              just
            ];
          };

          web = pkgs.mkShell {
            packages = with pkgs; [
              bun
              biome
              just
            ];
          };
        }
      );

      templates = {
        python = mkTemplate "python" "Python environment ready" "Python dev environment (uv + ruff + ty)";
        web = mkTemplate "web" "Web environment ready" "Web dev environment (Bun + SvelteKit + Biome)";
        rust =
          mkTemplate "rust" "Rust environment ready"
            "Rust dev environment (stable toolchain + cargo extras)";
        typst = mkTemplate "typst" "Typst environment ready" "Typst document authoring (typst + tinymist)";
      };
    };
}
