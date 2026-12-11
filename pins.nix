# The sources, locked in flake.lock, which Dependabot updates.
let
  lock = builtins.fromJSON (builtins.readFile ./flake.lock);
in
builtins.mapAttrs (
  _: node:
  let
    inherit (lock.nodes.${node}) locked;
  in
  builtins.fetchTarball {
    url = "https://github.com/${locked.owner}/${locked.repo}/archive/${locked.rev}.tar.gz";
    sha256 = locked.narHash;
  }
) lock.nodes.${lock.root}.inputs
