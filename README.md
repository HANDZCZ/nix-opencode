
# More power to OpenCode with nix

Nix packaging for [OpenCode](https://opencode.ai) extensions: skills, plugins,
instructions, commands, agents, and permission rules. Use it as a Home Manager
module and enable only the pieces you want.

Everything is exposed under `programs.opencode.nx`, so it extends the upstream
`programs.opencode` module without colliding with its options.

## What you get

- **Addons** - a packaged upstream project, wired into OpenCode
- **Bundles** - a large skill collection, filtered down to the skills you want
- **Permissions** - a small rule DSL that expands to OpenCode permission rules

The flake also exposes the underlying packages so you can use them without Home Manager.

This flake is targeting the current NixOS stable branch!

## Quick start

Add the flake as an input:

```nix
nix-opencode = {
  url = "github:HANDZCZ/nix-opencode";
  inputs = {
    nixpkgs.follows = "nixpkgs";
    home-manager.follows = "home-manager";
    flake-parts.follows = "flake-parts"; # this one is not needed
  };
};
```

Import the combined module and configure to your liking:

```nix
{ inputs, pkgs, lib, ... }: {
  imports = [ inputs.nix-opencode.homeModules.default ];

  programs.opencode.nx = {
    addons = {
      caveman.enable = true;
      ponytail.enable = true;
      stop-slop.enable = true;
    };

    bundles = {
      devops-security-skills.enable = true;
      mattpocock-skills = {
        enable = true;
        skills.include = [ ".+/(handoff|wait-what)" ];
      };
    };

    permissions = {
      enable = true;
      rules = [
        {
          actions = [ "shell" ];
          allow = [ "ls *" "cat *" ];
          deny = [ "rm *" ];
          ask = [ "git push*" "git commit*" ];
        }
      ];
    };
  };
}
```

If you prefer, import only the category you need:
`homeModules.addons`, `homeModules.bundles`, or `homeModules.permissions`

You can also add an overlay that add all packages from this flake under `nix-opencode`.
So you can access the packages like this `pkgs.nix-opencode.caveman`.

```nix
nixpkgs.overlays = [
  inputs.nix-opencode.overlays.default
];
```

## Addons

Enable one with:

```nix
programs.opencode.nx.addons.caveman.enable = true;
```

Each addon has a `package` option. Override it to disable part's of that addon or re-enable them:

```nix
programs.opencode.nx.addons.caveman.package =
  pkgs.nix-opencode.caveman.overrideAttrs (prev:
    # lib.recursiveUpdate is necessary, otherwise you will override the default package config
    lib.recursiveUpdate prev {
      # disable adding caveman instructions to the opencode config
      passthru.exports._disabled = [ "instructions" ];
    }
  );
```

An addon package exports its OpenCode components through `passthru.exports`.
The default Home Manager module maps them like this:

| Export | Destination |
| --- | --- |
| `skills` (directory) | `programs.opencode.skills.<addon>` |
| `plugins` (list of paths) | `programs.opencode.settings.plugins` |
| `instructions` (list of paths/globs) | `programs.opencode.settings.instructions` |
| `commands` (directory of `<name>.md`) | `programs.opencode.commands.<name>` |
| `agents` (directory of `<name>.md`) | `programs.opencode.agents.<name>` |

List a key in `_disabled` to skip it or delete the key entirely.
Likewise adding the key, that is not in `_disabled`, will cause OpenCode to get configured with it.

For example `ponytail` uses this because its plugin already registers commands and skills:

```nix
passthru.exports = {
  _disabled = [ "commands" "skills" ];
  plugins = [ "${pkg}/.opencode/plugins" ];
  commands = "${pkg}/.opencode/command";
  skills = "${pkg}/skills";
};
```

## Bundles

Bundles package the whole upstream collection, then filter skill directories with a regex:

```nix
programs.opencode.nx.bundles.mattpocock-skills = {
  enable = true;
  # only include the skills handoff and wait-what from this bundle
  skills.include = [ ".+/(handoff|wait-what)" ];
};
```

The default is `[ ".+" ]`, which includes everything.
A regex matches the full path of a directory, so one expression can select several skills.
Prefer one regex: each expression is a separate `fd` call.

Set `skills.package` to replace the filtered package with your own build.

## Permissions

Rules expand to OpenCode permission entries:

```nix
programs.opencode.nx.permissions = {
  enable = true;
  rules = [
    {
      actions = [ "shell" "grep" "edit" ];
      ask = [ "*" ];
      priority = 0;
    }
    {
      actions = [ "shell" ];
      allow = [ "ls *" "cat *" ];
      deny = [ "rm *" ];
      ask = [ "git push*" ];
    }
  ];
};
```

- `actions` - OpenCode action names, for example `shell`, `grep`, `edit`
- `allow`, `ask`, `deny` - glob patterns for that effect
- `priority` - optional; higher values are applied later and win

When a rule omits `priority`, `defaultPriorities` decides what it's priority should be based on the effect:
- `ask = 1000`
- `allow = 2000`
- `deny = 3000`

The result is then written to `programs.opencode.settings.permissions` with `lib.mkForce`.
It is using `lib.mkForce`, because other modules that you use could add rules,
that would be assembled in a seemingly random order and break your permissions.

## Repository layout

```
flake.nix                 flake-parts outputs, module auto-discovery
nixos-config.nix          NixOS test configurations
defaults/addon/           addon template and default Home Manager wiring
defaults/bundle/          bundle template, skill filtering and Home Manager wiring
modules/**                folder where each addon, bundle or a custom module lives
```

## How the flake is organized

`flake.nix` scans `modules/` and picks a template for each entry:

- `modules/<name>/default.nix` - imported directly; use for flake modules that do not fit the addon or bundle shape
- `modules/<name>/bundle-source.nix` - treated as a bundle; A package is built from `bundle-source.nix`,
  and a filtered skills package is built by the default bundle module
- anything else - treated as an addon and built from `package.nix`

Addons and bundles can provide `modules/<name>/home-module.nix` to replace the default wiring.

Directories under `modules/` are added automatically; no registration list.

## Development

### Adding an addon or bundle

1. Create the module files (`module/name/...`) with a derivation that builds the upstream files:
    - Use the `pkg-name` argument as `pname`; the flake passes the directory name
    - for addon add `modules/name/package.nix`
    - for bundle add `modules/name/bundle-source.nix`
2. Expose them through `passthru.exports` (see the export table above)
    - for bundles only skills are supported (for now)
3. That is it. `nix flake show` now lists:
    - for addon `packages.<system>.name`, and `programs.opencode.nx.addons.name` exists
    - for bundle `packages.<system>.name-bundle`, and `programs.opencode.nx.bundles.name` exists
4. Check that it actually works and does what you want

### Adding a custom module

1. Create the module file `module/name/default.nix` with whatever you need
2. Check that it actually works and does what you want

### Checking the results of your work

Evaluate the flake and its test hosts:

```sh
nix flake show
nix flake check
nix eval .#nixosConfigurations.test-all.config.system.build.toplevel.drvPath
```

The `test-all` configurations enable every addon, every bundle and uses the permission module config from `test-permissions`.
All nixos configurations should be bootable, but for final testing the `test-all` configuration should be used.

```sh
sudo nixos-rebuild build-vm --flake .#test-all && ./result/bin/run-nixos-vm
```

