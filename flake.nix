{
    description = "SilverSnow";

    inputs = {
        nixpkgs.url = "nixpkgs/nixos-26.05";
        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        mangowm = {
            url = "github:mangowm/mango";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        zen-browser = {
            url = "github:0xc000022070/zen-browser-flake";
            inputs.nixpkgs.follows = "nixpkgs";
            inputs.home-manager.follows = "home-manager";
        };
        agenix = {
            url = "github:ryantm/agenix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
        llm-agents.url = "github:numtide/llm-agents.nix";
        freelay-server.url = "github:thesilverage/freelay-server/0.1.0-beta.1";
        obsidian-extensions = {
            url = "github:karaolidis/nix-obsidian-extensions";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };

    nixConfig = {
        extra-substituters = [ "https://cache.numtide.com" ];
        extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
    };

    outputs = { nixpkgs, home-manager, agenix, freelay-server, ... }@inputs:
    let
        mkHost = username: hostModules: nixpkgs.lib.nixosSystem {
            specialArgs = { inherit inputs username; };
            modules = [
                ./configuration.nix
                home-manager.nixosModules.home-manager
                {
                    home-manager = {
                        useGlobalPkgs = true;
                        useUserPackages = true;
                        users.${username} = import ./home.nix;
                        backupFileExtension = "backup";
                        extraSpecialArgs = { inherit inputs; };
                    };
                }
                agenix.nixosModules.default
            ] ++ hostModules;
        };
    in {
        nixosConfigurations = {
            roost = mkHost "silver" [
                ./hosts/roost
                freelay-server.nixosModules.default
            ];
            eardstapa = mkHost "cole" [ ./hosts/eardstapa ];
        };
    };
}
