{
  lib,
  utils,
  ...
}:
let
  seq =
    "roygbv"
    |> lib.stringToCharacters
    |> lib.imap0 (i: x: lib.nameValuePair x i)
    |> lib.listToAttrs;
  distance = start: end: lib.mod (seq.${end} - seq.${start} + 5) 6 + 1;
  solve =
    prioritizeLength: input:
    input
    |> lib.stringToCharacters
    |> utils.applyIf prioritizeLength (lib.sortOn (x: -(distance "r" x)))
    |> (list: [ "r" ] ++ list)
    |> (list: lib.zipListsWith distance list (lib.tail list))
    |> utils.list.sum;
in
{
  part1Tests.example = 16;
  part2Tests = {
    example2 = 32;
    example3 = 33;
    example4 = 55;
  };
  part1 = solve false;
  part2 = solve true;
}
