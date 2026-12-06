{
  description = "Flake for opencode";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { flake-parts, ... } @ inputs: flake-parts.lib.mkFlake { inherit inputs; } ({ self, lib, withSystem, ... }: {
    imports = [
      inputs.home-manager.flakeModules.home-manager
      ./nixos-config.nix
    ]
      ++ lib.mapAttrsToList (name: _: let
        module_path = ./modules/${name};
        module_args = { inherit name module_path; };
      in
        if builtins.pathExists "${module_path}/default.nix" then
          import module_path
        else if builtins.pathExists "${module_path}/bundle-source.nix" then
          import ./defaults/bundle module_args
        else
          import ./defaults/addon module_args
      ) (builtins.readDir ./modules);

    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];

    flake.homeModules.default = {
      imports = lib.pipe self.homeModules [
        (lib.flip lib.removeAttrs [ "default" ])
        lib.attrValues
      ];
    };

    flake.overlays.default = final: prev:
      withSystem prev.stdenv.hostPlatform.system ({ config, ... }: {
        nix-opencode = config.packages;
      });
  });
}
