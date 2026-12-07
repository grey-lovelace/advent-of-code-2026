{ lib, utils }:
let
  isqrt =
    n:
    let
      go =
        x:
        let
          y = (x + n / x) / 2;
        in
        if y >= x then x else go y;
    in
    if n < 2 then n else go n;
  parse = input: rec {
    connectionMap =
      input
      |> utils.file.lines
      |> lib.foldl' (
        acc: line:
        let
          nums = line |> utils.string.findAll "([0-9]+)";
          start = nums |> lib.head;
          ends = nums |> lib.remove start;
          new =
            acc.${start} or [ ]
            |> (
              list:
              lib.concatLists [
                list
                ends
              ]
              |> lib.unique
            );
        in
        acc
        // {
          ${start} = new;
        }
        // (
          ends
          |> map (
            x:
            lib.nameValuePair x (
              lib.concatLists [
                acc.${x} or [ ]
                [ start ]
              ]
              |> lib.unique
            )
          )
          |> lib.listToAttrs
        )
      ) { };
    sideLength =
      connectionMap
      |> lib.attrNames
      |> lib.length
      |> isqrt;
    corners = connectionMap |> lib.filterAttrs (k: v: lib.length v == 2) |> lib.attrNames;
    distanceMap =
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
      };
  };
in
{
  part1Tests = {
    example = 6;
  };
  part2Tests = {
    # example = "12,26";
  };
  part1 =
    input:
    let
      info = parse input;
    in
    info.corners
    |> info.distanceMap
    |> lib.sort (a: b: a.distance > b.distance)
    |> lib.head
    |> (x: lib.toInt x.key);
  part2 =
    input:
    let
      info = parse input;
      isExample = info.sideLength == 3;
      target = if isExample then "7" else "2026";
      starts = [
        {
          val = "1";
          x = if isExample then 11 else 47;
          y = if isExample then 20 else 30;
        }
        {
          val = "2";
          x = if isExample then 10 else 29;
          y = if isExample then 22 else 59;
        }
        {
          val = "3";
          x = if isExample then 12 else 56;
          y = if isExample then 20 else 35;
        }
      ];
      corner1Dists =
        info.corners
        |> lib.head
        |> (x: [ x ])
        |> info.distanceMap
        |> map (item: lib.nameValuePair item.key item.distance)
        |> lib.listToAttrs;
      corner2 =
        corner1Dists
        |> lib.filterAttrs (k: v: v == (info.sideLength - 1) && lib.elem k info.corners)
        |> lib.attrNames
        |> lib.head;
      corner2Dists =
        corner2
        |> (x: [ x ])
        |> info.distanceMap
        |> map (item: lib.nameValuePair item.key item.distance)
        |> lib.listToAttrs;
      possiblePoints =
        x: y: dist:
        lib.range 0 (dist - 1)
        |> lib.concatMap (
          i:
          let
            j = dist - i;
          in
          [
            {
              x = x + i;
              y = y + j;
            }
            {
              x = x + j;
              y = y - i;
            }
            {
              x = x - i;
              y = y - j;
            }
            {
              x = x - j;
              y = y + i;
            }
          ]
        );
      transforms = [
        (p: {
          x = p.x;
          y = p.y;
        })
        (p: {
          x = -p.x;
          y = p.y;
        })
        (p: {
          x = p.x;
          y = -p.y;
        })
        (p: {
          x = -p.x;
          y = -p.y;
        })
        (p: {
          x = p.y;
          y = p.x;
        })
        (p: {
          x = -p.y;
          y = p.x;
        })
        (p: {
          x = p.y;
          y = -p.x;
        })
        (p: {
          x = -p.y;
          y = -p.x;
        })
      ];
      startsEnhanced =
        starts
        |> map (
          start:
          start
          // {
            unshiftedCoord = getUnshiftedCoord start.val;
          }
        );
      tryTransform =
        t:
        let
          first = lib.head startsEnhanced;
          moved = t first.unshiftedCoord;
          shift = {
            x = first.x - moved.x;
            y = first.y - moved.y;
          };
          apply =
            p:
            let
              q = t p;
            in
            {
              x = q.x + shift.x;
              y = q.y + shift.y;
            };
        in
        {
          inherit apply;
          ok = lib.all (
            s:
            apply s.unshiftedCoord == {
              x = s.x;
              y = s.y;
            }
          ) startsEnhanced;
        };
      getUnshiftedCoord =
        val:
        lib.intersectLists (possiblePoints 0 0 corner1Dists.${val}) (
          possiblePoints (info.sideLength - 1) 0 corner2Dists.${val}
        )
        |> lib.filter (p: p.x >= 0 && p.y >= 0)
        |> lib.filter (p: p.x <= (info.sideLength - 1) && p.y <= (info.sideLength - 1))
        |> lib.head;

      winner = transforms |> map tryTransform |> lib.findFirst (r: r.ok) null;
      unShiftedTargetCoord = getUnshiftedCoord target;
    in
    unShiftedTargetCoord |> winner.apply |> (point: "${toString point.x},${toString point.y}");
}
