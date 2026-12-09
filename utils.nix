{ lib, ... }: rec {
  print = msg: lib.traceValFn (v: "${msg}: ${lib.generators.toPretty { } v}");

  applyIf = cond: f: if cond then f else lib.id;

  num = {
    abs = x: if x < 0 then -x else x;
    inRange =
      min: max: val:
      val >= min && val < max;
    toOctal =
      n:
      let
        loop =
          m: acc:
          if m == 0 then
            (if acc == "" then "0" else acc)
          else
            loop (m / 8) ("${toString (lib.trivial.mod m 8)}" + acc);
      in
      loop n "";
  };

  string = rec {
    findAll = regex: str: lib.split regex str |> lib.filter lib.isList |> map lib.head;
    charAt =
      index: str:
      let
        i = if index < 0 then lib.stringLength str + index else index;
      in
      lib.substring i 1 str;
    first = charAt 0;
    last = charAt (-1);
  };

  file = rec {
    splitLines = lib.splitString "\n";
    isNotBlank = n: lib.trim n != "";
    lines = input: lib.filter isNotBlank (splitLines input);
  };

  list = {
    sum = lib.foldl' lib.add 0;
    product = lib.foldl' lib.mul 1;
    # Splits a list into consecutive non-overlapping chunks of `size` elements. The last chunk can be shorter.
    chunksOf =
      size: list:
      let
        len = lib.length list;
        numChunks = (len + size - 1) / size; # Ceiling division
      in
      lib.genList (i: lib.sublist (i * size) size list) numChunks;
    indexesAsRange = list: lib.range 0 ((lib.length list) - 1);
    # Turns rows into columns. Rows can have different lengths, so a column only has entries from the rows that are long enough.
    transpose =
      rows:
      let
        width = rows |> map lib.length |> lib.foldl' lib.max 0;
        column = j: rows |> lib.filter (row: lib.length row > j) |> map (row: lib.elemAt row j);
      in
      lib.genList column width;
    maxBy =
      transform: list:
      lib.tail list |> lib.foldl' (a: b: if transform b > transform a then b else a) (lib.head list);
  };

  point = rec {
    mk = x: y: { inherit x y; };
    asString = p: "${toString p.x},${toString p.y}";
    add = a: b: mk (a.x + b.x) (a.y + b.y);
    sub = a: b: mk (a.x - b.x) (a.y - b.y);
  };

  grid = {
    mkGridFromInput =
      input:
      input
      |> file.lines
      |> map lib.stringToCharacters
      |> grid.mkGrid;
    mkGrid = raw: rec {
      inherit raw;
      cellMatrix =
        raw
        |> lib.imap0 (
          x: row:
          row
          |> lib.imap0 (
            y: val: {
              inherit x y val;
            }
          )
        );
      cells = cellMatrix |> lib.flatten;
      height = cellMatrix |> lib.length;
      width = cellMatrix |> lib.head |> lib.length;
      inBounds = x: y: num.inRange 0 height x && num.inRange 0 width y;
      at = x: y: if inBounds x y then lib.elemAt (lib.elemAt cellMatrix x) y else null;
      check =
        x: y: val:
        (at x y).val or null == val;
      mapCells = f: cellMatrix |> map (map f) |> grid.mkGrid;
      setMany =
        updates:
        let
          byKey = updates |> map (u: lib.nameValuePair (point.asString u) u.val) |> lib.listToAttrs;
        in
        mapCells (c: byKey.${point.asString c} or c.val);

      set =
        x: y: val:
        setMany [ { inherit x y val; } ];
    };
  };

  day = rec {
    # Read every input/example file for a day into an attribute set
    getInputFiles =
      dir:
      lib.mapAttrs' (
        n: _: lib.nameValuePair (lib.removeSuffix ".txt" n) (builtins.readFile (dir + "/inputs/${n}"))
      ) (builtins.readDir (dir + "/inputs"));

    mkPart =
      {
        inputFiles,
        func,
        tests,
      }:
      let
        testMapper =
          inputFile: expectedVal:
          # keys in our test object MUST start with the word "test"
          lib.nameValuePair "test-${inputFile}" {
            expr = func inputFiles.${inputFile};
            expected = expectedVal;
          };
        testCases = lib.mapAttrs' testMapper tests;
      in
      rec {
        testResults = lib.runTests testCases;
        final = if testResults == [ ] then func inputFiles.input else "Tests not passing";
      };

    mkDay =
      {
        inputFiles,
        part1,
        part2,
        part1Tests ? { },
        part2Tests ? { },
      }:
      {
        part1 = mkPart {
          inherit inputFiles;
          func = part1;
          tests = part1Tests;
        };
        part2 = mkPart {
          inherit inputFiles;
          func = part2;
          tests = part2Tests;
        };
      };
  };
}
