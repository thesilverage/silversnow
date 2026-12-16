{ lib, pkgs, inputs, username, ... }:

let
    system = pkgs.stdenv.hostPlatform.system;
    agenix-cli = inputs.agenix.packages.${system}.default;
in {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    hardware.graphics.enable = true;

    hardware.alsa = {
        enable = true;
    };

    networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
    };
    networking.firewall.enable = true;

    time.timeZone = "America/New_York";

    services.openssh.enable = true;

    services.printing.enable = true;
    services.printing.cups-pdf.enable = true;

    security.pki.certificateFiles = [ ./certificates/freelay-root-ca.crt ];

    virtualisation.docker.rootless = {
        enable = true;
        setSocketVariable = true;
    };

    security.sudo.wheelNeedsPassword = false;

    users.users.${username} = {
        isNormalUser = true;
        extraGroups = [ "wheel" "networkmanager" "lp" "docker" ];
        packages = with pkgs; [];
    };

    nixpkgs = {
        config.allowUnfreePredicate = pkg:
            builtins.elem (lib.getName pkg) [
                "hplip"
                "reaper"
                "obsidian"
            ];
        overlays = [
            (import ./packages)
            inputs.obsidian-extensions.overlays.default
        ];
    };

    environment.systemPackages = with pkgs; [
        tree
        wget
        htop
        zip
        unzip
        agenix-cli
        wireguard-tools
    ];

    environment.etc."htoprc".source = ./config/htop/htoprc;

    programs.ssh = {
        startAgent = true;
        extraConfig = ''
          AddKeysToAgent yes
        '';
    };

    programs.dconf.enable = true;

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
