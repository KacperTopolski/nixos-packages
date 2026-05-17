{ lib
, stdenv
, fetchurl
, makeWrapper
, jdk
, copyDesktopItems
, makeDesktopItem
}:

stdenv.mkDerivation rec {
  pname = "mcaselector";
  version = "2.7";

  jdk-fx = jdk.override {
    enableJavaFX = true;
  };

  src = fetchurl {
    url = "https://github.com/Querz/mcaselector/releases/download/${version}/mcaselector-${version}.jar";
    hash = "sha256-pdJIQmoZhIfvQAHMGy0+IjQviMjFOrNsI69PHLQ9WpE=";
  };

  icon = fetchurl {
    url = "https://raw.githubusercontent.com/Querz/mcaselector/055755727463e37832df50ac86d597476c0304b8/installer/linux/icon.png";
    hash = "sha256-nUHTxFHKhp//AL3/B43iXPmp/gcCQPgrEqGAV23U/Vs=";
  };

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "MCA Selector";
      desktopName = "MCA Selector";
      icon = "mcaselector";
      comment = "Select, edit, and export chunks of your Minecraft world";
      categories = [ "Game" "X-GameTool" "Java" ];
      exec = "mcaselector";
      terminal = false;
    })
  ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 "$src" "$out/lib/${pname}.jar"
    install -Dm644 "${icon}" "$out/share/icons/${pname}.png"

    mkdir -p "$out/bin"
    makeWrapper ${jdk-fx}/bin/java "$out/bin/${pname}" \
      --add-flags "-jar $out/lib/${pname}.jar"

    runHook postInstall
  '';
}
