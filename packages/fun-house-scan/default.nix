{ pkgs }:

pkgs.writeShellApplication {
    name = "fun-house-scan";

    runtimeInputs = with pkgs; [
        coreutils
        sane-backends
        imv
        imagemagick
    ];

    text = builtins.readFile ./fun-house-scan.sh;
}
