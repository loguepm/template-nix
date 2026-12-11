let
  pins = import ./pins.nix;
in
{
  inherit pins;
  # Empty config and overlays keep ~/.config/nixpkgs out of the build.
  pkgs = import pins.nixpkgs {
    config = { };
    overlays = [ ];
  };
}
