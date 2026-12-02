# ChatGPT Desktop (official OpenAI Linux preview build), packaged from the .deb.
# OpenAI only publishes a rolling "latest" .deb, so this always builds the newest
# release (needs --impure).
{ stdenv
, lib
, dpkg
, gnutar
, autoPatchelfHook
, alsa-lib
, at-spi2-atk
, at-spi2-core
, atk
, cairo
, cups
, dbus
, expat
, gdk-pixbuf
, glib
, gtk3
, libdrm
, libnotify
, libusb1
, libxkbcommon
, mesa
, nspr
, nss
, openssl
, pango
, systemd
, tpm2-tss
, libx11
, libxcomposite
, libxdamage
, libxext
, libxfixes
, libxrandr
, libxcb
}:

let
  system = stdenv.hostPlatform.system;
  arch = { aarch64-linux = "arm64"; x86_64-linux = "amd64"; }.${system}
    or (throw "chatgpt-desktop: unsupported system ${system}");
  src = builtins.fetchurl "https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_${arch}.deb";
in
stdenv.mkDerivation {
  pname = "chatgpt-desktop";
  version = "latest";
  inherit src;

  nativeBuildInputs = [ dpkg gnutar autoPatchelfHook ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libnotify
    libusb1
    libxkbcommon
    mesa
    nspr
    nss
    openssl
    pango
    stdenv.cc.cc.lib
    systemd
    tpm2-tss
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxcb
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x $src .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/* $out/
    runHook postInstall
  '';

  dontStrip = true;

  # Qt shims are optional dlopens (KDE file dialogs) and the serialport
  # android-arm64 prebuild is never loaded on Linux; safe to skip.
  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
    "libQt6Core.so.6"
    "libQt6Gui.so.6"
    "libQt6Widgets.so.6"
    "liblog.so"
    "libc++_shared.so"
  ];

  meta = {
    description = "ChatGPT desktop application by OpenAI";
    homepage = "https://openai.com/chatgpt/desktop/";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-linux" "x86_64-linux" ];
  };
}
