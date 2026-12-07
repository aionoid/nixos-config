{
  description = "MY nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # QuickShell
    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Home manager
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # firefox-addons
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # zen-browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Nix hardware
    hardware.url = "github:nixos/nixos-hardware";

    # GPU unlock (CMP-locked GA10x cards, must load before nvidia)
    # not a flake itself -> source input
    gpu-unlock = {
      url = "github:Zagitta/gpu-unlock";
      flake = false;
    };

    # disko
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # auto ricing
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    # hyprland
    hyprland = {
      type = "git";
      url = "https://github.com/hyprwm/Hyprland";
      submodules = true;
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };

    split-monitor-workspaces = {
      url = "github:Duckonaut/split-monitor-workspaces";
      inputs.hyprland.follows = "hyprland";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    inherit (self) outputs;
    lib = nixpkgs.lib // home-manager.lib;
    systems = [
      "aarch64-linux"
      "i686-linux"
      "x86_64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ];

    # Common configuration for all systems
    commonPkgsConfig = {
      allowUnfree = true;
    };

    # System-specific package sets
    pkgsFor = system:
      import nixpkgs {
        inherit system;
        # overlays = [pythonOverlay]; # FIX onnxruntime error for cuda
        overlays = [];
        config = commonPkgsConfig;
      };

    # Home-specific package set with the overlay
    homePkgs = pkgsFor "x86_64-linux"; # Adjust system as needed
  in {
    packages = lib.genAttrs systems (system: import ./pkgs nixpkgs.legacyPackages.${system});
    formatter = lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.alejandra);

    overlays = import ./overlays {inherit inputs;};
    nixosModules = import ./modules/nixos {inherit inputs;};
    homeManagerModules = import ./modules/home-manager {inherit inputs;};

    nixosConfigurations = {
      home = lib.nixosSystem {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          config = {
            cudaSupport = true;
            allowUnfree = true;
            #BUG: remove later when gtk2 is removed
            problems.handlers = {
              "gtk+".broken = "warn"; # or "ignore"
            };
          };
        };
        modules = [self.nixosModules ./hosts/home ./cachix.nix];
        specialArgs = {
          isHome = true;
          inherit inputs outputs;
        };
      };
      work = lib.nixosSystem {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          config = commonPkgsConfig;
        };
        modules = [self.nixosModules ./hosts/work ./cachix.nix];
        specialArgs = {
          isHome = false;
          inherit inputs outputs;
        };
      };
    };

    homeConfigurations = {
      "ovo@home" = lib.homeManagerConfiguration {
        pkgs = homePkgs; # Use the home-specific package set
        modules = [
          ./users/ovo.nix
          ./users/base.nix
          self.homeManagerModules
        ];
        extraSpecialArgs = {
          inherit inputs outputs;
        };
      };

      "antiroot@work" = lib.homeManagerConfiguration {
        pkgs = pkgsFor "x86_64-linux"; # Work system without the overlay
        modules = [
          ./users/antiroot.nix
          ./users/base.nix
          self.homeManagerModules
        ];
        extraSpecialArgs = {
          inherit inputs outputs;
        };
      };
    };
  };
}
