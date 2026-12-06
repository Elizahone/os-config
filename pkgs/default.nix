# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
pkgs: {
  piuma = pkgs.callPackage ./piuma { };
  gf-wayland = pkgs.callPackage ./gf { };
  gf-x11= pkgs.callPackage ./gf { wayland-enable = false; };
}
