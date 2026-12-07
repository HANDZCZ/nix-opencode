{
  pkg-name,
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  ...
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = pkg-name;
  version = "1.12.2";
  dontBuild = true;

  src = fetchFromGitHub {
    owner = "yuseferi";
    repo = "opencode-litellm";
    rev = "v${finalAttrs.version}";
    hash = "sha256-fqXPjLWbwtVxorglIqa3mWmWczs1m8SqyuMgn2g81mU=";
  };

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -a ./src/* $out/

    runHook postInstall
  '';

  passthru.exports = let
    pkg = finalAttrs.finalPackage;
  in {
    plugins = [ pkg.outPath ];
  };

  meta = {
    description = "OpenCode plugin for LiteLLM proxy support with auto-detection and dynamic model discovery";
    homepage = "https://github.com/yuseferi/opencode-litellm";
    changelog = "https://github.com/yuseferi/opencode-litellm/releases";
    license = lib.licenses.mit;
  };
})
