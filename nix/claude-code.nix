# Claude Code native binary from Anthropic's release bucket.
# Always builds the latest release, resolved at evaluation time (needs --impure).
{ stdenv
, lib
, makeWrapper
}:

let
  base = "https://downloads.claude.ai/claude-code-releases";
  system = stdenv.hostPlatform.system;
  platform = { aarch64-linux = "linux-arm64"; x86_64-linux = "linux-x64"; }.${system}
    or (throw "claude-code: unsupported system ${system}");
  version = lib.fileContents (builtins.fetchurl "${base}/latest");
  manifest = lib.importJSON (builtins.fetchurl "${base}/${version}/manifest.json");
  binary = builtins.fetchurl "${base}/${version}/${platform}/claude";
in
assert lib.assertMsg (builtins.hashFile "sha256" binary == manifest.platforms.${platform}.checksum)
  "claude-code ${version}: download does not match the release manifest checksum";
stdenv.mkDerivation {
  pname = "claude-code";
  inherit version;
  src = binary;

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;

  # Bun single-file executable: patchelf or strip would corrupt the embedded payload.
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/libexec/claude-code/claude
    makeWrapper $out/libexec/claude-code/claude $out/bin/claude \
      --set DISABLE_AUTOUPDATER 1
    runHook postInstall
  '';

  meta = {
    description = "Claude Code CLI by Anthropic";
    homepage = "https://code.claude.com";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" "x86_64-linux" ];
    mainProgram = "claude";
  };
}
