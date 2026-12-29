{
  lib,
  stdenvNoCC,
  fetchurl,
  githubUrl ? (url: url),
}:
let
  release = builtins.fromJSON (builtins.readFile ../latest.json);
  system = stdenvNoCC.hostPlatform.system;
  archive = release.platforms.${system} or (throw "keyring-rs: no release archive for ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "keyring-rs";
  inherit (release) version;

  src = fetchurl {
    url = githubUrl archive.url;
    inherit (archive) sha256;
  };

  dontBuild = true;
  # Preserve the signed macOS executable and the static musl binary byte-for-byte.
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 keyring "$out/bin/keyring"
    runHook postInstall
  '';

  meta = {
    description = "Bitwarden SSH agent with platform key stores";
    homepage = "https://github.com/fanxcv/keyring-rs";
    license = lib.licenses.mit;
    mainProgram = "keyring";
    platforms = builtins.attrNames release.platforms;
  };
}
