{
  description = "Agent skills flake";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs = { flake-parts, ... } @ inputs: flake-parts.lib.mkFlake { inherit inputs; } ({ lib, ... }: {
    imports =
      builtins.readDir ./modules
      |> lib.mapAttrsToList (name: _: ./modules/${name});

    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  });
}
