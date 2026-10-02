{ config, lib, pkgs, ... }:

{
    imports = [
        ./hardware-configuration.nix
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    hardware.graphics.enable = true;

    hardware.alsa = {
        enable = true;
    };

    networking.hostName = "roost";
    networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
    };

    time.timeZone = "America/New_York";

    services.cron = {
        enable = true;
        systemCronJobs = [
            "0 9 * * 3 silver ${pkgs.systemd}/bin/systemd-cat --identifier=scene-tracker -- ${pkgs.bash}/bin/bash -c 'cd /home/silver/code/scene-tracker && exec /etc/profiles/per-user/silver/bin/devenv shell -- python scene_tracker.py'"
        ];
    };

    services.printing.enable = true;
    services.printing.cups-pdf.enable = true;

    virtualisation.docker.rootless = {
        enable = true;
        setSocketVariable = true;
    };

    hardware.sane = {
        enable = true;
        extraBackends = [ pkgs.hplipWithPlugin ];
    };

    security.sudo.wheelNeedsPassword = false;

    users.users.silver = {
        isNormalUser = true;
        extraGroups = [ "wheel" "networkmanager" "scanner" "lp" "docker" ];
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
        ];
    };

    environment.systemPackages = with pkgs; [
        tree
        wget
        htop
        zip
        unzip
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
    system.stateVersion = "25.11";
}

