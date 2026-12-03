{
  lib,
  utils,
  ...
}:
let
in
{
  part1Tests = {
    example = 5;
  };
  part2Tests = {
    example2 = 6;
  };
  part1 =
    input:
    let
      grid =
        input
        |> utils.file.lines
        |> map lib.stringToCharacters
        |> lib.imap0 (
          ix: row:
          row
          |> lib.imap0 (
            iy: cell: {
              val = cell;
              x = ix;
              y = iy;
            }
          )
        )
        |> lib.flatten
        |> lib.filter (cell: cell.val == "#");
    in
    grid
    |> lib.foldl' (
      acc: cell:
      let
        right = lib.filter (r: r.x == cell.x && r.y > cell.y) grid;
        downright =
          right |> map (r: lib.filter (dr: dr.x == (r.x + r.y - cell.y) && dr.y == r.y) grid) |> lib.flatten;
        down = downright |> map (dr: lib.filter (d: d.x == dr.x && d.y == cell.y) grid) |> lib.flatten;
      in
      acc + lib.length down
    ) 0;
  part2 =
    input:
    let
      grid =
        input
        |> utils.file.lines
        |> map lib.stringToCharacters
        |> lib.imap0 (
          ix: row:
          row
          |> lib.imap0 (
            iy: cell: {
              val = cell;
              x = ix;
              y = iy;
            }
          )
        )
        |> lib.flatten
        |> lib.filter (cell: cell.val == "#");
    in
    grid
    |> lib.foldl' (
      acc: cell:
      let
        right = lib.filter (r: r.x >= cell.x && r.y > cell.y) grid;
      in
      acc
      ++ (map (x: [
        cell
        x
      ]) right)
    ) [ ]
    |> lib.foldl' (
      acc: path:
      let
        downright = lib.filter (
          dr:
          dr.x == ((lib.elemAt path 1).x + (lib.elemAt path 1).y - (lib.elemAt path 0).y)
          && dr.y == ((lib.elemAt path 1).y - ((lib.elemAt path 1).x - (lib.elemAt path 0).x))
        ) grid;
      in
      acc ++ (map (x: path ++ [ x ]) downright)
    ) [ ]
    |> lib.foldl' (
      acc: path:
      let
        down = lib.filter (
          d:
          d.x == ((lib.elemAt path 0).x + (lib.elemAt path 1).y - (lib.elemAt path 0).y)
          && d.y == ((lib.elemAt path 0).y - ((lib.elemAt path 1).x - (lib.elemAt path 0).x))
        ) grid;
      in
      acc ++ (map (x: path ++ [ x ]) down)
    ) [ ]
    |> lib.length;
}
