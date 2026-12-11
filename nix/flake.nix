{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, sops-nix, stylix, ... }: {

    nixosConfigurations.desktop = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs =  { inherit self; };
      modules = [
        ./hosts/desktop/configuration.nix
	stylix.nixosModules.stylix
	home-manager.nixosModules.home-manager
	sops-nix.nixosModules.sops
	{
	  home-manager.useGlobalPkgs = true;
	  home-manager.useUserPackages = true;
	  home-manager.extraSpecialArgs = { inherit self; };
	  home-manager.users.serbinjulius = {
	    imports = [
	      ./home/users/serbinjulius.nix
	    ];
	  };
	}
      ];
    };

    nixosConfigurations.server = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/server/configuration.nix
	sops-nix.nixosModules.sops
      ];
    };

    packages.x86_64-linux.navitui = nixpkgs.legacyPackages.x86_64-linux.callPackage ./pkgs/navitui.nix { };

  };
}
