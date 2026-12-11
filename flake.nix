# Only locks the sources for pins.nix: Dependabot updates flake.lock.
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  outputs = _: { };
}
