{
    # Replace this module with the output of nixos-generate-config --show-hardware-config.
    nixpkgs.hostPlatform = "x86_64-linux";
    assertions = [
        {
            assertion = false;
            message = "Replace hosts/eardstapa/hardware-configuration.nix with Eardstapa's generated hardware configuration.";
        }
    ];
}
