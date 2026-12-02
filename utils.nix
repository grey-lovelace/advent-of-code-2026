{ lib, ... }: {
  print = msg: lib.traceValFn (v: "${msg}: ${lib.generators.toPretty { } v}");

  applyIf = cond: f: if cond then f else lib.id;

  num = {
    abs = x: if x < 0 then -x else x;
  };

  file = rec {
    splitLines = lib.splitString "\n";
    isNotBlank = n: lib.trim n != "";
    lines = input: lib.filter isNotBlank (splitLines input);
  };

  list = {
    sum = lib.foldl' lib.add 0;
    product = lib.foldl' lib.mul 1;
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
