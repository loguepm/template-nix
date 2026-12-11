# template-nix

A Nix project template without flakes: `nix-shell` for the development
environment, `nix-build` for the checks, Dependabot for the pins.

## Usage

```sh
gh repo create <name> --template loguepm/template-nix --private --clone
cd <name>
jj git init --colocate
echo "use nix" > .envrc && direnv allow
```

jj keeps its settings outside the repository: paste them into
`jj config edit --repo`, in each clone.

```toml
[fix.tools.nixfmt]
command = ["nixfmt", "--filename=$path"]
patterns = ["glob:\"**/*.nix\""]

[fix.tools.yamlfmt]
command = ["yamlfmt", "-in"]
patterns = ["glob:\"**/*.yml\"", "glob:\"**/*.yaml\""]

[fix.tools.mdformat]
command = ["mdformat", "-"]
patterns = ["glob:\"**/*.md\""]

[aliases]
check = ["run", "--ignore-changes", "-r", "trunk()..@", "--", "nix-build", "check.nix", "--no-out-link"]
push = ["util", "exec", "--", "sh", "-c", "jj fix -s \"trunk()..@\" && jj check && jj git push \"$@\"", ""]
```

- `shell.nix` provides the tools: direnv loads it, or run `nix-shell`.
- `nix-build check.nix` checks formatting and lints. `jj fix` formats each
  commit not yet on `main`, `jj check` runs the checks on them, and `jj push`
  runs both before pushing.
- `default.nix` exposes the pinned `pkgs`, for the project's own build.
- `flake.nix` only locks the sources: it has no outputs, `pins.nix` reads
  `flake.lock`, and Dependabot updates it.
- CI runs the checks on Linux.
