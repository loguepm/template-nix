let
  inherit (import ./default.nix) pkgs;
in
# Moves each pin of pins.json to the last commit of its branch that is at
# least 7 days old, as Dependabot's cooldown did.
pkgs.writeShellApplication {
  name = "update";
  runtimeInputs = [
    pkgs.coreutils
    pkgs.curl
    pkgs.jq
  ];
  text = ''
    pins=pins.json
    until=$(date -u -d '7 days ago' +%Y-%m-%dT%H:%M:%SZ)
    # A token raises the GitHub API limit from 60 to 5000 requests an hour.
    auth=()
    if [ -n "''${GH_TOKEN:-}" ]; then
      auth=(-H "Authorization: Bearer $GH_TOKEN")
    fi

    for name in $(jq -r 'keys[]' "$pins"); do
      read -r owner repo branch old < <(jq -r --arg n "$name" '.[$n] | "\(.owner) \(.repo) \(.branch) \(.rev)"' "$pins")
      new=$(curl -fsSL "''${auth[@]}" \
        "https://api.github.com/repos/$owner/$repo/commits?sha=$branch&until=$until&per_page=1" |
        jq -r '.[0].sha')
      if [ "$new" = "$old" ]; then
        continue
      fi
      hash=$(nix-hash --to-sri --type sha256 \
        "$(nix-prefetch-url --unpack "https://github.com/$owner/$repo/archive/$new.tar.gz" 2>/dev/null)")
      jq --arg n "$name" --arg rev "$new" --arg hash "$hash" \
        '.[$n].rev = $rev | .[$n].hash = $hash' "$pins" > "$pins.tmp"
      mv "$pins.tmp" "$pins"
      echo "- $name: [\`''${old:0:8}\` to \`''${new:0:8}\`](https://github.com/$owner/$repo/compare/$old...$new)"
    done
  '';
}
