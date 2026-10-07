{ config, lib, pkgs, inputs, ... }:

let
    system = pkgs.stdenv.hostPlatform.system;
    agenix-cli = inputs.agenix.packages.${system}.default;
in {
    imports = [
        ./hardware-configuration.nix
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

    hardware.graphics.enable = true;

    hardware.alsa = {
        enable = true;
    };

    networking.hostName = "roost";
    networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
    };
    networking.firewall = {
        enable = true;
        allowedUDPPorts = [ 51820 ];
        trustedInterfaces = [ "wg0" ];
        interfaces.eno1 = {
            allowedTCPPorts = [ 53 80 ];
            allowedUDPPorts = [ 53 ];
        };
    };
    networking.wg-quick.interfaces.wg0 = {
        address = [ "10.9.8.1/24" ];
        listenPort = 51820;
        privateKeyFile = config.age.secrets.roost-wg.path;

        peers = [
            {
                #trailslop
                publicKey = "lE4m3MhGbsHWCYzYClmQMeBFSWehewwaDojQTx2CeHg=";
                allowedIPs = [ "10.9.8.20/32" ];
            }
            {
                #littlemiss
                publicKey = "EPkbYbANvmZzgvyCuhsTFfvNfCGSYvEF3dk76qbGamc=";
                allowedIPs = [ "10.9.8.21/32" ];
            }
        ];
    };

    time.timeZone = "America/New_York";

    services.openssh.enable = true;

    services.cron = {
        enable = true;
        systemCronJobs = [
            "0 9 * * 3 silver ${pkgs.systemd}/bin/systemd-cat --identifier=scene-tracker -- ${pkgs.bash}/bin/bash -c 'cd /home/silver/code/scene-tracker && exec /etc/profiles/per-user/silver/bin/devenv shell -- python scene_tracker.py'"
        ];
    };

    services.printing.enable = true;
    services.printing.cups-pdf.enable = true;

    services.pihole-ftl = {
        enable = true;

        lists = [
            {
                url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
                type = "block";
                enabled = true;
                description = "HaGeZi Multi PRO";
            }
        ];

        settings = {
            dns = {
                upstreams = [
                    "9.9.9.9"
                    "149.112.112.112"
                ];

                listeningMode = "LOCAL";

                hosts = [
                    "10.11.12.1 wtc7.thesilverage.com"
                    "10.11.12.111 roost.thesilverage.com"

                    "10.9.8.1 pihole.thesilverage.com"
                    "10.9.8.20 trailslop.thesilverage.com"
                    "10.9.8.21 littlemiss.thesilverage.com"
                ];

                domainNeeded = true;
                bogusPriv = true;
            };

            webserver = {
                acl = "+127.0.0.1,+[::1],+10.9.8.1,+10.9.8.20";
            };
        };
    };

    services.pihole-web = {
        enable = true;
        hostName = "pihole.thesilverage.com";
        ports = [ 80 ];
    };

    systemd.services.pihole-ftl.serviceConfig.EnvironmentFile =
        config.age.secrets.pihole-admin-env.path;

    systemd.services.epik-ddns = {
        description = "Update Epik dynamic DNS";

        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];

        environment = {
            EPIK_ZONE = "thesilverage.com";
            EPIK_HOST = "arpa";
        };

        serviceConfig = {
            Type = "oneshot";

            ExecStart =
                "${lib.getExe pkgs.epik-ddns-update}";

            LoadCredential = [
                "epik-signature:${config.age.secrets.monster.path}"
            ];

            DynamicUser = true;

            StateDirectory = "epik-ddns";

            NoNewPrivileges = true;
            PrivateTmp = true;
            PrivateDevices = true;

            ProtectHome = true;
            ProtectSystem = "strict";

            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectKernelLogs = true;
            ProtectControlGroups = true;

            RestrictSUIDSGID = true;
            LockPersonality = true;
            MemoryDenyWriteExecute = true;
        };
    };

    systemd.timers.epik-ddns = {
        description = "Check public IP for Epik DDNS";

        wantedBy = [ "timers.target" ];

        timerConfig = {
            OnBootSec = "30s";
            OnUnitActiveSec = "30s";
            AccuracySec = "5s";

            Unit = "epik-ddns.service";
        };
    };

    age.secrets = {
        monster = {
            file = ./secrets/monster.age;
            owner = "root";
            group = "root";
            mode = "0400";
        };
        roost-wg = {
            file = ./secrets/roost-wg.age;
            owner = "root";
            group = "root";
            mode = "0400";
        };
        pihole-admin-env = {
            file = ./secrets/pihole-admin.env.age;
            owner = "root";
            group = "root";
            mode = "0400";
        };
    };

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
    system.stateVersion = "25.11";
}

