{ lib, pkgs, ... }:

let
    amixer = lib.getExe' pkgs.alsa-utils "amixer";
    aplay = lib.getExe' pkgs.alsa-utils "aplay";
    change-volume = pkgs.writeShellScriptBin "change-volume" ''
        ${amixer} -M set Master "$1" && ${aplay} ${../../assets/pop.wav}
    '';
in {
    programs.hkd = {
        devices = [ "/dev/input/by-path/platform-thinkpad_acpi-event" ];
        bindings = [
            {
                key = "KEY_MICMUTE";
                cmd = [ amixer "set" "Capture" "toggle" ];
            }
            {
                key = "KEY_MUTE";
                cmd = [ amixer "set" "Master" "toggle" ];
            }
            {
                key = "KEY_VOLUMEUP";
                cmd = [ (lib.getExe change-volume) "10%+" ];
                repeat = true;
            }
            {
                key = "KEY_VOLUMEDOWN";
                cmd = [ (lib.getExe change-volume) "10%-" ];
                repeat = true;
            }
        ];
    };
}
