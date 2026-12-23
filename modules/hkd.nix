{ config, lib, pkgs, username, ... }:

let
    cfg = config.home-manager.users.${username}.programs.hkd;
    setfacl = lib.getExe' pkgs.acl "setfacl";

    homeModule = { config, osConfig, lib, pkgs, ... }:
    let
        cfg = config.programs.hkd;
        startHkd = pkgs.writeShellScript "start-hkd" ''
            shopt -s nullglob
            devices=()
            for device in /dev/input/by-path/*-event-kbd ${lib.escapeShellArgs cfg.devices}; do
                # Udev can provide multiple stable paths for the same keyboard.
                for existing in "''${devices[@]}"; do
                    [[ "$device" -ef "$existing" ]] && continue 2
                done
                devices+=("$device")
            done
            exec ${osConfig.security.wrapperDir}/hkd -p "$1" "''${devices[@]}"
        '';
    in {
        options.programs.hkd = {
            enable = lib.mkEnableOption "hkd hotkey daemon";

            package = lib.mkOption {
                type = lib.types.package;
                readOnly = true;
                default = pkgs.hkd.override { inherit (cfg) bindings; };
                description = "hkd compiled with the configured bindings.";
            };

            bindings = lib.mkOption {
                type = lib.types.listOf (lib.types.submodule {
                    options = {
                        mods = lib.mkOption {
                            type = lib.types.listOf lib.types.str;
                            default = [];
                            description = "Modifier masks from config.h.";
                        };
                        key = lib.mkOption {
                            type = lib.types.str;
                            description = "Linux input event key code.";
                        };
                        cmd = lib.mkOption {
                            type = lib.types.listOf lib.types.str;
                            description = "Executable and its arguments.";
                        };
                        repeat = lib.mkOption {
                            type = lib.types.bool;
                            default = false;
                            description = "Run the command on key repeats.";
                        };
                    };
                });
                default = [];
                description = "Hotkey bindings compiled into config.h.";
            };

            devices = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
                description = "Additional input device paths alongside automatically detected keyboards.";
            };
        };

        config = lib.mkIf cfg.enable {
            # Run before the shared login profile execs Mango on tty1.
            programs.bash.profileExtra = lib.mkBefore ''
                if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
                    export HKD_SESSION_PID=$$
                elif [ -z "$WAYLAND_DISPLAY" ] && [ -n "$XDG_VTNR" ] && [ "$(tty)" = "/dev/tty$XDG_VTNR" ]; then
                    ${startHkd} "$$" &
                fi
            '';

            wayland.windowManager.mango.settings.exec_once = [
                "${startHkd} \"$HKD_SESSION_PID\""
            ];
        };
    };
in {
    config = lib.mkMerge [
        { home-manager.users.${username}.imports = [ homeModule ]; }

        (lib.mkIf cfg.enable {
            hardware.uinput.enable = true;
            users.groups.hkd = {};

            services.udev.extraRules = ''
                ACTION!="remove", SUBSYSTEM=="input", KERNEL=="event*", SYMLINK=="input/by-path/*-event-kbd", RUN+="${setfacl} -m g:hkd:r $devnode"
                ACTION!="remove", SUBSYSTEM=="misc", KERNEL=="uinput", RUN+="${setfacl} -m g:hkd:rw $devnode"
            '' + lib.concatMapStrings (device:
                let
                    match = if lib.hasPrefix "/dev/input/event" device
                        then ''ENV{DEVNAME}=="${device}"''
                        else ''SYMLINK=="${lib.removePrefix "/dev/" device}"'';
                in ''
                    ACTION!="remove", SUBSYSTEM=="input", KERNEL=="event*", ${match}, RUN+="${setfacl} -m g:hkd:r $devnode"
                '') cfg.devices;

            security.wrappers.hkd = {
                source = lib.getExe cfg.package;
                owner = "root";
                group = "hkd";
                setgid = true;
                permissions = "u+rx,g+x,o-rwx";
            };

            # Allow the login user to execute the wrapper without membership in hkd.
            systemd.services.suid-sgid-wrappers.postStart = ''
                ${setfacl} -m u:${username}:rx,g::--- ${config.security.wrapperDir}/hkd
            '';
        })
    ];
}
