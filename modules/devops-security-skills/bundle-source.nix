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
    owner = "bagelhole";
    repo = "devops-security-agent-skills";
    rev = "0365f57a079b1332f95cf26e31dd2d5332a8399f";
    hash = "sha256-Ax/UQUlSoUO+hhNtPUfOVSylzmHcm9O2yum5YVM7S7w=";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/skills
    cp -a ./{compliance,devops,infrastructure,security} $out/skills/

    runHook postInstall
  '';

  passthru.exports = let
    pkg = finalAttrs.finalPackage;
  in {
    skills = "${pkg}/skills";
  };

  meta = {
    description = "Agent-ready DevOps, security, infrastructure, and compliance knowledge base.";
    homepage = "https://github.com/BagelHole/DevOps-Security-Agent-Skills";
    changelog = "https://github.com/BagelHole/DevOps-Security-Agent-Skills/releases";
    license = lib.licenses.mit;
  };
})
