{
  lib,
  utils,
  ...
}:
let
  seq = {
    "r" = 0;
    "o" = 1;
    "y" = 2;
    "g" = 3;
    "b" = 4;
    "v" = 5;
  };
  distance = (
    start: end:
    if seq.${end} == seq.${start} then
      6
    else if seq.${end} > seq.${start} then
      (seq.${end} - seq.${start})
    else
      (6 - seq.${start} + seq.${end})
  );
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
  part1 =
    input:
    input
    |> lib.splitString ""
    |> lib.filter (x: x != "")
    |> (
      list: lib.imap0 (i: x: if i == 0 then seq.${x} else (distance (lib.elemAt list (i - 1)) x)) list
    )
    |> utils.list.sum;
  part2 =
    input:
    input
    |> lib.splitString ""
    |> lib.filter (x: x != "")
    |> lib.sortOn (distance "r")
    |> lib.reverseList
    |>
      lib.foldl'
        (acc: next: rec {
          lastIndex = seq.${next};
          amt =
            acc.amt
            + (
              if lastIndex == acc.lastIndex then
                6
              else if lastIndex > acc.lastIndex then
                (lastIndex - acc.lastIndex)
              else
                (6 - acc.lastIndex + lastIndex)
            );
        })
        {
          amt = 0;
          lastIndex = 0;
        }
    |> (x: x.amt);
}
