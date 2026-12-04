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
    owner = "hardikpandya";
    repo = "stop-slop";
    rev = "8da1f030185bdfe8471220585162991eaeb970e9";
    hash = "sha256-JMqlCRVEAfwG1TLMDpnamznkBfkmX6e2XyETTTH/TSE=";
  };

  installPhase = ''
    runHook preInstall

    install -Dm 644 ./SKILL.md -t $out/
    cp -a ./references $out/

    runHook postInstall
  '';

  passthru.exports = {
    skills = finalAttrs.finalPackage.outPath;
  };

  meta = {
    description = "A skill file for removing AI tells from prose";
    homepage = "https://github.com/hardikpandya/stop-slop";
    changelog = "https://github.com/hardikpandya/stop-slop";
    license = lib.licenses.mit;
  };
})
