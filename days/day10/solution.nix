{ lib, utils }:
let
in
{
  part1Tests = {
    example = 48384;
  };
  part2Tests = {
    example = 0;
  };
  part1 =
    input:
    let
      grids =
        input
        |> lib.splitString "\n\n"
        |> utils.print ""
        |> map utils.grid.mkGridFromInput;
      findPaths =
        grid:
        let
          robots = grid.cells |> lib.filter (cell: cell.val == "@");
        in
        lib.genericClosure {
          startSet =
            robots
            |> map (r: {
              key = [
                [
                  r.x
                  r.y
                ]
              ];
              cells = [ r ];
            });
          operator = (
            { key, cells }:
            let
              cell =
                key
                # |> utils.print "key"
                |> lib.last
                |> (coord: grid.at (lib.head coord) (lib.last coord));
              top = (grid.at (cell.x - 1) (cell.y));
              bottom = (grid.at (cell.x + 1) (cell.y));
              left = (grid.at (cell.x) (cell.y - 1));
              right = (grid.at (cell.x) (cell.y + 1));
              possible =
                [
                  top
                  bottom
                  left
                  right
                ]
                |> lib.filter (
                  neighbor:
                  cell.val != "S" && (neighbor.val or "#") != "#" && lib.elem [ neighbor.x neighbor.y ] key == false
                );
            in
            possible
            |> map (p: {
              key = key ++ [
                [
                  p.x
                  p.y
                ]
              ];
              cells = cells ++ [ p ];
            })
            # |> utils.print ""
          );
        };
    in
    grids
    |> map findPaths
    |> map (lib.filter (path: path.cells |> lib.last |> (cell: cell.val == "S")))
    |> map (paths: paths |> map (path: path.cells |> (p: (lib.length p) - 1)) |> utils.list.sum)
    # |> utils.print ""
    # |> map (p: (lib.length p) - 1)
    |> utils.print ""
    |> utils.list.product;
  part2 = input: input;
}
