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
in {
  options.programs.opencode.nx.addons.${name} = {
    enable = lib.mkEnableOption "${name}";
    package = lib.mkPackageOption self'.packages name {};
  };

  config.programs.opencode = lib.mkIf cfg.enable {
    skills.${name} = lib.mkIf (shouldAdd "skills") exports.skills;
    settings = {
      plugins = lib.mkIf (shouldAdd "plugins") exports.plugins;
      instructions = lib.mkIf (shouldAdd "instructions") exports.instructions;
    };
    commands = lib.mkIf (shouldAdd "commands") (readFilesToAttrs exports.commands);
    agents = lib.mkIf (shouldAdd "agents") (readFilesToAttrs exports.agents);
  };
}
