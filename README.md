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

- `kodama` — Typst-friendly static Zettelkästen site generator.
- `thinkorswim` — Schwab thinkorswim desktop trading platform.
