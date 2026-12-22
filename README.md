# nix-packages

Personal NUR (Nix User Repository) following the layout of
[Prince213/nix-packages](https://github.com/Prince213/nix-packages).

## Usage

```nix
{
  inputs.nix-packages.url = "github:proteus/nix-packages";
}
```

As an overlay:

```nix
nixpkgs.overlays = [ inputs.nix-packages.overlays.default ];
```

## Packages

- `img-gpu-powervr` — PowerVR Rogue (DDK 1.19) user-space and firmware for the StarFive JH7110.
- `kodama` — Typst-friendly static Zettelkästen site generator.
- `mesa-pvr` — Mesa 22.1 with the PowerVR DDK 1.19 Gallium shim, for the StarFive JH7110.
- `thinkorswim` — Schwab thinkorswim desktop trading platform.
