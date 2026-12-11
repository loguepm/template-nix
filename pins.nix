# The sources, pinned in pins.json, which update.nix rewrites.
builtins.mapAttrs (
  _:
  {
    owner,
    repo,
    rev,
    hash,
    ...
  }:
  builtins.fetchTarball {
    url = "https://github.com/${owner}/${repo}/archive/${rev}.tar.gz";
    sha256 = hash;
  }
) (builtins.fromJSON (builtins.readFile ./pins.json))
