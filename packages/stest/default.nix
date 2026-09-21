{ stdenv, lib, ... }:

stdenv.mkDerivation {
    pname = "stest";
    version = "5.4";

    src = ./.;

    preConfigure = ''
    	makeFlagsArray+=(
    	    PREFIX="$out"
    	    CC="$CC"
    	)
    '';
}
