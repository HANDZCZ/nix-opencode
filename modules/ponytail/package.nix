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
    owner = "DietrichGebert";
    repo = "ponytail";
    rev = "ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10";
    hash = "sha256-5m6JW3U6EMYUg4YVLh7nRRTWGY3shrFQ0wK0bediVFc=";
  };

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -a ./{.opencode,hooks,skills} $out/

    runHook postInstall
  '';

  passthru.exports = let
    pkg = finalAttrs.finalPackage;
  in {
    # plugin adds commands and skills itself
    _disabled = [ "commands" "skills" ];
    plugins = [ "${pkg}/.opencode/plugins" ];
    commands = "${pkg}/.opencode/command";
    skills = "${pkg}/skills";
  };

  meta = {
    description = "Makes your AI agent think like the laziest senior dev in the room.";
    homepage = "https://github.com/DietrichGebert/ponytail";
    changelog = "https://github.com/DietrichGebert/ponytail/releases";
    license = lib.licenses.mit;
  };
})
