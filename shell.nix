let
  inherit (import ./default.nix) pkgs;
in
pkgs.mkShellNoCC {
  packages = [
    pkgs.nixd
    pkgs.nixfmt
    pkgs.deadnix
    pkgs.statix
    pkgs.yamlfmt
    pkgs.mdformat
    pkgs.actionlint
    pkgs.zizmor
  ];
}
