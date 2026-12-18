{ pkgs, lib }:

pkgs.writeShellApplication {
    name = "zutty";
    runtimeEnv = {
        LIBGL_ALWAYS_SOFTWARE = "true";
        GALLIUM_DRIVER = "llvmpipe";
    };
    text = "exec ${lib.getExe' pkgs.zutty "zutty"} -fontpath ${pkgs.nerd-fonts.iosevka}/share/fonts -font iosevkanerdfontmono -fontsize 14 \"$@\"";
}
