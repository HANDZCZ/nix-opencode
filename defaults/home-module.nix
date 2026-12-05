{ name, ... }:
{ self', ...}:
{ config, lib, ... }:

let
  cfg = config.programs.opencode.nx.addons.${name};

  exports = cfg.package.passthru.exports;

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
in {
  options.programs.opencode.nx.addons.${name} = {
    enable = lib.mkEnableOption "${name}";
    package = lib.mkPackageOption self'.packages name {};
  };

  config.programs.opencode = lib.mkIf cfg.enable {
    skills.${name} = lib.mkIf (exports ? "skills") exports.skills;
    settings = {
      plugins = lib.mkIf (exports ? "plugins") exports.plugins;
      instructions = lib.mkIf (exports ? "instructions") exports.instructions;
    };
    commands = lib.mkIf (exports ? "commands") (readFilesToAttrs exports.commands);
    agents = lib.mkIf (exports ? "agents") (readFilesToAttrs exports.agents);
  };
}
