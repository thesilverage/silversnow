{ config, lib, ... }:

let
    inherit (import ../../wireguard-peers.nix) roost eardstapa;
    privateKey = ./secrets/eardstapa-wg.age;
    # The first install can run before the WireGuard keys are provisioned.
    wireguardReady = eardstapa.publicKey != null && builtins.pathExists privateKey;
in {
    imports = [ ./hardware-configuration.nix ];
    home-manager.users.cole.imports = [ ./home.nix ];

    boot.loader = {
        grub = {
            enable = true;
            device = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_1TB_S6PTNM0T507126B";
            efiSupport = false;
            useOSProber = false;
        };
  
        systemd-boot.enable = false;
        efi.canTouchEfiVariables = false;
    };

    networking.hostName = "eardstapa";
    system.stateVersion = "26.05";

    age.secrets.eardstapa-wg = lib.mkIf wireguardReady {
        file = privateKey;
    };

    networking.wg-quick.interfaces.wg0 = lib.mkIf wireguardReady {
        address = [ "${eardstapa.address}/32" ];
        dns = [ roost.address ];
        privateKeyFile = config.age.secrets.eardstapa-wg.path;

        peers = [
            {
                inherit (roost) publicKey;
                endpoint = "${roost.endpointHost}:${toString roost.listenPort}";
                allowedIPs = [ "${roost.address}/32" ];
                persistentKeepalive = 25;
            }
        ];
    };
}
