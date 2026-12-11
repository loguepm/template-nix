let
  inherit (import ./default.nix) pkgs;
  inherit (pkgs) lib;

  # Ignored files, such as .envrc or .env.local, stay out of the store. jj
  # tracks new files itself, so nothing needs a git add. jj run checks commits
  # out under .jj/, without .git but also without the ignored files.
  src = lib.fileset.toSource {
    root = ./.;
    fileset = if builtins.pathExists ./.git then lib.fileset.gitTracked ./. else ./.;
  };

  check =
    name: tool: script:
    pkgs.runCommandLocal "check-${name}" { nativeBuildInputs = [ tool ]; } ''
      cd ${src}
      ${script}
      touch $out
    '';
in
{
  nixfmt = check "nixfmt" pkgs.nixfmt "find . -name '*.nix' -exec nixfmt --check {} +";
  deadnix = check "deadnix" pkgs.deadnix "deadnix --fail .";
  statix = check "statix" pkgs.statix "statix check .";
  yamlfmt = check "yamlfmt" pkgs.yamlfmt "yamlfmt -lint .";
  mdformat = check "mdformat" pkgs.mdformat "find . -name '*.md' -exec mdformat --check {} +";
  actionlint = check "actionlint" pkgs.actionlint "actionlint .github/workflows/*.yml";
  # --offline: the build sandbox has no network.
  zizmor = check "zizmor" pkgs.zizmor "zizmor --offline .";
}
