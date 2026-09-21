final: prev:

prev.lib.mapAttrs
    (name: type: final.callPackage (./${name}) {})
    (prev.lib.filterAttrs
        (name: type: type == "directory")
        (builtins.readDir ./.))
