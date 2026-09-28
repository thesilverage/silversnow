{ pkgs, lib }:

pkgs.writeShellApplication {
    name = "zutty";
    text = "exec ${lib.getExe' pkgs.zutty "zutty"} -fontpath ${pkgs.nerd-fonts.iosevka}/share/fonts -font iosevkanerdfontmono -fontsize 14 \"$@\"";
}
