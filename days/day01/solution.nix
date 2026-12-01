{
  lib,
  inputFiles,
  utils,
  ...
}:
let
  solve =
    compare: input:
    input
    |> utils.file.lines
    |> builtins.groupBy lib.id
    |> builtins.mapAttrs (_: builtins.length)
    |> lib.attrsToList # Turns into name/value pair list
    |> lib.sort (a: b: compare a.value b.value)
    |> lib.take 3
    |> map (x: lib.toInt x.name)
    |> builtins.foldl' builtins.mul 1;
in
utils.day.mkDay {
  inherit inputFiles;
  part1Tests = {
    example = 186276;
  };
  part2Tests = {
    example = 193050;
  };
  part1 = solve (lib.flip builtins.lessThan);
  part2 = solve builtins.lessThan;
}
