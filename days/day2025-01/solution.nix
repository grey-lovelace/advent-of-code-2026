# Sample solution from Day 01 of 2025 to help get acquainted
{
  lib,
  inputFiles,
  utils,
  ...
}:
let
  size = 100;
  solve =
    countPasses: input:
    input
    |> utils.file.lines
    |> map (line: {
      dir = builtins.substring 0 1 line;
      amt = lib.toInt (builtins.substring 1 100 line);
    })
    |> map (inst: if inst.dir == "R" then inst.amt else -inst.amt)
    |>
      builtins.foldl'
        (
          acc: changeAmt:
          let
            raw = acc.current + changeAmt;
            newVal = lib.mod (lib.mod raw size + size) size;
            countZero = if newVal == 0 then 1 else 0;
            passes =
              (raw / (size * 1.0))
              |> builtins.floor
              |> utils.num.abs
              |> (x: if newVal == 0 then x - 1 else x)
              |> (x: if acc.current == 0 && changeAmt < 0 then x - 1 else x)
              |> lib.max 0;
          in
          {
            current = newVal;
            zeros = acc.zeros + countZero + (if countPasses then passes else 0);
          }
        )
        {
          current = 50;
          zeros = 0;
        }
    |> (x: x.zeros);
in
utils.day.mkDay {
  inherit inputFiles;
  part1Tests = {
    example = 3;
  };
  part2Tests = {
    example = 6;
  };
  part1 = solve false;
  part2 = solve true;
}
