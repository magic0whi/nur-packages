final: prev:
prev.lib.concatMapAttrs (_: v: v) (
  prev.lib.packagesFromDirectoryRecursive {
    inherit (final) callPackage;
    directory = ../by-name;
  }
)
