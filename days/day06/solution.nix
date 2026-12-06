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
        ) { }
        |> utils.print "";
      corners = connectionMap |> lib.filterAttrs (k: v: lib.length v == 2) |> lib.attrNames;
    in
    lib.genericClosure {
      startSet =
        corners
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
    |> lib.sort (a: b: a.distance > b.distance)
    |> lib.head
    |> (x: lib.toInt x.key);
  part2 =
    input:
    let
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
      # target = "7";
      # starts = [
      #   {
      #     val = "1";
      #     x = 11;
      #     y = 20;
      #   }
      #   {
      #     val = "2";
      #     x = 10;
      #     y = 22;
      #   }
      #   {
      #     val = "3";
      #     x = 12;
      #     y = 20;
      #   }
      # ];
      target = "2026";
      starts = [
        {
          val = "1";
          x = 47;
          y = 30;
        }
        {
          val = "2";
          x = 29;
          y = 59;
        }
        {
          val = "3";
          x = 56;
          y = 35;
        }
      ];
      corners = connectionMap |> lib.filterAttrs (k: v: lib.length v == 2) |> lib.attrNames;
      distanceMap =
        from:
        lib.genericClosure {
          startSet = [
            {
              key = from;
              distance = 0;
            }
          ];
          operator =
            { key, distance }:
            connectionMap.${key}
            |> map (x: {
              key = x;
              distance = distance + 1;
            });
        };
      corner1Dists =
        corners
        |> lib.head
        |> distanceMap
        |> map (item: lib.nameValuePair item.key item.distance)
        |> lib.listToAttrs;
      corner2 =
        corner1Dists
        |> lib.filterAttrs (k: v: v == (sideLength - 1) && lib.elem k corners)
        |> lib.attrNames
        |> lib.head;
      corner2Dists =
        corner2
        |> distanceMap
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
            } # x ≥ 0, y > 0
            {
              x = x + j;
              y = y - i;
            } # x > 0, y ≤ 0
            {
              x = x - i;
              y = y - j;
            } # x ≤ 0, y < 0
            {
              x = x - j;
              y = y + i;
            } # x < 0, y ≥ 0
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
          possiblePoints (sideLength - 1) 0 corner2Dists.${val}
        )
        |> lib.filter (p: p.x >= 0 && p.y >= 0)
        |> lib.filter (p: p.x <= (sideLength - 1) && p.y <= (sideLength - 1))
        |> lib.head;

      winner = transforms |> map tryTransform |> lib.findFirst (r: r.ok) null;
      unShiftedTargetCoord = getUnshiftedCoord target;
    in
    unShiftedTargetCoord |> winner.apply |> (point: "${toString point.x},${toString point.y}");
}
