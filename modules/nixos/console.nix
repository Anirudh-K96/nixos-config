# Console font and palette.
{ pkgs, ... }:

let
  # Cozette 6x13; U+2800 is needed for the Braille animation.
  consoleFont = pkgs.cozette.override {
    codepoints = [ "U+2800" ] ++ import (pkgs.path + "/pkgs/by-name/co/cozette/default-codepoints.nix");
  };
in
{
  # --- Console font and palette ---
  console.packages = [ consoleFont ];
  console.font = "${consoleFont}/share/consolefonts/cozette6x13.psfu";
  # LILAC 16-color palette; Ly's truecolor output maps to these slots.
  console.colors = [
    "000000"
    "ff6f9b"
    "a8e6cf"
    "d8b4ff"
    "b58fff"
    "c8a5ff"
    "4c3a70"
    "c79aff"
    "4c3a70"
    "ff6f9b"
    "a8e6cf"
    "d8b4ff"
    "b58fff"
    "e0c1ff"
    "4c3a70"
    "e8d8ff"
  ];
}
