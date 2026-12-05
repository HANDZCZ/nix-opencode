{ name, ... }:
{ self', ...}:
{ config, lib, ... }:

let
  cfg = config.programs.opencode.nx.addons.${name};

  exports = cfg.package.passthru.exports;

  # turn path to a directory with md files to attribute set
  # name is the name of the file without .md suffix and value is the contents of the file
  readFilesToAttrs = dir: lib.pipe dir [
    (lib.readDir)
    (lib.mapAttrs' (fileName: _: let
      name = fileName |> lib.splitString "." |> lib.head;
    in
      lib.nameValuePair name (
        lib.readFile "${dir}/${fileName}"
      )
    ))
  ];

  # returns true if exports has the type attribute and it is not disabled
  shouldAdd = type: exports ? ${type} && !lib.elem type (exports._disabled or []);

  mkAdd = type: lib.mkIf (shouldAdd type) exports.${type};
  mkAddReadFtoA = type: lib.mkIf (shouldAdd type) (readFilesToAttrs exports.${type});
in {
  options.programs.opencode.nx.addons.${name} = {
    enable = lib.mkEnableOption "${name}";
    package = lib.mkPackageOption self'.packages name {};
  };

  config.programs.opencode = lib.mkIf cfg.enable {
    skills.${name} = mkAdd "skills";
    settings = {
      plugins = mkAdd "plugins";
      instructions = mkAdd "instructions";
    };
    commands = mkAddReadFtoA "commands";
    agents = mkAddReadFtoA "agents";
  };
}
