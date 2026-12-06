{ name, src_name, ... }:
{ self', ...}:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.opencode.nx.bundles.${name};

  exports = cfg.package.passthru.exports;

  # returns true if exports has the type attribute and it is not disabled
  shouldAdd = type: exports ? ${type} && !lib.elem type (exports._disabled or []);
  mkAdd = type: val: lib.mkIf (shouldAdd type) val;

in {
  options.programs.opencode.nx.bundles.${name} = {
    enable = lib.mkEnableOption "${name}";
    package = lib.mkPackageOption self'.packages src_name {};
  };

  config.programs.opencode = lib.mkIf cfg.enable {
  };
}
