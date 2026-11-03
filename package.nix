{
  lib,
  callPackage,
  fetchFromGitHub,
  runCommand,
  rustPlatform,
  src,
  zig_0_16,
}:
let
  version = (builtins.fromTOML (builtins.readFile (src + "/Cargo.toml"))).workspace.package.version;
  ghosttySrc = fetchFromGitHub {
    owner = "ghostty-org";
    repo = "ghostty";
    rev = "22d13172cde98a0a4dda05d3d6a3fcb0dd8ed018";
    hash = "sha256-tRtgTg/i3w1nFdRHU2IGekfJN8EyP+HARW4MtoUZyqk=";
  };
  ghosttyDeps = callPackage (ghosttySrc + "/build.zig.zon.nix") {
    name = "libghostty-vt-zig-dependencies";
    linkFarm = name: entries:
      runCommand name { } ''
        mkdir -p $out
        ${lib.concatMapStringsSep "\n" (entry: "cp -rL ${entry.path} $out/${entry.name}") entries}
      '';
  };
in
rustPlatform.buildRustPackage {
  pname = "tui-test";
  inherit version src;

  cargoLock = {
    lockFile = src + "/Cargo.lock";
    outputHashes = {
      "libghostty-vt-0.2.1" = "sha256-TRE4lPs23B3dYyZ8usbyltDpLNT1/wDUquPx2cX98pM=";
    };
  };
  cargoBuildFlags = [ "-p" "tui-test-cli" ];
  doCheck = false;
  preBuild = ''
    export PATH="${zig_0_16}/bin:$PATH"
  '';
  GHOSTTY_SOURCE_DIR = ghosttySrc;
  GHOSTTY_ZIG_SYSTEM_DIR = ghosttyDeps;

  meta = {
    description = "Control, inspect, test, and record shell sessions and terminal applications";
    homepage = "https://github.com/microsoft/tui-test";
    changelog = "https://github.com/microsoft/tui-test/releases/tag/0.1.1";
    license = lib.licenses.mit;
    mainProgram = "tui-test";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
