{
  inputs = {
    meta-flake.url = "git+https://git.proteus.eu.org/proteus/meta-flake";
    flake-parts.follows = "meta-flake/flake-parts";
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    inputs@{
      flake-parts,
      meta-flake,
      self,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        meta-flake.flakeModules.pkgs
        meta-flake.flakeModules.treefmt
      ];
      inherit (meta-flake.const) systems;
      flake.overlays.default = import ./pkgs/top-level/all-packages.nix;
      perSystem =
        {
          system,
          lib,
          pkgs,
          ...
        }:
        let
          overlay = self.overlays.default;
        in
        {
          packages = lib.filterAttrs (_: lib.meta.availableOn { inherit system; }) (overlay (pkgs.extend overlay) pkgs);
          legacyPackages = pkgs.extend overlay;
        };
    };
}
