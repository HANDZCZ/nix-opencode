{ self, inputs, ... }:

let
  mkHost = module: inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ({ lib, ... }: {
        imports = [
          inputs.home-manager.nixosModules.default
        ];

        nixpkgs.overlays = [ self.overlays.default ];

        # dummy config
        boot.loader.grub.enable = false;
        fileSystems."/" = {
          device = "/dev/null";
          fsType = "btrfs";
        };

        services.xserver.xkb.layout = "cz";
        console = {
          font = "Lat2-Terminus16";
          useXkbConfig = lib.mkDefault true;
        };

        users.users.nix = {
          isNormalUser = true;
          initialPassword = "nix";
          extraGroups = [ "wheel" ];
        };

        home-manager.users.nix = {
          programs.opencode.enable = true;

          home.username = "nix";
          home.homeDirectory = "/home/nix";
          home.stateVersion = lib.trivial.release;
        };

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
        };

        system.stateVersion = lib.trivial.release;
      })
      module
    ];
  };
in {
  flake.nixosConfigurations = {
    test-all = mkHost ({ lib, options, ... }: {
      home-manager.sharedModules = [
        self.homeModules.default
      ];

      home-manager.users.nix = {
        programs.opencode.nx = {
          addons = lib.pipe
            (options.home-manager.users.type.getSubOptions [])
            [
              (subOps: subOps.programs.opencode.nx.addons)
              (lib.mapAttrs (k: _: { enable = true; }))
            ];
          bundles = lib.pipe
            (options.home-manager.users.type.getSubOptions [])
            [
              (subOps: subOps.programs.opencode.nx.bundles)
              (lib.mapAttrs (k: _: { enable = true; }))
            ];
          permissions = self.nixosConfigurations.test-permissions.config.home-manager.users.nix.programs.opencode.nx.permissions;
        };
      };
    });

    test-addons = mkHost ({ lib, pkgs, ... }: {
      home-manager.sharedModules = [
        self.homeModules.addons
      ];

      home-manager.users.nix = {
        programs.opencode.nx.addons = {
          stop-slop.enable = true;
          ponytail.enable = true;
          caveman = {
            enable = true;
            package = pkgs.nix-opencode.caveman.overrideAttrs (prev:
              lib.recursiveUpdate prev {
                #passthru.exports._disabled = [ "instructions" ];
              }
            );
          };
        };
      };
    });

    test-bundles = mkHost ({ ... }: {
      home-manager.sharedModules = [
        self.homeModules.bundles
      ];

      home-manager.users.nix = {
        programs.opencode.nx.bundles = {
          mattpocock-skills = {
            enable = true;
            skills.include = [
              ".+/(handoff|wait-what)"
              ".+/setup-pre-commit"
            ];
          };
        };
      };
    });

    test-permissions = mkHost ({ ... }: {
      home-manager.sharedModules = [
        self.homeModules.permissions
      ];

      home-manager.users.nix = {
        programs.opencode.nx.permissions = {
          enable = true;
          defaultPriorities = {
            ask = 111;
            allow = 222;
            deny = 333;
          };
          rules = [
            {
              actions = [ "shell" ];
              allow = [ "ls *" "cat *" ];
              deny = [ "rm *" ];
              ask = [ "git push*" "git commit*" ];
            }
            {
              actions = [ "shell" "grep" "edit" ];
              ask = [ "*" ];
              priority = 0;
            }
          ];
        };
      };
    });
  };
}
