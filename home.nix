{ config, pkgs, inputs, lib, ... }:

let
    pick-run = pkgs.writeShellApplication {
        name = "pick-run";
        runtimeInputs = with pkgs; [ pick stest ];
        text = ''
            picked_file=$(echo "$PATH" | tr ":" "\n" | stest -flx | sort -u | pick)
            [ -n "$picked_file" ] && ''${SHELL:-"/bin/sh"} -ic "nohup $picked_file > /dev/null 2>&1 &" > /dev/null 2>&1
        '';
    };
    system = pkgs.stdenv.hostPlatform.system;
    zenTwilightALSA =
        (pkgs.wrapFirefox.override {libpulseaudio = pkgs.libpressureaudio;})
            inputs.zen-browser.packages.${system}.twilight-unwrapped {};
in {
    imports = [
        inputs.mangowc.hmModules.mango
        inputs.zen-browser.homeModules.twilight
    ];

    home.username = "silver";
    home.homeDirectory = "/home/silver";
    home.stateVersion = "26.05";

    wayland.windowManager.mango = {
        enable = true;
        settings = {
            windowrule = [
                "isnamedscratchpad:1,width:600,height:400,appid:havoc-pick-run"
            ];

            bind = [
                "SUPER,Return,toggle_named_scratchpad,havoc-pick-run,none,havoc -i havoc-pick-run pick-run"
                "SUPER,t,spawn,zutty -fontpath ${pkgs.nerd-fonts.iosevka}/share/fonts -font iosevkanerdfontmono -fontsize 14"
                "SUPER,w,spawn,zen-twilight"
                "SUPER+SHIFT,q,killclient"
                "SUPER+CTRL,q,quit"
                "SUPER+CTRL,r,reload_config"
                "SUPER,Tab,overcircle,next"
                "SUPER,h,focusdir,left"
                "SUPER,j,focusdir,down"
                "SUPER,k,focusdir,up"
                "SUPER,l,focusdir,right"
            ];

            scroller_focus_center = 1;
            edge_scroller_pointer_focus = 0;
            
            enable_hotarea = 0;

            sloppyfocus = 0;
            borderpx = 0;
            gappih = 5;
            gappiv = 5;
            gappoh = 5;
            gappov = 5;
        };
    };

    programs.bash = {
        enable = true;
        profileExtra = ''
            [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ] && exec mango
        '';
        bashrcExtra = ''
            eval "$(${lib.getExe pkgs.devenv} hook bash)"
        '';
    };
    programs.git = {
        enable = true;
        includes = [
            {path = "~/.config/git/config.local";}
        ];
    };
    programs.havoc = {
        enable = true;
        settings = {
            child.program = "bash";
            window.opacity = 230;
            window.margin = "yes";
            terminal.scrollback = 1000;
            bind = {
                "C-S-c" = "copy";
                "C-S-v" = "paste";
            };
            font = {
                path = "${pkgs.nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/Iosevka/IosevkaNerdFontMono-Regular.ttf";
            };
        };
    };
    programs.zen-browser = {
        enable = true;
        package = zenTwilightALSA;
    };
    programs.kakoune.enable = true;
    programs.mpv.enable = true;
    programs.yt-dlp.enable = true;
    programs.zathura.enable = true;
    programs.imv.enable = true;
    programs.obsidian = {
        enable = true;
    };
    programs.codex.enable = true;

    home.packages = with pkgs; [
        zutty
        pick-run
        gimp-with-plugins
        lmodern
        nerd-fonts.iosevka
        google-fonts
        qpdf
        reaper
        devenv
        wl-clipboard
        grim
        slurp
    ];

    #fonts.fontconfig.enable = true;

    dconf = {
        settings = {
            "org/gnome/desktop/interface" = {
                color-scheme = "prefer-dark";
            };
        };
    };

    qt = {
        enable = true;
        style.name = "adwaita-dark";
    };

    gtk = {
        enable = true;
        colorScheme = "dark";
    };

}
