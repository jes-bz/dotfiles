# T3 Code CLI/server, packaged from the official GitHub release tarball.
# The default tracks the latest release (needs --impure).
{ stdenv
, lib
, autoPatchelfHook
, fetchurl
, writeShellApplication
, jq
, vulkan-loader
, pinnedRelease ? null
}:

let
  release = "https://github.com/pingdotgg/t3code/releases";
  system = stdenv.hostPlatform.system;
  arch = { aarch64-linux = "arm64"; x86_64-linux = "x64"; }.${system}
    or (throw "t3: unsupported system ${system}");

  # The desktop app's updater feed names the current release.
  version = if pinnedRelease != null then pinnedRelease.version else
    let feed = builtins.readFile (builtins.fetchurl "${release}/latest/download/latest-linux.yml");
        match = builtins.match "(.*\n)?version: ([^\n]+)\n.*" feed;
    in if match == null then throw "t3: could not read the latest version" else builtins.elemAt match 1;
  url = "${release}/download/v${version}/t3-${version}-linux-${arch}.tar.gz";

  # The service launcher only runs versions under ~/.t3/runtime/versions/<v>.
  # This points that slot at the profile's build; t3code.service runs it as ExecStartPre.
  runtimeLink = writeShellApplication {
    name = "t3-runtime-link";
    runtimeInputs = [ jq ];
    text = ''
      runtime="''${T3CODE_HOME:-$HOME/.t3}/runtime"
      versions="$runtime/versions"
      state="$runtime/service-state.json"
      mkdir -p "$versions"

      for entry in "$versions"/*; do
        [ -e "$entry" ] || [ -L "$entry" ] || continue
        [ "$entry" = "$versions/${version}" ] || rm -rf "$entry"
      done
      ln -sfn "$HOME/.nix-profile/libexec/t3" "$versions/${version}"

      if [ -f "$state" ]; then
        jq --arg v "${version}" '.activeVersion = $v' "$state" > "$state.tmp"
        mv "$state.tmp" "$state"
      fi
    '';
  };
in
stdenv.mkDerivation {
  pname = "t3";
  inherit version;

  src = if pinnedRelease == null then builtins.fetchurl url else fetchurl {
    inherit url;
    inherit (pinnedRelease) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib vulkan-loader ];

  # koffi ships a musl prebuild alongside the glibc one; only glibc loads here.
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-aarch64.so.1" "libc.musl-x86_64.so.1" ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec/t3 $out/bin
    cp -r . $out/libexec/t3/
    ln -s $out/libexec/t3/t3 $out/bin/t3
    ln -s ${runtimeLink}/bin/t3-runtime-link $out/bin/t3-runtime-link

    # Marker the service launcher checks before using a runtime version dir.
    echo "${version}" > $out/libexec/t3/.install-complete
    runHook postInstall
  '';

  # Single-executable app: stripping would drop the embedded payload.
  dontStrip = true;

  meta = {
    description = "T3 Code CLI and server";
    homepage = "https://github.com/pingdotgg/t3code";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" "x86_64-linux" ];
    mainProgram = "t3";
  };
}
