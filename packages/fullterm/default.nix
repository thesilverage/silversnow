{ stdenv, fetchFromGitHub, pkg-config, freetype, wayland, libxkbcommon, makeWrapper, nerd-fonts, ... }:

stdenv.mkDerivation {
    pname = "fullterm";
    version = "0.1";

    src = fetchFromGitHub {
        owner = "thesilverage";
        repo = "fullterm";
        rev = "fca61fb00bf7bf3cb100d987ebc94a8791fbdfe5";
        hash = "sha256-N5huvk6pXFxHCoQXnb9occZKOujeZsCSIA2pXapsE58=";
    };

    nativeBuildInputs = [ pkg-config makeWrapper ];
    buildInputs = [ freetype wayland libxkbcommon ];

    makeFlags = [ "PREFIX=$(out)" ];

    postInstall = ''
        wrapProgram "$out/bin/fullterm" \
            --add-flags "--font ${nerd-fonts.iosevka}/share/fonts/truetype/NerdFonts/Iosevka/IosevkaNerdFontMono-Regular.ttf --font-size 14"
    '';
}
