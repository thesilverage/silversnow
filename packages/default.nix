final: prev:

prev.lib.mapAttrs
    (name: type: final.callPackage (./${name}) { pkgs = final; })
    (prev.lib.filterAttrs
        (name: type: type == "directory")
        (builtins.readDir ./.))
