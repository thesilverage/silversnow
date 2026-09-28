{ config, pkgs, inputs, lib, ... }:

let
    zutty-std = pkgs.writeShellApplication {
        name = "zutty";
        text = "exec ${pkgs.lib.getExe' pkgs.zutty "zutty"} -fontpath ${pkgs.nerd-fonts.iosevka}/share/fonts -font iosevkanerdfontmono -fontsize 14 \"$@\"";
    };
    system = pkgs.stdenv.hostPlatform.system;
    zenTwilightALSA =
        (pkgs.wrapFirefox.override {libpulseaudio = pkgs.libpressureaudio;})
            inputs.zen-browser.packages.${system}.twilight-unwrapped {};
    llm-pkgs = inputs.llm-agents.packages.${system};
in {
    imports = [
        inputs.mangowm.hmModules.mango
        inputs.zen-browser.homeModules.twilight
    ];

    home.username = "silver";
    home.homeDirectory = "/home/silver";
    home.stateVersion = "26.05";

    wayland.windowManager.mango = {
        enable = true;
        settings = {
            bind = [
                "SUPER,Return,spawn_shell,cmd=\"$(tofi-run)\" && [ -n \"$cmd\" ] && exec \"$cmd\""
                "SUPER,t,spawn,zutty"
                "SUPER,w,spawn,zen-twilight"
                
                "SUPER,Tab,overcircle,next"
                "SUPER,Space,togglefullscreen"
                "SUPER,j,focusstack,next"
                "SUPER,k,focusstack,prev"
                "SUPER,h,setmfact,-0.05"
                "SUPER,l,setmfact,+0.05"
                
                "SUPER+SHIFT,j,exchange_stack_client,next"
                "SUPER+SHIFT,k,exchange_stack_client,prev"
                "SUPER+SHIFT,g,zoom"
                "SUPER+SHIFT,f,togglefloating"
                "SUPER+SHIFT,q,killclient"

                "SUPER+CTRL,t,setlayout,tile"
                "SUPER+CTRL,s,setlayout,scroller"
                "SUPER+CTRL,f,toggle_all_floating"
                "SUPER+CTRL,q,quit"
                "SUPER+CTRL,r,reload_config"
            ];

            mousebind = [
                "SUPER,btn_left,moveresize,curmove"
                "SUPER,btn_right,moveresize,curresize"
            ];

            axisbind = [
                "SUPER,UP,focusstack,prev"
                "SUPER,DOWN,focusstack,next"
            ];

            scroller_focus_center = 1;
            edge_scroller_pointer_focus = 0;
            new_is_master = 0;
            
            enable_hotarea = 0;

            sloppyfocus = 1;
            borderpx = 0;
            gappih = 5;
            gappiv = 5;
            gappoh = 5;
            gappov = 5;

            animations = 1;
            layer_animations = 1;
            animation_duration_open = 200;
            animation_duration_close = 150;
            animation_duration_move = 200;

            blur = 1;
            blur_layer = 1;
            blur_optimized = 0;
            blur_params_radius = 2;
            blur_params_num_passes = 3;
            blur_params_noise = 0;
            blur_params_brightness = 1;
            blur_params_contrast = 1;
            blur_params_saturation = 1;

            shadows = 1;
            layer_shadows = 1;
            shadow_only_floating = 0;
            shadows_size = 5;
            shadows_blur = 3;
            shadows_position_x = -5;
            shadows_position_y = -5;
            shadowscolor = "0x00000080";
        };
    };

    programs.tofi = {
        enable = true;
        settings = {
            font = "${pkgs.nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/Iosevka/IosevkaNerdFontMono-Regular.ttf";
            font-size = 14;
            outline-width = 0;
            border-width = 0;
            background-color = "#00000040";
            width = "20%";
            height = "20%";
            exclusive-zone = 0;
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
    
    programs.codex = {
        enable = true;
        package = llm-pkgs.codex;
    };

    programs.antigravity-cli = {
        enable = true;
        package = llm-pkgs.antigravity-cli;
    };

    home.packages = with pkgs; [
        zutty-std
        gimp-with-plugins
        lmodern
        google-fonts
        nerd-fonts.iosevka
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
