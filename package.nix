{
  lib,
  rustPlatform,
  src,
}:
let
  version = (builtins.fromTOML (builtins.readFile (src + "/Cargo.toml"))).package.version;
in
rustPlatform.buildRustPackage {
  pname = "shell-use";
  inherit version src;

  cargoLock.lockFile = src + "/Cargo.lock";

  meta = {
    description = "A headless terminal CLI + daemon for driving, asserting on, and recording shells";
    homepage = "https://github.com/microsoft/shell-use";
    changelog = "https://github.com/microsoft/shell-use/releases";
    license = lib.licenses.mit;
    mainProgram = "shell-use";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
