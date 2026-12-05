{
  pkg-name,
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  ...
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = pkg-name;
  version = "5.1.0";
  dontBuild = true;

  src = fetchFromGitHub {
    owner = "JuliusBrussee";
    repo = "caveman";
    rev = "v${finalAttrs.version}";
    hash = "sha256-T985t1rbKbHstrs1xBmtq82B/BQuDJfwtVyd2DZpQDA=";
  };

  patches = [
    ./fix-agent-definitions.patch
  ];

  installPhase = ''
    runHook preInstall

    install -Dm 644 ./src/plugins/opencode/{*.js,*.json} -t $out/plugin/
    install -Dm 644 ./src/hooks/caveman-config.js $out/plugin/caveman-config.cjs
    install -Dm 644 ./src/hooks/caveman-parse.js $out/plugin/caveman-parse.cjs

    cp -a ./src/plugins/opencode/commands $out/

    install -Dm 644 ./agents/*.md -t $out/agents/

    mkdir $out/skills
    cp -a ./skills/{caveman,ultracave,megacave,caveman-commit,caveman-review,caveman-help,caveman-stats,caveman-compress,cavecrew} $out/skills/

    install -Dm 644 ./src/rules/caveman-activate.md -t $out/instructions

    runHook postInstall
  '';

  passthru.exports = let
    pkg = finalAttrs.finalPackage;
  in {
    plugins = [ "${pkg}/plugin" ];
    commands = "${pkg}/commands";
    agents = "${pkg}/agents";
    skills = "${pkg}/skills";
    instructions = [ "${pkg}/instructions/*.md" ];
  };

  meta = {
    description = "A skill file for removing AI tells from prose";
    homepage = "https://github.com/JuliusBrussee/caveman";
    changelog = "https://github.com/JuliusBrussee/caveman/releases";
    license = lib.licenses.asl20;
  };
})
