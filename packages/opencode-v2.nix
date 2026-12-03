{ lib, stdenv, fetchurl, autoPatchelfHook, makeWrapper, openssl, zlib }:
stdenv.mkDerivation rec {
  pname = "opencode-v2";
  version = "2.4.2";

  # Official release metadata: https://opencode.ai/update/api/latest/cli/opencode
  # Keep the versioned URL and published SHA-256 pinned, not the latest redirect.
  src = fetchurl {
    url = "https://opencode.ai/files/bin/${version}/opencode-linux-x64.tar.gz";
    hash = "sha256-RSkSKI+TTRdxvVvQ2GEbo6atw9s6wzM8N/rPNzdwumY=";
  };
  sourceRoot = ".";
  nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
  buildInputs = [ stdenv.cc.cc.lib openssl zlib ];
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 opencode "$out/bin/opencode"
    wrapProgram "$out/bin/opencode" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ stdenv.cc.cc.lib openssl zlib ]}
    runHook postInstall
  '';
  meta = {
    description = "Pinned OpenCode V2 runtime for Zora";
    homepage = "https://opencode.ai/v2/docs/";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "opencode";
  };
}
