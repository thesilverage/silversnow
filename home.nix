{ config, pkgs, inputs, lib, ... }:

let
    system = pkgs.stdenv.hostPlatform.system;
    zenTwilightALSA =
        (pkgs.wrapFirefox.override {libpulseaudio = pkgs.libpressureaudio;})
            inputs.zen-browser.packages.${system}.twilight-unwrapped {};
    llm-pkgs = inputs.llm-agents.packages.${system};

    freelayRootCA = ./certificates/freelay-root-ca.crt;

    obsidianWrapped = pkgs.symlinkJoin {
        name = "obsidian-wrapped";
        paths = [ pkgs.obsidian ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
            wrapProgram "$out/bin/obsidian" \
                --set NODE_EXTRA_CA_CERTS "${freelayRootCA}"
        '';
    };
    # Helper for Template choices with full QuickAdd schema defaults
    mkTemplateChoice = overrides:
        lib.recursiveUpdate {
            type = "Template";
            command = false;
            templatePath = "";
            fileNameFormat = {
                enabled = false;
                format = "";
            };
            discoverExistingNotesBeforeCreate = false;
            folder = {
                enabled = false;
                folders = [ ];
                chooseWhenCreatingNote = false;
                createInSameFolderAsActiveFile = false;
                chooseFromSubfolders = false;
            };
            appendLink = false;
            copyLinkToClipboard = false;
            openFile = false;
            fileOpening = {
                location = "tab";
                direction = "vertical";
                mode = "default";
                focus = true;
            };
            fileExistsBehavior = {
                kind = "prompt";
            };
        } overrides;

    # Helper for Capture choices with full QuickAdd schema defaults
    mkCaptureChoice = overrides:
        lib.recursiveUpdate {
            type = "Capture";
            command = false;
            appendLink = false;
            copyLinkToClipboard = false;
            captureTo = "";
            captureToActiveFile = false;
            captureToCanvasNodeId = "";
            activeFileWritePosition = "cursor";
            createFileIfItDoesntExist = {
                enabled = false;
                createWithTemplate = false;
                template = "";
            };
            format = {
                enabled = false;
                format = "";
            };
            insertAfter = {
                enabled = false;
                after = "";
                insertAtEnd = true;
                considerSubsections = false;
                createIfNotFound = true;
                createIfNotFoundLocation = "top";
                inline = false;
                replaceExisting = false;
                blankLineAfterMatchMode = "auto";
                promptHeading = false;
            };
            insertBefore = {
                enabled = false;
                before = "";
                createIfNotFound = false;
                createIfNotFoundLocation = "top";
            };
            newLineCapture = {
                enabled = false;
                direction = "below";
            };
            prepend = false;
            task = false;
            openFile = false;
            fileOpening = {
                location = "tab";
                direction = "vertical";
                mode = "default";
                focus = true;
            };
            templater = {
                afterCapture = "none";
            };
        } overrides;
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

            sloppy_focus = 1;
            border_px = 0;
            gap_inner_horizontal = 5;
            gap_inner_vertical = 5;
            gap_outer_horizontal = 5;
            gap_outer_vertical = 5;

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
            shadows_color = "0x00000080";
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
        package = obsidianWrapped;

        vaults.roostvault = {
            target = "docs/roostvault";

            settings.app = {
                newFileLocation = "folder";
                newFileFolderPath = "silvervault";
                attachmentFolderPath = "silvervault/assets";
            };

            settings.appearance = {
                interfaceFontFamily = "Latin Modern Sans";
                textFontFamily = "Latin Modern Sans";
                monospaceFontFamily = "Iosevka Nerd Font Mono";
                baseFontSize = 12;
            };

            settings.hotkeys = {
                "editor:open-link-in-new-leaf" = [
                    {
                        "modifiers" = [ "Mod" ];
                        "key" = " ";
                    }
                ];
                "quickadd:runQuickAdd" = [
                    {
                        "modifiers" = [ "Mod" ];
                        "key" = "Enter";
                    }
                ];
            };

            settings.corePlugins = [
                "file-explorer"
                "global-search"
                "switcher"
                "graph"
                {
                    name = "backlink";
                    settings.backlinkInDocument = true;
                }
                "outgoing-link"
                "tag-pane"
                "properties"
                "page-preview"
                "daily-notes"
                {
                    name = "templates";
                    settings.folder = "silvervault/templates";
                }
                "note-composer"
                "command-palette"
                "editor-status"
                "bookmarks"
                "outline"
                "word-count"
                "slides"
                "file-recovery"
                "bases"
                "webviewer"
            ];

            settings.communityPlugins = with pkgs.obsidianPlugins; [
                {
                    pkg = pkgs.freelay-plugin;
                }
                {
                    pkg = quickadd;
                    settings = {
                        inputPrompt = "single-line";
                        devMode = false;
                        disableOnlineFeatures = true;
                        enableRibbonIcon = true;
                        templateFolderPath = "silvervault/templates";
                        migrations = {
                            migrateToMacroIDFromEmbeddedMacro = true;
                            useQuickAddTemplateFolder = true;
                            incrementFileNameSettingMoveToDefaultBehavior = true;
                            mutualExclusionInsertAfterAndWriteToBottomOfFile = true;
                            unifyFileNameFormat = true;
                            migrateFileOpeningSettings = true;
                            setVersionAfterUpdateModalRelease = true;
                            addDefaultAIProviders = true;
                            removeMacroIndirection = true;
                        };
                        choices = [
                            (mkTemplateChoice {
                                id = "fleeting-template";
                                name = "Fleeting";
                                command = true;
                                templatePath = "silvervault/templates/Fleeting Template.md";
                            })
                
                            (mkCaptureChoice {
                                id = "log-cole";
                                name = "Log (Cole)";
                                command = true;
                                captureTo = "silvervault/Cole's Time Log.md";
                                format = {
                                    enabled = true;
                                    format = "{{DATE}} {{VALUE}}";
                                };
                                prepend = true;
                                openFile = true;
                            })
                
                            (mkTemplateChoice {
                                id = "event-template";
                                name = "Event";
                                command = true;
                                templatePath = "silvervault/templates/Event Template.md";
                                openFile = true;
                                dateOrigin.kind = "ask";
                                icon = "calendar";
                            })
                        ];
                    };
                }
                calendar-bases
                {
                    pkg = dataview;
                    settings = {
                        enableDataviewJs = true;
                        enableInlineDataviewJs = true;
                        defaultDateFormat = "dd MMMM yyyy";
                        defaultDateTimeFormat = "HH:mm - dd MMMM yyyy";
                    };
                }
                {
                    pkg = obsidian-spaced-repetition;
                    settings.buryDate = "";
                    settings.buryList = [ ];
                    settings.settings = {
                        tagsToReview = [ "#fleeting" "#unprocessed" ];
                        autoNextNote = true;
                        flashcardEasyText = "Later";
                        flashcardGoodText = "Soon";
                        flashcardHardText = "Urgent";
                        flashcardTags = [ "#flashcards" ];
                        convertFoldersToDecks = false;
                        cardCommentOnSameLine = false;
                        enableNoteReviewPaneOnStartup = true;
                        singleLineCardSeparator = "::";
                        singleLineReversedCardSeparator = ":::";
                        multilineCardSeparator = "?";
                        multilineReversedCardSeparator = "??";
                        clozePatterns = [
                            "==[123;;]answer[;;hint]=="
                            "**[123;;]answer[;;hint]**"
                            "{{[123;;]answer[;;hint]}}"
                        ];
                        baseEase = 250;
                        lapsesIntervalChange = 0.5;
                        easyBonus = 1.3;
                        maximumInterval = 36525;
                        maxLinkFactor = 1.0;
                    };
                }
                {
                    pkg = obsidian-tagfolder;
                    settings = {
                        alwaysOpen = true;
                        useTitle = false;
                    };
                }
                obsidian-tikzjax
            ];
        };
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
        sacc
        img2pdf
        imagemagick
        qpdf
        reaper
        devenv
        wl-clipboard
        grim
        slurp
        silver-scan
    ];

    xdg.configFile."htop/htoprc".source = ./config/htop/htoprc;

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
