# nix-packages

Personal NUR (Nix User Repository) following the layout of
[Prince213/nix-packages](https://github.com/Prince213/nix-packages).

## Usage

```nix
{ inputs.nix-packages.url = "github:proteus/nix-packages"; }
```

As an overlay:

```nix
nixpkgs.overlays = [ inputs.nix-packages.overlays.default ];
```

## Packages

- `bilibili-mcp` -- MCP server for Bilibili.
- `img-gpu-powervr` -- PowerVR Rogue (DDK 1.19) user-space and firmware for the StarFive JH7110.
- `kodama` -- Typst-friendly static Zettelkästen site generator.
- `linux-starfive-vf2` -- StarFive's 6.12 vendor kernel for the VisionFive 2, with 6.12.y stable updates.
- `mesa-pvr` -- Mesa 22.1 with the PowerVR DDK 1.19 Gallium shim, for the StarFive JH7110.
- `paperless-mcp` -- MCP server for interacting with a Paperless-NGX API server.
- `paperless-rapidocr` -- Paperless-ngx parser plugin using RapidOCR (PaddleOCR PP-OCRv6, ONNX).
- `starfive-firmware` -- WiFi/Bluetooth and Wave511 VPU firmware for the StarFive VisionFive 2.
- `thinkorswim` -- Schwab thinkorswim desktop trading platform.
- `xiaohongshu-mcp` -- MCP server for xiaohongshu.com.
