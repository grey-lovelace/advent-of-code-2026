# Sample solution from Day 01 of 2025 to help get acquainted
{
  lib,
  inputFiles,
  utils,
  ...
}:
let
in
utils.day.mkDay {
  inherit inputFiles;
  part1Tests = {
    example = 0;
  };
  part2Tests = {
    example = 0;
  };
  part1 = input: input;
  part2 = input: input;
}
