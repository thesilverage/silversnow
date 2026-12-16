{ config, lib, ... }:

let
    inherit (import ../../wireguard-peers.nix) roost eardstapa;
    privateKey = ./secrets/eardstapa-wg.age;
    hasPrivateKey = builtins.pathExists privateKey;
in {
    imports = [ ./hardware-configuration.nix ];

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

    assertions = [
        {
            assertion = eardstapa.publicKey != null;
            message = "Set Eardstapa's WireGuard public key in wireguard-peers.nix.";
        }
        {
            assertion = hasPrivateKey;
            message = "Provision hosts/eardstapa/secrets/eardstapa-wg.age.";
        }
    ];

    age.secrets.eardstapa-wg = lib.mkIf hasPrivateKey {
        file = privateKey;
    };

    networking.wg-quick.interfaces.wg0 = {
        address = [ "${eardstapa.address}/32" ];
        dns = [ roost.address ];
        privateKeyFile =
            if hasPrivateKey then config.age.secrets.eardstapa-wg.path
            else "/run/agenix/eardstapa-wg";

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
