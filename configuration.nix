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

    time.timeZone = "America/New-York";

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

    # Enable sound.
    # services.pulseaudio.enable = true;
    # OR
    # services.pipewire = {
    #   enable = true;
    #   pulse.enable = true;
    # };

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
                "antigravity-cli"
            ];
        overlays = [
            (import ./packages)
        ];
    };

    environment.systemPackages = with pkgs; [
        tree
        wget
        pick
        stest
        sacc
        img2pdf
        imagemagick
        zip
        unzip
    ];

    /*fonts.packages = with pkgs; [
        lmodern
        nerd-fonts.iosevka
    ];*/

    programs.dconf.enable = true;
    programs.htop = {
        enable = true;
        settings = {
            screen_tabs = false;
            hide_userland_threads = true;
            show_cpu_usage = true;
            show_cpu_temperature = true;
            degree_fahrenheit = true;
            show_cached_memory = true;
            column_meters_0 = [
                "AllCPUs2"
                "GPU"
                "Memory"
                "Swap"
            ];
            column_meter_modes_0 = [ 1 1 1 1 ];
            column_meters_1 = [
                "Tasks"
                "LoadAverage"
                "Uptime"
                "Systemd"
                "SystemdUser"
            ];
            column_meter_modes_1 = [ 2 2 2 2 2 ];
            "screen:Main" = [
                "PID"
                "PPID"
                "EXE"
                "M_RESIDENT"
                "PERCENT_MEM"
                "PERCENT_CPU"
                "TIME"
                "STATE"
                "USER"
                "Command\n.tree_sort_key=M_RESIDENT\n.tree_view=1" #awful hack
            ];
        };
    };

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    system.stateVersion = "25.11";

}

