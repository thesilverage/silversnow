{ pkgs, ... }:

pkgs.writeShellApplication {
    name = "epik-ddns-update";

    runtimeInputs = with pkgs; [
      curl
      jq
      coreutils
    ];

    text = builtins.readFile ./epik-ddns-update.sh;
}
