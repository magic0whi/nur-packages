{
  fetchurl,
  lib,
  makeDesktopItem,
  makeWrapper,
  runCommand,
  stdenv,
  stdenvNoCC,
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

  seed = runCommand "thinkorswim-seed-${version}" { nativeBuildInputs = [ unzip ]; } ''
    mkdir -p "$out/share/thinkorswim"
    unzip -q ${
      fetchurl {
        # url = "https://tosmediaserver.schwab.com/installer/InstFiles/thinkorswim.zip";
        url = "https://firmware-backups.proteus-desktop.s3-pub.proteus.eu.org/thinkorswim.zip";
        hash = "sha256-UdBS9FKIb+N6u3ZBHfzYcw9Fi4PxJYR3smmp9YOfPhU=";
      }
    } -d "$out/share/thinkorswim"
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
in
stdenvNoCC.mkDerivation {
  pname = "thinkorswim";
  inherit version;

  dontUnpack = true;
  nativeBuildInputs = [
    makeWrapper
    unzip
  ];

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

    install -Dm644 ${
      makeDesktopItem {
        name = "thinkorswim";
        desktopName = "thinkorswim";
        genericName = "Trading Platform";
        comment = "Schwab thinkorswim desktop trading platform";
        exec = "thinkorswim %U";
        icon = "thinkorswim";
        terminal = false;
        categories = [
          "Office"
          "Finance"
        ];
        startupNotify = true;
      }
    }/share/applications/thinkorswim.desktop \
      $out/share/applications/thinkorswim.desktop

    for size in 16 20 32 40 48 128 256 512; do
      mkdir -p "$out/share/icons/hicolor/''${size}x''${size}/apps"
      unzip -p ${seed}/share/thinkorswim/suit/${version}/tos-suit-${version}.jar \
        "com/devexperts/tos/ui/user/icons/app/schwabBlue/''${size}.png" \
        > "$out/share/icons/hicolor/''${size}x''${size}/apps/thinkorswim.png"
    done

    runHook postInstall
  '';

  meta = {
    description = "Schwab thinkorswim desktop trading platform";
    homepage = "https://www.schwab.com/trading/thinkorswim/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "thinkorswim";
  };
}
