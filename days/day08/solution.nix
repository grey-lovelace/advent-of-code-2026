{ lib, utils }:
let
in
{
  part1Tests = {
    example = "dceacbed";
  };
  part2Tests = {
    example = "edebcaac";
  };
  part1 =
    input:
    let
      parsed =
        input
        |> utils.file.lines
        |> map (line: line |> lib.split " " |> lib.last)
        |> (lines: {
          seed = lib.elemAt lines 0 |> lib.stringToCharacters;
          start = lib.elemAt lines 1 |> lib.toInt;
          len = lib.elemAt lines 2 |> lib.toInt;
        });
    in
    lib.genericClosure {
      startSet = [
        {
          key = parsed.seed;
          n = 1;
        }
      ];
      operator = (
        {
          key,
          n,
        }:
        let
          add = key |> lib.sublist 0 n |> lib.reverseList;
        in
        if lib.length key > (parsed.start + parsed.len) then
          [
            { inherit key n; }
          ]
        else
          [
            {
              key = lib.concat (lib.drop 1 key) add;
              n = n + 1;
            }
          ]
          |> utils.print ""
      );
    }
    |> lib.last
    |> (last: last.key |> lib.sublist (parsed.start - last.n) parsed.len)
    |> lib.concatStringsSep "";
  part2 =
    input:
    let
      parsed =
        input
        |> utils.file.lines
        |> map (line: line |> lib.split " " |> lib.last)
        |> (lines: {
          seed = lib.elemAt lines 0 |> lib.stringToCharacters;
          start = lib.elemAt lines 1 |> lib.toInt |> (x: x + 300000);
          # start = lib.elemAt lines 1 |> lib.toInt |> (x: x + 100000000000000);
          len = lib.elemAt lines 2 |> lib.toInt;
        });
    in
    lib.genericClosure {
      startSet = [
        {
          key = parsed.seed;
          n = 1;
        }
      ];
      operator = (
        {
          key,
          n,
        }:
        let
          add =
            key
            |> (
              k:
              if lib.hasInfix (toString parsed.seed) (toString key) then
                lib.info "${toString n} - ${toString (lib.length key)}" key
              else
                key
            )
            |> lib.sublist 0 n
            |> lib.reverseList;
        in
        if lib.length key > (parsed.start + parsed.len) then
          [
            { inherit key n; }
          ]
        else
          [
            {
              key = lib.concat (lib.drop 1 key) add;
              n = n + 1;
            }
          ]
      );
    }
    |> lib.last
    |> (
      last:
      last.key |> lib.info "LAST ${toString last.n}" |> lib.sublist (parsed.start - last.n) parsed.len
    )
    |> lib.concatStringsSep "";
}
