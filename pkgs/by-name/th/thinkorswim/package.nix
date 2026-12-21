{
  fetchurl,
  lib,
  makeDesktopItem,
  makeWrapper,
  runCommand,
  stdenv,
  stdenvNoCC,
  symlinkJoin,
  unzip,
  writeShellScript,

  coreutils,
  p7zip,
  zulu21,

  alsa-lib,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  systemd,
  zlib,
}:
# Based on gitlab:yisraeldov/thinkorswim-flake, with runtime layout informed
# by BaseMale/nix-thinkorswim and AUR thinkorswim-bin. Bump `hash` when the
# build reports a mismatch, since Schwab replaces the unversioned installer
# archive on each release.
let
  java = zulu21;
  version = "1994.1.16";

  thinkorswimZip = fetchurl {
    # url = "https://tosmediaserver.schwab.com/installer/InstFiles/thinkorswim.zip";
    url = "https://firmware-backups.proteus-desktop.s3-pub.proteus.eu.org/thinkorswim.zip";
    hash = "sha256-UdBS9FKIb+N6u3ZBHfzYcw9Fi4PxJYR3smmp9YOfPhU=";
  };

  seed = runCommand "thinkorswim-seed-${version}" { nativeBuildInputs = [ unzip ]; } ''
    mkdir -p "$out/share/thinkorswim"
    unzip -q ${thinkorswimZip} -d "$out/share/thinkorswim"
  '';

  launcher = writeShellScript "thinkorswim-launcher" ''
    set -euo pipefail

    data_home="''${XDG_DATA_HOME:-$HOME/.local/share}"
    tos_home="''${THINKORSWIM_HOME:-$data_home/thinkorswim}"

    if [ "''${THINKORSWIM_RESET:-0}" = 1 ]; then
      rm -rf -- "$tos_home"
    fi

    if [ ! -f "$tos_home/launcher.jar" ]; then
      mkdir -p "$tos_home"
      cp -r "${seed}/share/thinkorswim"/. "$tos_home"/
      chmod -R u+rwX "$tos_home"
    fi

    cd "$tos_home"

    vmoptions="$tos_home/.nix-thinkorswim.vmoptions"
    skip_next=0
    while IFS= read -r line; do
      if [ "$skip_next" = 1 ]; then
        skip_next=0
        continue
      fi

      if [ "$line" = "-classpath/p" ]; then
        skip_next=1
        continue
      fi

      if [[ "$line" == "-classpath/p "* ]]; then
        continue
      fi

      printf '%s\n' "$line"
    done < "$tos_home/thinkorswim.vmoptions" > "$vmoptions"

    if [ -f "$tos_home/usergui/index.xml" ]; then
      usergui_index="$(<"$tos_home/usergui/index.xml")"
      usergui_version="''${usergui_index#*default=\"}"
      usergui_version="''${usergui_version%%\"*}"
      if [ -f "$tos_home/usergui/$usergui_version/usergui.jnlp" ]; then
        exec java "@$vmoptions" -cp "$tos_home/usergui/$usergui_version/*" \
          com.devexperts.tos.ui.user.DesktopStarter "$@"
      fi
    fi

    exec java "@$vmoptions" -jar launcher.jar "$@"
  '';

  meta = {
    description = "Schwab thinkorswim desktop trading platform";
    homepage = "https://www.schwab.com/trading/thinkorswim/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "thinkorswim";
  };

  thinkorswim = stdenvNoCC.mkDerivation {
    pname = "thinkorswim";
    inherit version meta;

    dontUnpack = true;
    nativeBuildInputs = [ makeWrapper ];

    installPhase = ''
      runHook preInstall

      install -Dm755 ${launcher} $out/libexec/thinkorswim/thinkorswim
      makeWrapper $out/libexec/thinkorswim/thinkorswim $out/bin/thinkorswim \
        --prefix PATH : ${
          lib.makeBinPath [
            java
            coreutils
            p7zip
          ]
        } \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            alsa-lib
            at-spi2-core
            atk
            cairo
            cups
            dbus
            expat
            fontconfig
            freetype
            gdk-pixbuf
            glib
            gtk3
            libdrm
            libgbm
            libGL
            libx11
            libxcb
            libxcomposite
            libxcursor
            libxdamage
            libxext
            libxfixes
            libxi
            libxkbcommon
            libxrandr
            libxrender
            libxshmfence
            libxtst
            nspr
            nss
            pango
            stdenv.cc.cc.lib
            systemd
            zlib
          ]
        } \
        --set JAVA_HOME ${java}

      runHook postInstall
    '';
  };

  desktopItem = makeDesktopItem {
    name = "thinkorswim";
    desktopName = "thinkorswim";
    genericName = "Trading Platform";
    comment = "Schwab thinkorswim desktop trading platform";
    exec = "thinkorswim %U";
    terminal = false;
    categories = [
      "Office"
      "Finance"
    ];
    startupNotify = true;
  };
in
symlinkJoin {
  name = "thinkorswim-${version}";
  paths = [
    thinkorswim
    desktopItem
  ];
  inherit meta;
}
