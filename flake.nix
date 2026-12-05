{
  description = "Typetastic — a playful Elm typing adventure";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    flake-parts.url = "github:hercules-ci/flake-parts";
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = {
    self,
    flake-parts,
    ...
  } @ inputs:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [
        ./flake/nixosModules/typetastic.nix
        ./perSystem/devShells.nix
        ./perSystem/packages.nix
        ./perSystem/formatter.nix
        inputs.treefmt-nix.flakeModule
      ];
      systems = ["x86_64-linux"];
    };
}
