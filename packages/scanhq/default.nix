{ pkgs }:

pkgs.writeShellApplication {
    name = "scanhq";

    runtimeInputs = with pkgs; [
        coreutils
        sane-backends
        imv
        imagemagick
    ];

    text = builtins.readFile ./scanhq.sh;
}
