{
  description = "Thinking Machines Tinker CLI for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      forSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      packages = forSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tinker = pkgs.python3Packages.callPackage ./package.nix { };
        in
        {
          inherit tinker;
          default = tinker;
        }
      );
    in
    {
      inherit packages;

      checks = forSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (packages.${system}) tinker;
        in
        {
          cli = pkgs.runCommand "tinker-cli-check" { nativeBuildInputs = [ tinker ]; } ''
            tinker --help
            test "$(tinker version)" = "tinker ${tinker.version}"
            touch "$out"
          '';
        }
      );

      formatter = forSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
