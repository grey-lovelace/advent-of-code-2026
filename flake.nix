{
  description = "Advent of Code";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs =
    {
      self,
      nixpkgs,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      # Calls f once for every system that nixpkgs supports for flakes.
      # The result looks like { aarch64-darwin = ...; x86_64-linux = ...; }.
      # Used for creating our helper scripts.
      forAllSystems = f: lib.genAttrs lib.systems.flakeExposed f;

      # Find all our directories inside the `day` folder
      dayFolders = lib.filterAttrs (n: v: v == "directory") (builtins.readDir ./days);

      # Call our solution file for a particular day and pass it what it needs as base inputs
      runDay =
        day:
        import ./days/${day}/solution.nix {
          inherit lib;
          utils = import ./utils.nix { inherit lib; };
          inputFiles = lib.mapAttrs' (
            n: v: lib.nameValuePair (lib.removeSuffix ".txt" n) (builtins.readFile ./days/${day}/inputs/${n})
          ) (builtins.readDir ./days/${day}/inputs);
        };
    in
    {
      # Nest all our days inside an 'aoc' object so we can run all days at once if we want to easily
      aoc = builtins.mapAttrs (day: _: runDay day) dayFolders;

      # Create helper scripts:
      packages = forAllSystems (system: {
        watch = nixpkgs.legacyPackages.${system}.callPackage ./watch.nix { };
      });
    };
}
