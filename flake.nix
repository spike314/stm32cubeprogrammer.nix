{
  description = "STM32CubeProgrammer";

  nixConfig.allowUnfree = true;

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    stm32cubeprogrammer = pkgs.callPackage ./stm32cubeprogrammer.nix {};
  in {
    packages.${system}.default = stm32cubeprogrammer;
  };
}
