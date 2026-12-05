{ lib, utils }:
let
  inherit (utils.grid) mkGridFromInput;
  solve =
    isP2Candidate: input:
    let
      grid = input |> mkGridFromInput;
      trees = grid.cells |> lib.filter (cell: cell.val == "#");
    in
    trees
    |> lib.concatMap (
      p1:
      trees
      |> lib.filter (isP2Candidate p1)
      |> map (p2: rec {
        inherit p1 p2;
        xDif = p2.x - p1.x;
        yDif = p2.y - p1.y;
        p3Exists = grid.check (p2.x + yDif) (p2.y - xDif) "#";
        p4Exists = grid.check (p1.x + yDif) (p1.y - xDif) "#";
      })
    )
    |> lib.count (sq: sq.p3Exists && sq.p4Exists);
in
{
  part1Tests.example = 5;
  part2Tests.example2 = 6;
  part1 = solve (p1: p2: p2.x == p1.x && p2.y > p1.y);
  part2 = solve (p1: p2: p2.x >= p1.x && p2.y > p1.y);
}
