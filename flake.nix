{
  description = "nixos-config by noex; see https://github.com/noex/nixos-config.git";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-anytype.url = "github:nixos/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    impermanence.url = "github:nix-community/impermanence";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "git+https://gitlab.com/rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-style-plymouth = {
      url = "github:SergioRibera/s4rchiso-plymouth-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim.url = "github:nix-community/nixvim";
    nixvirt = {
      url = "github:AshleyYakeley/NixVirt/v0.6.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      lanzaboote,
      disko,
      impermanence,
      home-manager,
      sops-nix,
      firefox-addons,
      zen-browser,
      mac-style-plymouth,
      nixvim,
      ...
    }@inputs:
    let
      stdenv.hostPlatform.system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${stdenv.hostPlatform.system};

      mkSystem =
        hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs self;
          };

          modules = [
            {
              nixpkgs.config.allowUnfree = true;
            }
            ./hosts/${hostname}/default.nix
            lanzaboote.nixosModules.lanzaboote
            disko.nixosModules.disko
            sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                backupFileExtension = "hm-backup";
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs self; };
                users.noel = import ./users/noel/default.nix;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        pc = mkSystem "pc";
        p16s = mkSystem "p16s";
      };

      formatter.${stdenv.hostPlatform.system} = pkgs.nixfmt-tree;

      apps.${stdenv.hostPlatform.system} = {
        setup-secureboot = {
          type = "app";
          program = "${
            pkgs.writeShellApplication {
              name = "setup-secureboot";
              runtimeInputs = [
                pkgs.sbctl
                pkgs.systemd
                pkgs.util-linux
                pkgs.coreutils
                pkgs.cryptsetup
              ];
              text = builtins.readFile ./scripts/setup-secureboot.sh;
            }
          }/bin/setup-secureboot";
        };

        install-system = {
          type = "app";
          program = "${
            pkgs.writeShellApplication {
              name = "install-system";
              runtimeInputs = [
                pkgs.git
                pkgs.disko
              ];
              text = builtins.readFile ./scripts/install-system.sh;
            }
          }/bin/install-system";
        };
      };
    };
}
