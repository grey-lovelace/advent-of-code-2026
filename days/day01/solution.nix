{
  lib,
  inputFiles,
  utils,
  ...
}:
let
  solve =
    takeFunc: input:
    input
    |> utils.file.lines
    |> lib.groupBy lib.id
    |> lib.mapAttrs (_: lib.length)
    |> lib.attrsToList # Turns into name/value pair list
    |> lib.sortOn (x: x.value)
    |> takeFunc 3
    |> map (x: x.name)
    |> map lib.toInt
    |> utils.list.product;
in
utils.day.mkDay {
  inherit inputFiles;
  part1Tests.example = 186276;
  part2Tests.example = 193050;
  part1 = solve lib.takeEnd;
  part2 = solve lib.take;
}
