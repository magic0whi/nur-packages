# nix-packages

Personal NUR (Nix User Repository) following the layout of
[Prince213/nix-packages](https://github.com/Prince213/nix-packages).

## Usage

```nix
{
  inputs.nix-packages.url = "github:proteus/nix-packages";
}
```

Or as an overlay:

```nix
nixpkgs.overlays = [ (import ./pkgs/top-level/all-packages.nix) ];
```

## Packages

- `kodama` — Typst-friendly static Zettelkästen site generator.