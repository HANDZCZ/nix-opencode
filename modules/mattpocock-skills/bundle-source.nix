{
  pkg-name,
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  ...
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = pkg-name;
  version = "git-${lib.sources.shortRev finalAttrs.src.rev}";
  dontBuild = true;

  src = fetchFromGitHub {
    owner = "mattpocock";
    repo = "skills";
    rev = "c31e1691f9d22911b0819d8bf8e4624fdf190a9f";
    hash = "sha256-nfoE6Ln3GUQe/+L4xl2GcPo+1ARXD05MtlVMKDvfRm8=";
  };

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -a ./skills $out/

    runHook postInstall
  '';

  passthru.exports = let
    pkg = finalAttrs.finalPackage;
  in {
    skills = "${pkg}/skills";
  };

  meta = {
    description = "Skills for Real Engineers. Straight from my .agents directory.";
    homepage = "https://github.com/mattpocock/skills";
    changelog = "https://github.com/mattpocock/skills/releases";
    license = lib.licenses.mit;
  };
})
