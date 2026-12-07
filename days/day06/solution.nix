{ lib, utils }:
let
  inherit (utils) point;
  parse = input: rec {
    connectionMap =
      input
      |> utils.file.lines
      |> lib.concatMap (
        line:
        let
          nums = utils.string.findAll "([0-9]+)" line;
          start = nums |> lib.head;
        in
        lib.tail nums
        |> lib.concatMap (end: [
          { ${start} = end; }
          { ${end} = start; }
        ])
      )
      |> lib.zipAttrsWith (_: lib.id);
    sideLength =
      connectionMap
      |> lib.attrValues
      |> lib.count (v: lib.length v < 4)
      |> (border: border / 4 + 1);
    corners = connectionMap |> lib.filterAttrs (k: v: lib.length v == 2) |> lib.attrNames;
    distanceMapFromPoints =
      fromPoints:
      lib.genericClosure {
        startSet =
          fromPoints
          |> map (x: {
            key = x;
            distance = 0;
          });
        operator =
          { key, distance }:
          connectionMap.${key}
          |> map (x: {
            key = x;
            distance = distance + 1;
          });
      }
      |> map (item: lib.nameValuePair item.key item.distance)
      |> lib.listToAttrs;
  };
  transforms = [
    # Rotate 0, 90, 180, 270
    (p: point.mk p.x p.y)
    (p: point.mk (-p.y) p.x)
    (p: point.mk (-p.x) (-p.y))
    (p: point.mk p.y (-p.x))
    # Mirror, then rotate
    (p: point.mk (-p.x) p.y)
    (p: point.mk (-p.y) (-p.x))
    (p: point.mk p.x (-p.y))
    (p: point.mk p.y p.x)
  ];
in
{
  part1Tests.example = 6;
  part1 =
    input:
    let
      info = parse input;
    in
    # Do a BFS from the corners and find the last point visited.
    info.corners
    |> info.distanceMapFromPoints
    |> lib.attrsToList
    |> utils.list.maxBy (x: x.value)
    |> (x: x.name)
    |> lib.toInt;

  part2Tests.example = "12,22";
  part2 =
    input:
    let
      info = parse input;

      # Since manhattan distance is not reliable for triangulating from any 3 points (our starting points)...
      # Find 2 adjacent corners we can use as our "anchor points" using un-shifted coords.
      corner1Dists = info.corners |> lib.take 1 |> info.distanceMapFromPoints;
      corner2 =
        corner1Dists
        |> lib.filterAttrs (k: v: v == (info.sideLength - 1) && lib.elem k info.corners)
        |> lib.attrNames
        |> lib.head;
      corner2Dists = [ corner2 ] |> info.distanceMapFromPoints;
      getUnshiftedCoord = val: rec {
        x = (corner1Dists.${val} - corner2Dists.${val} + info.sideLength - 1) / 2;
        y = corner1Dists.${val} - x;
      };

      # Set up our start and target data
      isExample = info.sideLength == 3;
      starts = [
        rec {
          val = "1";
          x = if isExample then 11 else 47;
          y = if isExample then 20 else 30;
          unshiftedCoord = getUnshiftedCoord val;
        }
        rec {
          val = "2";
          x = if isExample then 10 else 29;
          y = if isExample then 22 else 59;
          unshiftedCoord = getUnshiftedCoord val;
        }
        rec {
          val = "3";
          x = if isExample then 12 else 56;
          y = if isExample then 20 else 35;
          unshiftedCoord = getUnshiftedCoord val;
        }
      ];
      unShiftedTargetCoord = getUnshiftedCoord (if isExample then "7" else "2026");

      # Check if a rotation/mirror transform applied to the starting points
      # results in all of them matching the shifted starting values provided
      mkOffset =
        transform:
        let
          firstStart = lib.head starts;
          shift = point.add (point.sub firstStart (transform firstStart.unshiftedCoord));
        in
        {
          apply = point: transform point |> shift;
        };
      correctTransform =
        transforms
        |> map mkOffset
        |> lib.findFirst (o: starts |> lib.all (s: o.apply s.unshiftedCoord == { inherit (s) x y; })) null;
    in
    unShiftedTargetCoord |> correctTransform.apply |> point.asString;
}
