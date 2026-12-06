{ name, module_path, ... }:
{ moduleWithSystem, ... }:

let
  src_name = "${name}-bundle";
in {
  perSystem = { pkgs, ... }: {
    packages.${src_name} = pkgs.callPackage "${module_path}/bundle-source.nix" { pkg-name = src_name; };
  };

  flake.homeModules.bundles = moduleWithSystem (let
    path = "${module_path}/home-module.nix";
  in
    if builtins.pathExists path then
      import path
    else
      import ./home-module.nix { inherit name src_name; }
  );
}
