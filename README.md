# tinker-nix

A standalone Nix flake for [Thinking Machines' Tinker CLI](https://thinkingmachines.ai/tinker).
It builds the Python package and its Rust extension from the official PyPI
source release using the pinned nixpkgs input. No `pip` or `uv` is needed.

```sh
cd ~/work/tinker-nix
nix run . -- --help
nix run . -- version
nix profile install .#tinker
```

Use `tinker auth login` to sign in before running commands that require
a Tinker account, or set `TINKER_API_KEY` in your environment.

`nix flake check` checks that the CLI starts and reports the packaged version
without credentials or API access. The package build also checks that the SDK
and its native extension import successfully.

To update the package, change `version` and the PyPI source hash in
`package.nix`, then set `cargoDeps.hash` to `lib.fakeHash` and run
`nix build` to obtain the new Cargo vendor hash. Run `nix flake check`
with the new hashes before committing.
