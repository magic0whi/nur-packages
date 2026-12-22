# StarFive's vendor kernel for the VisionFive 2: mainline still lacks the JH7110 display
# pipeline (DC8200 + Inno HDMI nodes) and the ESWIN ECR6600U USB WiFi driver of the
# bundled dongle. Pinned to the tip of `JH7110_VisionFive2_6.12.y_devel`, which is also
# the commit the `JH7110_VF2_6.12_v6.0.0` SDK (U-Boot/OpenSBI) builds. That tree is
# 6.12.5; `stable.nix` brings it up to the latest 6.12.y.
#
# Use with `pkgs.linuxPackagesFor pkgs.linux-starfive-vf2`
{
  lib,
  buildLinux,
  fetchFromGitHub,
  fetchurl,
  runCommand,
  buildPackages,
  linuxKernel,
  ...
}@args:
let
  suffix = "starfive-vf2";
in
buildLinux (
  args
  // rec {
    version = "6.12.122";
    pname = "linux-${suffix}";
    src = fetchFromGitHub {
      owner = "starfive-tech";
      repo = "linux";
      rev = "4cecf169f38eb94b40e307f5f870055e4d9d64f1";
      hash = "sha256-mdQcJQVnAxnHnI1at8bytLoCUe7lf9FksfyNFf3tpgw=";
    };
    defconfig = "starfive_visionfive2_defconfig";
    structuredExtraConfig = with lib.kernel; {
      # The vendor defconfig leaves these off; NixOS uses them (`security.lsm`,
      # `services.scx-loader`)
      SECURITY = yes;
      SECURITY_LANDLOCK = yes;
      SECURITY_YAMA = yes;
      BPF_LSM = yes;
      BPF_JIT = yes;
      SCHED_CLASS_EXT = yes;

      # These configs set by the vendor defconfig; builds drivers for other platforms
      # and turns on RANDSTRUCT_FULL, whose GCC plugin uses `CONST_CAST` (removed
      # in GCC 16)
      COMPILE_TEST = no;
      RANDSTRUCT_NONE = yes;
      GCC_PLUGINS = no;

      # StarFive's copy builds another `ov5640.ko`, clashing with mainline's
      # `VIDEO_OV5640` module, which drives the same sensor
      VIN_SENSOR_OV5640 = no;

      # Wave511 H.264/HEVC decoder as a V4L2 M2M device (`h264_v4l2m2m` in FFmpeg,
      # `v4l2h264dec` in GStreamer). The vendor defconfig only reaches it through
      # `COMPILE_TEST`; see `patches/wave5-starfive.patch`
      VIDEO_WAVE_VPU = module;
    };
    kernelPatches =
      import ./stable.nix {
        inherit
          lib
          fetchurl
          runCommand
          buildPackages
          ;
      }
      ++ (with linuxKernel.kernelPatches; [
        bridge_stp_helper
        request_key_helper
      ])
      # Fixes from cwt's Arch Linux kernel, built from the same vendor tag
      ++
        lib.mapAttrsToList
          (name: hash: {
            inherit name;
            patch = fetchurl {
              url = "https://raw.githubusercontent.com/cwt-vf2/linux-cwt-starfive-vf2/d25d65d3ecd0a6f3a484b049c49996713b29a121/linux-${name}.patch";
              inherit hash;
            };
          })
          {
            # `tda998x_pin.c` passes an undeclared table to `MODULE_DEVICE_TABLE`, which
            # breaks it as a module (`autoModules`)
            "04-fix_broken_gpu-drm-i2c-tda998x" = "sha256-yj+qkXs1kuzSseOPbzgh2X6eZkdSuTzmfg69I/+DaVo=";
            "06-fix_drm_img_rogue_buffer_overflow" = "sha256-yQ71ri7fWVSX4jBQtmgMoVsc85n8haMiwbO+0R2/s2g=";
            # StarFive's camera sensor drivers (turned on by `autoModules`) still use
            # `i2c_driver.probe_new`, removed in Linux 6.6
            "07-fix_starfive_v4l2_for_6.12_kernel" = "sha256-1uw6JHq5llU4cVMrOCa1AFZk6SNENEaPbcgj3tXa/3g=";
          }
      ++
        map
          (name: {
            inherit name;
            patch = ./patches + "/${name}.patch";
          })
          [
            "img-rogue-notintermediate"
            "img-rogue-no-werror"
            "img-rogue-assign-str"
            "wave5-starfive"
            "ecrnx-link-id"
            "vendor-wifi-set-monitor-channel"
            "purgatory-memcpy-cflags"
          ]
      # Extra patches from `.override` (`boot.kernelPatches`).
      ++ args.kernelPatches or [ ];
    extraMeta = {
      branch = lib.versions.majorMinor version;
      platforms = [ "riscv64-linux" ];
    };
  }
)
