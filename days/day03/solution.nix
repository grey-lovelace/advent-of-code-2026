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
        );
      inRange =
        min: max: val:
        val >= min && val < max;
      getCell = (
        x: y:
        if inRange 0 (lib.length grid) x then
          let
            row = lib.elemAt grid x;
          in
          if inRange 0 (lib.length row) y then lib.elemAt row y else null
        else
          null
      );
      getBox = (
        x: y:
        let
          cell = getCell x y;
        in
        if cell != null && cell.val == "#" then cell else null
      );
      boxes = grid |> lib.flatten |> lib.filter (cell: cell.val == "#");
    in
    boxes
    |> lib.foldl' (
      acc: cell:
      let
        point2Candidates = lib.filter (p2: p2.x >= cell.x && p2.y > cell.y) boxes;
        potentialPaths =
          point2Candidates
          |> map (p2: rec {
            p1 = cell;
            inherit p2;
            xDif = p2.x - p1.x;
            yDif = p2.y - p1.y;
            p3 = getBox (p2.x + yDif) (p2.y - xDif);
            p4 = getBox (p1.x + yDif) (p1.y - xDif);
          });
      in
      lib.concatLists [
        acc
        potentialPaths
      ]
    ) [ ]
    |> lib.count (sq: sq.p3 != null && sq.p4 != null);
}
