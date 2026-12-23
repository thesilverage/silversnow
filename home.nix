{ config, pkgs, inputs, lib, ... }:

let
    system = pkgs.stdenv.hostPlatform.system;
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

        mkMacroChoice = { id, name, command ? false, icon ? "zap", runOnStartup ? false, commands ? [ ] }: {
            inherit id name command icon runOnStartup;
            type = "Macro";
            macro = {
                inherit id name commands;
            };
       };
in {
    imports = [
        inputs.mangowm.hmModules.mango
        inputs.zen-browser.homeModules.twilight
    ];

    home.stateVersion = "26.05";

    programs.hkd = {
        enable = true;
        bindings = [
            {
                mods = [ "M_META" ];
                key = "KEY_ENTER";
                cmd = [ (lib.getExe pkgs.bash) "-c" ''
                    cmd="$(${lib.getExe' config.programs.tofi.package "tofi-run"})" && [ -n "$cmd" ] && exec "$cmd"
                '' ];
            }
            {
                mods = [ "M_META" ];
                key = "KEY_T";
                cmd = [ (lib.getExe' pkgs.fullterm "fullterm") ];
            }
            {
                mods = [ "M_META" ];
                key = "KEY_W";
                cmd = [ (lib.getExe' config.programs.zen-browser.package "zen-twilight") ];
            }
        ];
    };

    wayland.windowManager.mango = {
        enable = true;
        settings = {
            bind = [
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
            if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
                exec ${lib.getExe config.wayland.windowManager.mango.package}
            fi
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
    
    programs.zen-browser.enable = true;
    programs.kakoune.enable = true;
    programs.mpv.enable = true;
    programs.yt-dlp.enable = true;
    programs.zathura.enable = true;
    programs.imv.enable = true;
    
    programs.obsidian = {
        enable = true;
        package = obsidianWrapped;

        vaults.vault = {
            target = "docs/vault";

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
                {
                    name = "daily-notes";
                    settings.folder = "silvervault";
                    settings.template = "silvervault/templates/Daily Note Template";
                }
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
                        enableRibbonIcon = true;
                        templateFolderPaths = [ "silvervault/templates" ];
                        choices = [
                            (mkTemplateChoice {
                                id = "fleeting-template";
                                name = "Fleeting";
                                command = true;
                                templatePath = "silvervault/templates/Fleeting Template.md";
                                openFile = true;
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
                
                            (mkMacroChoice {
                                id = "task-macro";
                                name = "Task";
                                command = false;
                                runOnStartup = false;
                                icon = "check-square";
                                commands = [
                                    {
                                        id = "task-macro-cmd";
                                        name = "TaskNotes: Create new task";
                                        type = "ObsidianCommand";
                                        commandId = "tasknotes:create-new-task";
                                    }
                                ];
                            })

                            (mkMacroChoice {
                                id = "daily-macro";
                                name = "Daily";
                                command = false;
                                runOnStartup = false;
                                icon = "alert-triangle";
                                commands = [
                                    {
                                        id = "daily-note-cmd";
                                        name = "Daily notes: Open today's daily note";
                                        type = "Obsidian";
                                        commandId = "daily-notes";
                                    }
                                ];
                            })

                            (mkMacroChoice {
                                id = "dag-daemon-macro";
                                name = "DAG Daemon";
                                command = true;
                                runOnStartup = true;
                                icon = "git-fork";
                                commands = [
                                    {
                                        id = "dag-daemon-script";
                                        name = "DAG Daemon";
                                        type = "UserScript";
                                        path = "silvervault/scripts/DAG Daemon.md";
                                        settings = { };
                                    }
                                ];
                            })

                            (mkMacroChoice {
                                id = "materialize-horizon-macro";
                                name = "Materialize Horizon";
                                command = true;
                                runOnStartup = false;
                                icon = "calendar-plus";
                                commands = [
                                    {
                                        id = "horizon-generator-script";
                                        name = "Horizon Generator";
                                        type = "UserScript";
                                        path = "silvervault/scripts/Horizon Generator.md";
                                        settings = { };
                                    }
                                ];
                            })
                        ];
                    };
                }

                {
                    pkg = tasknotes;
                    settings = {
                        # General
                        tasksFolder = "silvervault";
                        taskIdentificationMethod = "property";
                        taskPropertyName = "categories";
                        taskPropertyValue = "[[Tasks]]";
                        autoCreateDefaultBasesFiles = false;
                        showReleaseNotesOnUpdate = false;
                        starterNoteCreated = true;
                        excludedFolders = "silvervault/templates, silvervault/scripts, silvervault/assets, silvervault/taskfamilies";
                    
                        # Task Properties
                        defaultTaskStatus = "planning";
                        defaultTaskPriority = "";

                        customPriorities = [
                            {
                                id = "none";
                                value = "none";
                                label = "None";
                                color = "#cccccc";
                                weight = 0;
                            }
                        ];

                        inlineTaskConvertFolder = "silvervault";

                        taskCreationDefaults.useParentNoteAsProject = true;
                        taskCreationDefaults.defaultScheduledDate = "none";

                        defaultVisibleProperties = [
                            "status"
                            "user:effective_due"
                            "blocked"
                        ];
                        
                        inlineVisibleProperties = [
                            "status"
                            "user:effective_due"
                            "blocked"
                        ];
                       
                        calendarViewSettings = {
                            timeFormat = "24";
                            slotDuration = "00:15:00";
                        };

                        customStatuses = [
                            { id = "none"; value = "none"; label = "None"; icon = "circle-help";
                              color = "#808080"; isCompleted = false; excludeFromCycle = true;
                              order = 0; autoArchive = false; autoArchiveDelay = 5; }
                        
                            { id = "planning"; value = "planning"; label = "Planning"; icon = "clipboard-list";
                              color = "#eab308"; isCompleted = false; excludeFromCycle = false;
                              order = 1; autoArchive = false; autoArchiveDelay = 5; }
                        
                            { id = "open"; value = "open"; label = "Open"; icon = "circle-dot";
                              color = "#3fb950"; isCompleted = false; excludeFromCycle = false;
                              order = 2; autoArchive = false; autoArchiveDelay = 5; }
                        
                            { id = "scheduled"; value = "scheduled"; label = "Scheduled"; icon = "calendar-clock";
                              color = "#7dd3fc"; isCompleted = false; excludeFromCycle = true;
                              order = 3; autoArchive = false; autoArchiveDelay = 5; }
                        
                            { id = "waiting"; value = "waiting"; label = "Waiting"; icon = "hourglass";
                              color = "#c76a20"; isCompleted = false; excludeFromCycle = true;
                              order = 4; autoArchive = false; autoArchiveDelay = 5; }
                        
                            { id = "done"; value = "done"; label = "Done"; icon = "check-circle-2";
                              color = "#7355a6"; isCompleted = true; excludeFromCycle = false;
                              order = 5; autoArchive = false; autoArchiveDelay = 5; }
                        ];


                        userFields = [
                            {
                                id = "not_before";
                                displayName = "Not Before";
                                key = "not_before";
                                type = "date";
                            }

                            {
                                id = "effective_due";
                                displayName = "Effective Due";
                                key = "effective_due";
                                type = "date";
                            }
                        ];

                        modalFieldsConfig =
                            let
                                mkField = id: fieldType: group: displayName: order: visible: {
                                    inherit id fieldType group displayName order;
                                    enabled = true;
                                    visibleInCreation = visible;
                                    visibleInEdit = visible;
                                };
                            in {
                                version = 1;
                        
                                fields = [
                                    ((mkField "title" "core" "basic" "Title" 0 true)
                                        // { required = true; })
                                    (mkField "details" "core" "basic" "Details" 1 true)
                        
                                    (mkField "contexts" "core" "metadata" "Contexts" 0 false)
                                    (mkField "tags" "core" "metadata" "Tags" 1 false)
                                    (mkField "time-estimate" "core" "metadata" "Time Estimate" 2 false)
                        
                                    (mkField "projects" "organization" "organization" "Projects" 0 false)
                                    (mkField "subtasks" "organization" "organization" "Subtasks" 1 false)
                        
                                    (mkField "blocked-by" "dependency" "dependencies" "Blocked By" 0 true)
                                    (mkField "blocking" "dependency" "dependencies" "Blocking" 1 true)
                        
                                    (mkField "not_before" "user" "custom" "Not Before" 0 true)
                                    (mkField "effective_due" "user" "custom" "Effective Due" 1 false)
                                ];
                        
                                groups = [
                                    { id = "basic"; displayName = "Basic Information";
                                      order = 0; collapsible = false; defaultCollapsed = false; }
                                    { id = "metadata"; displayName = "Metadata";
                                      order = 1; collapsible = true; defaultCollapsed = false; }
                                    { id = "organization"; displayName = "Organization";
                                      order = 2; collapsible = true; defaultCollapsed = false; }
                                    { id = "dependencies"; displayName = "Dependencies";
                                      order = 3; collapsible = true; defaultCollapsed = false; }
                                    { id = "custom"; displayName = "Custom Fields";
                                      order = 4; collapsible = true; defaultCollapsed = false; }
                                ];
                            };

                    
                        # View Commands / Base File Paths
                        commandFileMapping = {
                            "open-tasks-view" = "silvervault/bases/Tasks.base";
                            "open-advanced-calendar-view" = "silvervault/bases/Calendar.base";
                            "open-agenda-view" = "silvervault/bases/Agenda.base";
                            "open-calendar-view" = "silvervault/bases/Mini Calendar.base";
                            "open-kanban-view" = "silvervault/bases/Kanban.base";
                            "pomodoro-stats-base" = "silvervault/bases/Pomodoro.base";
                            "relationships" = "silvervault/bases/Relationships.base";
                        };
                    };
                }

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
                    settings.settings = {
                        tagsToReview = [ "#fleeting" "#unprocessed" ];
                        noteFoldersToIgnore = [ "**/*.excalidraw.md" "silvervault/templates/**" ];
                        autoNextNote = true;
                        enableNoteReviewPaneOnStartup = false;
                        flashcardEasyText = "Later";
                        flashcardGoodText = "Soon";
                        flashcardHardText = "Urgent";
                        preferredDateFormatForNoteReviewQueue = "DD MMMM YYYY";
                    };
                }
                obsidian-tikzjax
                maps
                base-graph
                html-docs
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
        fullterm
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
