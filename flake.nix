{
  description = "Thinking Machines Tinker CLI and Python SDK for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      eachSystem = f: nixpkgs.lib.genAttrs systems (system: f (pkgsFor system));

      pkgsFor = system: nixpkgs.legacyPackages.${system}.extend self.overlays.default;
    in
    {
      # Adds `tinker` to every Python package set, so
      # `python3.withPackages (ps: [ ps.tinker ])` works.
      overlays.default = _final: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (pyFinal: _pyPrev: {
            tinker = pyFinal.callPackage ./package.nix { };
          })
        ];
      };

      packages = eachSystem (pkgs: {
        tinker = pkgs.python3Packages.toPythonApplication pkgs.python3Packages.tinker;
        tinker-sdk = pkgs.python3Packages.tinker;
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.tinker;
      });

      checks = eachSystem (
        pkgs:
        let
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) tinker;
          python = pkgs.python3.withPackages (ps: [ ps.tinker ]);
        in
        {
          cli = pkgs.runCommand "tinker-cli-check" { nativeBuildInputs = [ tinker ]; } ''
            tinker --help
            test "$(tinker version)" = "tinker ${tinker.version}"
            touch "$out"
          '';

          sdk = pkgs.runCommand "tinker-sdk-check" { nativeBuildInputs = [ python ]; } ''
            python - <<'EOF'
            import tinker, tinker._native
            from importlib.metadata import version
            assert version("tinker") == "${tinker.version}", version("tinker")
            assert tinker._native.__file__.endswith(".so"), tinker._native.__file__
            EOF
            touch "$out"
          '';
        }
      );

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
