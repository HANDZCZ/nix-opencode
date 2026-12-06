{ config, lib, ... }:

let
  cfg = config.programs.opencode.nx.permissions;

  expandResources = { action, resources, effect, priority }:
    lib.map (resource: { inherit action resource effect priority; }) resources;

  expandActions = { actions, resources, effect, priority }:
    lib.map (action: expandResources { inherit action resources effect priority; }) actions;

  expandPermission = { actions, priority, ... }@args: let
    mkExpand = effect:
      expandActions {
        inherit actions effect;
        resources = args.${effect};
        priority = if priority != null then priority
          else cfg.defaultPriorities.${effect};
      };
    in [
      (mkExpand "allow")
      (mkExpand "ask")
      (mkExpand "deny")
    ];

  permissions = lib.pipe cfg.rules [
    (lib.map expandPermission)
    lib.flatten
    (lib.sortOn (p: p.priority))
  ];
in {
  options.programs.opencode.nx.permissions = {
    enable = lib.mkEnableOption "opencode permission rules";

    defaultPriorities = lib.mkOption {
      type = lib.types.submodule {
        options = {
          ask = lib.mkOption {
            type = lib.types.int;
            default = 1000;
            description = "Default priority for ask rules.";
          };
          allow = lib.mkOption {
            type = lib.types.int;
            default = 2000;
            description = "Default priority for allow rules.";
          };
          deny = lib.mkOption {
            type = lib.types.int;
            default = 3000;
            description = "Default priority for deny rules.";
          };
        };
      };
      default = {};
      description = ''
        Default priorities for each effec.
        Only applies when rules don't set priority.

        Higher values = higher priority
      '';
    };

    rules = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          actions = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Actions this rule applies to.";
          };
          allow = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Patterns that are allowed without prompting.";
          };
          ask = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Patterns that require user confirmation.";
          };
          deny = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [];
            description = "Patterns that are always blocked.";
          };
          priority = lib.mkOption {
            type = lib.types.nullOr lib.types.int;
            description = ''
              Higher values = higher priority

              When null (the default) is used, default priorities are set based on the effect.
            '';
          };
        };
      });
      default = [];
      description = "Permission rules for opencode.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.opencode.settings.permissions = lib.mkForce permissions;
  };
}
