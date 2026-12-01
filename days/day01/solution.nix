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
    |> builtins.foldl' (
      acc: num: acc // { "${num}" = if acc ? "${num}" then (acc."${num}" + 1) else 1; }
    ) { }
    |> lib.attrsets.attrsToList # Turns into name/value pair list
    |> lib.lists.sort (a: b: compare a.value b.value)
    |> lib.lists.take 3
    |> map (x: x.name)
    |> map lib.toInt
    |> builtins.foldl' (acc: num: acc * num) 1;
in
utils.day.mkDay {
  inherit inputFiles;
  part1Tests = {
    example = 186276;
  };
  part2Tests = {
    example = 193050;
  };
  part1 = solve (a: b: a > b);
  part2 = solve (a: b: a < b);
}
