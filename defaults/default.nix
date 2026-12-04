{ name, ... }:
{ moduleWithSystem, ... }:

let
  module_path = ../modules/${name};
in {
  perSystem = { pkgs, ... }: {
    packages.${name} = pkgs.callPackage "${module_path}/package.nix" { pkg-name = name; };
  };

  flake.homeModules.addons = moduleWithSystem (let
    path = "${module_path}/home-module.nix";
  in
    if builtins.pathExists path then
      import path
    else
      import ./home-module.nix { inherit name; }
  );
}
