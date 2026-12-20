# Dev shell for ci/render.sh, used by .github/workflows/renders.yml.
# `kicad` (not `kicad-small`) carries the stock 3D model library.
# xvfb-run gives `kicad-cli pcb render` a display on a headless machine.
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [
          pkgs.kicad
          pkgs.xvfb-run
          pkgs.imagemagick
        ];
      };
    };
}
