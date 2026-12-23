# Override configH with the full header as a string, or replace just the example bindings:
# pkgs.hkd.override {
#     bindings = [
#         { mods = [ "M_META" ]; key = "KEY_ENTER"; cmd = [ (lib.getExe pkgs.foot) ]; }
#         { key = "KEY_VOLUMEUP"; cmd = [ (lib.getExe' pkgs.alsa-utils "amixer") "sset" "Master" "2%+" ]; repeat = true; }
#     ];
# }
{ lib, stdenv, fetchFromGitHub, libevdev, writeText, bindings ? null, configH ? null, ... }:

assert lib.assertMsg (bindings == null || configH == null) "hkd accepts either bindings or configH";

let
    # Escape question marks too, since C99 recognizes trigraphs inside string literals.
    cString = arg: lib.escape [ "?" ] (builtins.toJSON arg);

    renderBinding = { key, cmd, mods ? [], repeat ? false }:
        assert lib.assertMsg (cmd != [] && builtins.all builtins.isString cmd)
            "hkd requires a nonempty list of strings for ${key}.cmd";
        let
            mask = if mods == [] then "M_NONE" else lib.concatStringsSep " | " mods;
            args = lib.concatMapStringsSep ", " cString cmd;
        in
        "{ ${mask}, ${key}, (const char *const[]){ ${args}, NULL }, ${if repeat then "1" else "0"} },";

    bindingTable = writeText "bindings.h" ''
        static const struct binding bindings[] = {
            ${lib.concatMapStringsSep "\n    " renderBinding bindings}
        };
        #endif
    '';
in
stdenv.mkDerivation {
    pname = "hkd";
    version = "1.0.1-unstable-2026-12-22";

    src = fetchFromGitHub {
        owner = "thesilverage";
        repo = "hkd";
        rev = "06a33a0ccec1e45b28bb8122525d3d0e7e3365a4";
        hash = "sha256-cQ5mcPyzh3vaTn2b64Wc0DqV6zZeE2kqeKK4g8e8qgA=";
    };

    buildInputs = [ libevdev ];

    postPatch = lib.optionalString (configH != null) ''
        cp ${writeText "config.h" configH} config.h
    '' + lib.optionalString (bindings != null) ''
        sed -i '/^\/\* commands \*\/$/,$d' config.h
        cat ${bindingTable} >> config.h
    '';

    makeFlags = [
        "PREFIX=$(out)"
        "CPPFLAGS=-I${lib.getDev libevdev}/include/libevdev-1.0"
    ];

    meta = {
        mainProgram = "hkd";
        license = lib.licenses.mit;
        platforms = lib.platforms.linux;
    };
}
