{ pkgs }:

let
  scanhq = pkgs.writeShellApplication {
    name = "scanhq";

    runtimeInputs = with pkgs; [
      coreutils
      sane-backends
      imv
      imagemagick
    ];

    text = builtins.readFile ./scanhq.sh;
  };

  funHouseScan = pkgs.writeShellApplication {
    name = "fun-house-scan";

    runtimeInputs = [
      scanhq
      pkgs.imagemagick
    ];

    text = builtins.readFile ./fun-house-scan.sh;
  };
in
pkgs.symlinkJoin {
  name = "silver-scan";

  paths = [
    scanhq
    funHouseScan
  ];
}
