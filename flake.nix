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
      utils = import ./utils.nix { inherit lib; };
      # Calls f once for every system that nixpkgs supports for flakes.
      # The result looks like { aarch64-darwin = ...; x86_64-linux = ...; }.
      # Used for creating our helper scripts.
      forAllSystems = f: lib.genAttrs lib.systems.flakeExposed f;

      # Find all our directories inside the `day` folder
      dayFolders =
        builtins.readDir ./days
        |> lib.filterAttrs (n: v: lib.hasPrefix "day" n)
        |> lib.filterAttrs (n: v: v == "directory");

      # Call our solution file for a particular day, then build its results with mkDay
      runDay =
        day:
        utils.day.mkDay (
          {
            inputFiles = utils.day.getInputFiles ./days/${day};
          }
          // import ./days/${day}/solution.nix { inherit lib utils; }
        );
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
