{ name, src_name, ... }:
{ self', ...}:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.opencode.nx.bundles.${name};

  exports = cfg.package.passthru.exports;

  # returns true if exports has the type attribute and it is not disabled
  shouldAdd = type: exports ? ${type} && !lib.elem type (exports._disabled or []);
  mkAdd = type: val: lib.mkIf (shouldAdd type) val;

  skills = pkgs.callPackage ./skills.nix {
    pkg-name = "${name}-bundle-skills";
    source-pkg = cfg.package;
    include = cfg.skills.include;
  };
in {
  options.programs.opencode.nx.bundles.${name} = {
    enable = lib.mkEnableOption "${name}";
    package = lib.mkPackageOption self'.packages src_name {};
    skills = {
      include = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ".+" ];
        description = ''
          List of regexes matching the path to the directory containing the SKILL.md file.

          You should try to use only one regex, since each regex is call to fd.
          If you want multiple skills, you can do it like this: .+/(handoff|wait-what)
          This regex will match on the handoff and wait-what skills only.
          It will also not care how deep in the folder structure that skills folder is.
        '';
      };
      package = lib.mkOption {
        type = lib.types.package;
        default = skills;
        description = ''
          The package that will be used for adding bundle skills.

          By default it is build from skills.include regexes.
        '';
      };
    };
  };

  config.programs.opencode = lib.mkIf cfg.enable {
    skills.${name} = mkAdd "skills" cfg.skills.package.outPath;
  };
}
