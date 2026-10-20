{ fetchurl, runCommand, ... }:

let
    version = "0.1.0-beta.4";

    mainJs = fetchurl {
        url = "https://github.com/thesilverage/freelay/releases/download/${version}/main.js";
        hash = "sha256-/QC+UDzldJbTx7/l6y4UwNWaicTsazwAZtmi2FU4Ju0=";
    };

    manifest = fetchurl {
        url = "https://github.com/thesilverage/freelay/releases/download/${version}/manifest.json";
        hash = "sha256-NNIw5qPEymceFYjLctOHReJe3ouZElIPwJkyL6uKmPo=";
    };

    styles = fetchurl {
        url = "https://github.com/thesilverage/freelay/releases/download/${version}/styles.css";
        hash = "sha256-ywsx7d7x/qxakzkxRkl/DIaNL1kbok/zFcoehSCZUmc=";
    };
in
runCommand "freelay-plugin-${version}" {
    passthru.manifestId = "freelay";
} ''
    mkdir -p "$out"
    cp ${mainJs} "$out/main.js"
    cp ${manifest} "$out/manifest.json"
    cp ${styles} "$out/styles.css"
''
