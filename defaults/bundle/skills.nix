{
  pkg-name,
  stdenvNoCC,
  lib,
  source-pkg,
  include,
  fd,
  ...
}:

let
  mkInclude = regex: ''
    fd --regex \
      --absolute-path \
      --full-path \
      --prune \
      --type dir \
      "${regex}" "${source-pkg.passthru.exports.skills}" \
      -X cp -a {} $out/
  '';
in stdenvNoCC.mkDerivation (finalAttrs: {
  pname = pkg-name;
  inherit (source-pkg) version;
  dontBuild = true;

  src = source-pkg;

  nativeBuildInputs = [ fd ];

  installPhase = ''
    runHook preInstall

    mkdir $out
    ${lib.concatMapStrings mkInclude include}

    runHook postInstall
  '';

  meta = {
    inherit (source-pkg.meta) homepage changelog license;
    description = "${source-pkg.meta.description} - included skills in bundle";
  };
})
