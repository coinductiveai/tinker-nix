# tinker-nix

A Nix flake for [Tinker](https://thinkingmachines.ai/tinker) by Thinking Machines.
It gives you the `tinker` command and the `tinker` Python library, built from
the official release on PyPI. You don't need `pip` or `uv`.

Works on x86_64 Linux, ARM Linux and Apple Silicon Macs.

## Use the command

```sh
nix run github:coinductiveai/tinker-nix -- --help
nix profile install github:coinductiveai/tinker-nix
```

Sign in with `tinker auth login`, or set `TINKER_API_KEY`.

## Use the Python library

Add the overlay, then use `tinker` like any other Python package:

```nix
{
  inputs.tinker-nix.url = "github:coinductiveai/tinker-nix";

  outputs = { nixpkgs, tinker-nix, ... }:
    let
      pkgs = import nixpkgs {
        system = "x86_64-linux";
        overlays = [ tinker-nix.overlays.default ];
      };
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [ (pkgs.python3.withPackages (ps: [ ps.tinker ])) ];
      };
    };
}
```

Tinker's extras are there too. For example, `ps.tinker.optional-dependencies.torch`
adds PyTorch.

## Updates

Every Monday a bot checks for a new Tinker release and a newer nixpkgs. If
there is one, it builds and tests the update on all three platforms. If they
all pass, it opens an issue with a link to the pull request. Merge that and
you're done.

To update by hand:

```sh
nix flake update
nix run --inputs-from . nixpkgs#nix-update -- --flake tinker
nix flake check
```

## License

The Nix code here is MIT. Tinker itself is Apache 2.0.
