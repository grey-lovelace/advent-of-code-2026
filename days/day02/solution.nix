{
  lib,
  utils,
  ...
}:
let
  seq = {
    r = 0;
    o = 1;
    y = 2;
    g = 3;
    b = 4;
    v = 5;
  };
  distance = start: end: lib.mod (seq.${end} - seq.${start} + 5) 6 + 1;
  solve =
    prioritizeLength: input:
    input
    |> lib.splitString ""
    |> lib.filter (x: x != "")
    |> (
      if prioritizeLength then
        (
          list:
          list
          |> lib.sortOn (distance "r")
          |> lib.reverseList
          |> (list: [ "r" ] ++ list)
        )
      else
        lib.id
    )
    |> (
      list: lib.imap0 (i: x: if i == 0 then seq.${x} else (distance (lib.elemAt list (i - 1)) x)) list
    )
    |> utils.list.sum;
in
{
  part1Tests = {
    example = 16;
  };
  part2Tests = {
    example2 = 32;
    example3 = 33;
    example4 = 55;
  };
  part1 = solve false;
  part2 = solve true;
}
