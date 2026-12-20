# tinker-nix

A Nix flake for the [Tinker](https://thinkingmachines.ai/tinker) CLI and Python SDK.
Supports Linux (x86_64 and ARM64) and macOS (Apple Silicon).

## CLI

```sh
nix run github:coinductiveai/tinker-nix -- --help
nix profile install github:coinductiveai/tinker-nix
```

Sign in with `tinker auth login`, or set `TINKER_API_KEY`.

## Python SDK

Add the overlay to use `ps.tinker` in your dev shell:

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

For PyTorch, replace `[ ps.tinker ]` with
`[ ps.tinker ] ++ ps.tinker.optional-dependencies.torch`.

## Updates

CI checks for Tinker and nixpkgs updates every Monday. To update manually:

```sh
nix flake update
nix run --inputs-from . nixpkgs#nix-update -- --flake tinker
nix flake check
```

## License

This flake is [MIT](LICENSE). Tinker is Apache 2.0.
