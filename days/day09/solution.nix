{ lib, utils }:
let
in
{
  part1Tests.example = 290521;
  part1 =
    input:
    let
      startGrid = input |> utils.grid.mkGridFromInput;
      cost = {
        "|" = 2;
        "-" = 3;
        "F" = 5;
        "7" = 7;
        "L" = 11;
        "J" = 13;
      };
      mustComeFrom = {
        left = "-LF" |> lib.stringToCharacters;
        right = "-7J" |> lib.stringToCharacters;
        top = "|F7" |> lib.stringToCharacters;
        bottom = "|JL" |> lib.stringToCharacters;
      };
      cantComeFrom = {
        left = "#|7J" |> lib.stringToCharacters;
        right = "#|FL" |> lib.stringToCharacters;
        top = "#-JL" |> lib.stringToCharacters;
        bottom = "#-7F" |> lib.stringToCharacters;
      };
    in
    lib.genericClosure {
      startSet = [
        {
          key = [ ];
          grid = startGrid;
        }
      ];
      operator = (
        { key, grid }:
        let
          newVal =
            cell:
            let
              inherit cell;
              around = {
                top = (grid.at (cell.x - 1) (cell.y));
                bottom = (grid.at (cell.x + 1) (cell.y));
                left = (grid.at (cell.x) (cell.y - 1));
                right = (grid.at (cell.x) (cell.y + 1));
              };
              must = (dir: lib.elem (around.${dir}.val or "#") mustComeFrom.${dir});
              cant = (dir: lib.elem (around.${dir}.val or "#") cantComeFrom.${dir});
              newVal =
                if (cant "top" && cant "right") || (must "bottom" && must "left") then
                  "7"
                else if (cant "top" && cant "left") || (must "bottom" && must "right") then
                  "F"
                else if (cant "bottom" && cant "right") || (must "top" && must "left") then
                  "J"
                else if (cant "bottom" && cant "left") || (must "top" && must "right") then
                  "L"
                else if (cant "top" && cant "bottom") || (must "left" && must "right") then
                  "-"
                else if (cant "left" && cant "right") || (must "top" && must "bottom") then
                  "|"
                else
                  ".";
            in
            cell
            // {
              val = newVal;
              changed = cell.val != newVal;
            };
          newCells =
            grid.cells
            |> lib.filter (cell: cell.val == ".")
            |> map newVal
            |> lib.filter (cell: cell.changed);
        in
        [
          {
            key = lib.concat key (
              newCells
              |> map (cell: [
                cell.x
                cell.y
              ])
            );
            grid = grid.setMany newCells;
          }
        ]
      );
    }
    |> lib.last
    |> (x: x.grid.cells)
    |> lib.filter (cell: cell.val != "#" && cell.val != ".")
    |> map (cell: cost.${cell.val} * (1 + cell.x + (cell.y * 1000)))
    |> utils.list.sum;

  part2Tests.example = 662985;
  part2 = input: input;
}
