{
  pkgs,
  lib,
  config,
  ...
}:

let
  # proto from its own release build: nixpkgs trails it by minor versions or
  # more. Linux takes the static musl build, so no loader needs patching.
  proto =
    let
      version = "0.63.1";
      inherit (pkgs.stdenv.hostPlatform) system;
      target =
        {
          aarch64-darwin = "aarch64-apple-darwin";
          x86_64-darwin = "x86_64-apple-darwin";
          aarch64-linux = "aarch64-unknown-linux-musl";
          x86_64-linux = "x86_64-unknown-linux-musl";
        }
        .${system} or (throw "proto ${version}: no release build for ${system}");
      hashes = {
        aarch64-apple-darwin = "8bfde4c862381eeb6e82d0858bb6215732cbd1e384e4eae45da8fa08095e0ffd";
        x86_64-apple-darwin = "aaaff78c7125de1b765f00177f35da75ee16fb1363e07632ace27213ff5d893b";
        aarch64-unknown-linux-musl = "111f5b6a38d3979ebafbc095c8d91ef69c99d1f018addb3582179d4ab91b3441";
        x86_64-unknown-linux-musl = "8596b98ccd833d1203e71931ba25e866d3239f9d3859c922a035a7b830f29d17";
      };
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "proto";
      inherit version;
      src = pkgs.fetchurl {
        url = "https://github.com/moonrepo/proto/releases/download/v${version}/proto_cli-${target}.tar.xz";
        sha256 = hashes.${target};
      };
      sourceRoot = "proto_cli-${target}";
      installPhase = ''
        runHook preInstall
        install -Dm755 -t $out/bin proto proto-shim
        runHook postInstall
      '';
    };

  # The application toolchain .prototools pins (moon), on PATH. proto's home
  # is this repository's, in the git common dir so every worktree shares it,
  # and only this repository's pins are read.
  protoHome = ''
    PROTO_HOME="$(${lib.getExe pkgs.git} rev-parse --path-format=absolute --git-common-dir)/proto"
    export PROTO_HOME
  '';
  activate = ''
    ${protoHome}
    eval "$(${proto}/bin/proto activate bash --export --no-bin --config-mode upwards 2>/dev/null)"
  '';

  # convco, which the commit-msg hook holds each message to .versionrc with,
  # and root:commits each commit since the newest release tag: one package
  # for both, so one convco checks every commit. nixpkgs' build, pinned by
  # devenv.lock and asserted to be this version
  # (tools-at-their-pinned-versions).
  convco =
    assert pkgs.convco.version == "0.6.3";
    pkgs.convco;

  # The linter root:lint runs over the tree's Nix, devenv.nix and
  # treefmt.nix: nixpkgs' build, pinned by devenv.lock and asserted to be
  # this version, so every host that runs the gate runs the same. treefmt.nix's
  # nixfmt and deadnix are from the same nixpkgs.
  statix =
    assert pkgs.statix.version == "0.5.8-unstable-2026-07-17";
    pkgs.statix;
in
{
  # The system tools are this file's, pinned by devenv.lock; moon is
  # .prototools', installed by the plugin-boomdrive-alpha:proto:install task
  # on entering the shell and activated by enterShell. A plugin ships only
  # its own program, and a repository pins each other tool that its own gate
  # runs (a-plugin-ships-only-its-own-program-and-a-repository-pins-each-other-tool):
  # this one's gate runs treefmt and its formatters, statix, convco and git,
  # and no check of its own runs openspec, so it pins none. A kind's prompts
  # that run openspec run it in the repository that locks the kind, by that
  # repository's pin.
  packages = [
    pkgs.git
    proto
    # The root's lint (moon.yml).
    statix
    # The commit-msg hook's convco, which root:commits runs.
    convco
  ];

  # moon's task archives (.moon/cache/outputs) are a link into the git common
  # dir, so every worktree shares them. The rest of .moon/cache records the
  # checkout's absolute paths and stays its own.
  enterShell = ''
    if _moon_root="$(git rev-parse --show-toplevel 2>/dev/null)" &&
      _moon_common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
      _moon_cache="$_moon_root/.moon/cache"
      [ -L "$_moon_cache" ] && rm -f "$_moon_cache"
      mkdir -p "$_moon_common/moon-outputs" "$_moon_cache"
      if [ ! -L "$_moon_cache/outputs" ]; then
        rm -rf "$_moon_cache/outputs"
        ln -s "$_moon_common/moon-outputs" "$_moon_cache/outputs"
      fi
      # moon puts $MOON_HOME/bin on every task's PATH too: this repository's,
      # beside proto's, so no moon of the user's runs in a task.
      MOON_HOME="$_moon_common/moon-home"
      export MOON_HOME
    fi
    unset _moon_root _moon_common _moon_cache
    # Only activates: sluice sources this inside its executor, where
    # nothing may be installed.
    ${activate}
  '';

  # The versions .prototools lists, installed on entering the shell, before
  # enterShell activates them. A task, not part of enterShell: the script
  # `devenv print-dev-env` prints holds enterShell and none of the tasks, so
  # a check run sourcing it never installs.
  tasks."plugin-boomdrive-alpha:proto:install" = {
    exec = ''
      cd "$(${lib.getExe pkgs.git} rev-parse --show-toplevel)"
      ${protoHome}
      ${proto}/bin/proto install --config-mode upwards
    '';
    before = [ "devenv:enterShell" ];
  };

  treefmt.enable = true;
  treefmt.config = {
    imports = [ ./treefmt.nix ];
    # The tree is found from where treefmt runs, by this file, rather than
    # devenv's evaluated root written into the wrapper.
    projectRootFile = "devenv.nix";
  };

  # The floor under every commit, installed into the common hooks directory
  # on `devenv shell`: convco refuses a message that is not a conventional
  # commit (.versionrc), and treefmt formats what the commit stages. The
  # hook's convco is the asserted one above, which root:commits runs with
  # the same --config over the commits since the newest release tag
  # (check-commits.sh).
  git-hooks.hooks = {
    convco = {
      enable = true;
      package = convco;
      settings.configPath = ".versionrc";
    };
    treefmt.enable = true;
  };

  # devenv 2.4 installs the hook with an absolute config path into the hooks
  # directory every worktree shares; a plain `prek install` writes no path,
  # and prek reads the config at the top of the worktree the commit is in.
  # Remove this once devenv installs without the absolute path
  # (cachix/devenv#3270).
  tasks."devenv:git-hooks:install".exec = lib.mkForce ''
    set -euo pipefail
    hooks="$(${lib.getExe pkgs.git} rev-parse --path-format=absolute --git-path hooks)"
    for type in pre-commit commit-msg; do
      if ! grep -q 'File generated by prek' "$hooks/$type" 2>/dev/null || grep -q -- '--config=' "$hooks/$type"; then
        ${lib.getExe config.git-hooks.package} install --force -t "$type"
      fi
    done
  '';
}
