{ lib, utils }:
let
in
{
  part1Tests = {
    example = "10185,13797";
  };
  part2Tests = {
    # example = 0;
  };
  part1 =
    input:
    let
      parsed =
        input
        |> utils.file.lines
        |> map (
          line:
          let
            ids = utils.string.findAll "([A-Z]+)" line;
            nums = utils.string.findAll "([-]?[0-9]+)" line;
          in
          {
            val = lib.head ids;
            coord =
              if (lib.length ids == 1) then
                utils.point.mk (lib.toInt (lib.head nums)) (lib.toInt (lib.last nums))
              else
                null;
            relativeTo = if (lib.length ids == 2) then lib.last ids else null;
            relativeToPoint =
              if (lib.length ids == 2) then
                utils.point.mk (lib.toInt (lib.head nums)) (lib.toInt (lib.last nums))
              else
                null;
            betweenPoints = if (lib.length ids == 3) then lib.tail ids else null;
          }
        )
        |> map (item: lib.nameValuePair item.val item)
        |> lib.listToAttrs;
      find =
        val:
        let
          item = parsed.${val};
        in
        if item.coord != null then
          item.coord
        else if item.relativeTo != null then
          utils.point.add item.relativeToPoint (find item.relativeTo)
        else
          let
            pointA = find (lib.head item.betweenPoints) |> utils.print "A";
            pointB = find (lib.last item.betweenPoints) |> utils.print "B";
            maxX = lib.max pointA.x pointB.x;
            maxy = lib.max pointA.y pointB.y;
            x = ((lib.max pointA.x pointB.x) - (lib.min pointA.x pointB.x)) / 2 |> utils.print "offX";
            y = ((lib.max pointA.y pointB.y) - (lib.min pointA.y pointB.y)) / 2 |> utils.print "offY";
            offSet = utils.point.mk x y |> utils.print "offset";
          in
          utils.point.sub (utils.point.mk maxX maxy) offSet;
    in
    find "SHOVEL" |> utils.point.asString;
  part2 =
    input:
    let
      rank =
        item:
        if (item.coord or null) != null then
          0
        else if (item.relativeTo or null) != null then
          1
        else if (item.betweenPoints or null) != null then
          2
        else
          3;
      parsed =
        input
        |> utils.file.lines
        |> lib.concatMap (
          line:
          let
            ids = utils.string.findAll "([A-Z]+)" line;
            nums = utils.string.findAll "([-]?[0-9]+)" line;
          in
          (
            [
              {
                val = lib.head ids;
                coord =
                  if (lib.length ids == 1) then
                    utils.point.mk (lib.toInt (lib.head nums)) (lib.toInt (lib.last nums))
                  else
                    null;
                relativeTo = if (lib.length ids == 2) then lib.last ids else null;
                relativeToPoint =
                  if (lib.length ids == 2) then
                    utils.point.mk (lib.toInt (lib.head nums)) (lib.toInt (lib.last nums))
                  else
                    null;
                betweenPoints = if (lib.length ids == 3) then lib.tail ids else null;
                inverseBetweenMidpoint = null;
                inverseBetweenAnchor = null;
                dependsOn = lib.tail ids;
              }
            ]
            ++ lib.optionals (lib.length ids == 3) (
              lib.tail ids
              |> map (x: rec {
                val = x;
                coord = null;
                relativeTo = null;
                relativeToPoint = null;
                betweenPoints = null;
                inverseBetweenMidpoint = lib.head ids;
                inverseBetweenAnchor = lib.head (lib.remove x (lib.tail ids));
                dependsOn = [
                  inverseBetweenMidpoint
                  inverseBetweenAnchor
                ];
              })
            )
          )
        );
      totalNum =
        parsed
        |> map (x: x.val)
        |> lib.uniqueStrings
        |> lib.length;
      # find =
      #   val: currentlyResolving:
      #   let
      #     item = parsed.${val} |> utils.print "finding";
      #     sorted = item |> lib.sort (a: b: rank a < rank b);
      #     resolve =
      #       entry:
      #       let
      #         pointA = find (lib.head entry.betweenPoints) (lib.concat currentlyResolving [ entry.val ]);
      #         pointB = find (lib.last entry.betweenPoints) (lib.concat currentlyResolving [ entry.val ]);
      #         pointAnchor =
      #           find (entry.inverseBetweenAnchor) (lib.concat currentlyResolving [ entry.val ]) |> utils.print "A";
      #         pointMidpoint =
      #           find (entry.inverseBetweenMidpoint) (lib.concat currentlyResolving [ entry.val ])
      #           |> utils.print "B";
      #       in
      #       if lib.elem entry.val (currentlyResolving |> utils.print "resolving") then
      #         null
      #       else if entry.coord != null then
      #         entry.coord
      #       else if entry.relativeTo != null then
      #         utils.point.add entry.relativeToPoint (
      #           find entry.relativeTo (lib.concat currentlyResolving [ entry.val ])
      #         )
      #       else if entry.betweenPoints != null && pointA != null && pointB != null then
      #         let
      #           maxX = lib.max pointA.x pointB.x;
      #           maxY = lib.max pointA.y pointB.y;
      #           x = ((lib.max pointA.x pointB.x) - (lib.min pointA.x pointB.x)) / 2 |> utils.print "offX";
      #           y = ((lib.max pointA.y pointB.y) - (lib.min pointA.y pointB.y)) / 2 |> utils.print "offY";
      #           offSet = utils.point.mk x y |> utils.print "offset";
      #         in
      #         utils.point.sub (utils.point.mk maxX maxY) offSet
      #       else if entry.inverseBetweenAnchor != null && pointAnchor != null && pointMidpoint != null then
      #         let

      #           offSet = utils.point.sub pointMidpoint pointAnchor;
      #         in
      #         utils.point.add pointMidpoint offSet
      #       else
      #         null;
      #     first = sorted |> map resolve |> lib.findFirst (x: x != null) null;
      #   in
      #   first;
      # if item.coord != null then
      #   item.coord
      # else if item.relativeTo != null then
      #   utils.point.add item.relativeToPoint (find item.relativeTo)
      # else
      #   let
      #     pointA = find (lib.head item.betweenPoints) |> utils.print "A";
      #     pointB = find (lib.last item.betweenPoints) |> utils.print "B";
      #     maxX = lib.max pointA.x pointB.x;
      #     maxY = lib.max pointA.y pointB.y;
      #     x = ((lib.max pointA.x pointB.x) - (lib.min pointA.x pointB.x)) / 2 |> utils.print "offX";
      #     y = ((lib.max pointA.y pointB.y) - (lib.min pointA.y pointB.y)) / 2 |> utils.print "offY";
      #     offSet = utils.point.mk x y |> utils.print "offset";
      #   in
      #   utils.point.sub (utils.point.mk maxX maxY) offSet;
    in
    # parsed;
    lib.genericClosure {
      startSet =
        let
          known = parsed |> lib.filter (x: x.coord != null);
        in
        [
          rec {
            knownMap = known |> map (x: lib.nameValuePair x.val x.coord) |> lib.listToAttrs;
            key = lib.attrNames knownMap;
            done = "${toString (lib.length key)}/${toString totalNum}";
          }
        ];
      operator = (
        {
          key,
          knownMap,
          done,
        }:
        let
          resolve =
            entry:
            if entry.coord != null then
              entry.coord
            else if entry.relativeTo != null then
              utils.point.add entry.relativeToPoint (knownMap.${entry.relativeTo})
            else if entry.betweenPoints != null then
              let
                pointA = knownMap.${lib.head entry.betweenPoints};
                pointB = knownMap.${lib.last entry.betweenPoints};
                maxX = lib.max pointA.x pointB.x;
                maxY = lib.max pointA.y pointB.y;
                x = ((lib.max pointA.x pointB.x) - (lib.min pointA.x pointB.x)) / 2;
                y = ((lib.max pointA.y pointB.y) - (lib.min pointA.y pointB.y)) / 2;
                offSet = utils.point.mk x y;
              in
              utils.point.sub (utils.point.mk maxX maxY) offSet
            else
              let
                pointAnchor = knownMap.${entry.inverseBetweenAnchor};
                pointMidpoint = knownMap.${entry.inverseBetweenMidpoint};
                offSet = utils.point.sub pointMidpoint pointAnchor;
              in
              utils.point.add pointMidpoint offSet;
          next =
            parsed
            |> lib.filter (x: lib.elem x.val key == false)
            |> lib.filter (x: x.dependsOn |> lib.all (dependency: lib.elem dependency key));
          nextMap = next |> map (x: lib.nameValuePair x.val (resolve x)) |> lib.listToAttrs;
          nextCount =
            nextMap
            |> lib.attrNames
            |> lib.length
            |> utils.print "nextCount";
        in
        [
          {
            knownMap = knownMap // nextMap;
            key = lib.concat key (lib.attrNames nextMap);
            done = "${toString (lib.length key + nextCount)}/${toString totalNum}" |> utils.print "done";
          }
        ]
      );
    }
    |> map (x: x.done);
  # find "X";
}
