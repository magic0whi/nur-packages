# Firmware for StarFive VisionFive 2 peripherals that linux-firmware lacks, from
# StarFive's buildroot:
# - `starfive-firmware`: AP6256, RTL8852BU, AIC8800 and ECR6600U WiFi/Bluetooth
# - `wave511`: Wave511 VPU decoder firmware for the in-tree `wave5` driver
{
  lib,
  stdenvNoCC,
  fetchgit,
}:
stdenvNoCC.mkDerivation {
  pname = "starfive-firmware";
  version = "0-unstable-2025-08-20";

  src = fetchgit {
    url = "https://github.com/starfive-tech/buildroot.git";
    rev = "70e7c10de57195237ee4ae95f3c87637a39429b0";
    sparseCheckout = [
      "package/starfive/starfive-firmware"
      "package/starfive/wave511"
    ];
    hash = "sha256-0XH9NkwzArhI7JYOPmtPt8Gb/FXEspRVyOFAMbTrON0=";
  };
  sourceRoot = "buildroot-70e7c10/package/starfive";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/firmware/aic8800 $out/lib/firmware/aic8800DC $out/lib/firmware/aic8800_sdio
    install -m 0644 -t $out/lib/firmware \
      starfive-firmware/ap6256-bluetooth/BCM4345C5.hcd \
      starfive-firmware/ap6256-sdio-wifi/fw_bcm43456c5_ag.bin \
      starfive-firmware/ap6256-sdio-wifi/nvram_ap6256.txt \
      starfive-firmware/rtl8852bu-bluetooth/rtl8852bu_config \
      starfive-firmware/rtl8852bu-bluetooth/rtl8852bu_fw \
      starfive-firmware/ECR6600U-usb-wifi/ECR6600U_transport.bin \
      wave511/wave511_dec_fw.bin
    install -m 0644 -t $out/lib/firmware/aic8800 starfive-firmware/aic8800-usb-wifi/aic8800/*
    install -m 0644 -t $out/lib/firmware/aic8800DC starfive-firmware/aic8800-usb-wifi/aic8800DC/*
    install -m 0644 -t $out/lib/firmware/aic8800_sdio starfive-firmware/aic8800-sdio-wifi/aic8800D80/*

    runHook postInstall
  '';

  meta = {
    description = "WiFi/Bluetooth and VPU firmware for the StarFive VisionFive 2";
    homepage = "https://github.com/starfive-tech/buildroot/tree/70e7c10de57195237ee4ae95f3c87637a39429b0/package/starfive";
    license = lib.licenses.unfreeRedistributableFirmware;
    sourceProvenance = [ lib.sourceTypes.binaryFirmware ];
    platforms = lib.platforms.linux;
  };
}
