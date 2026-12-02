{ lib, ... }: {
  print = msg: lib.traceValFn (v: "${msg}: ${lib.generators.toPretty { } v}");

  num = {
    abs = x: if x < 0 then -x else x;
  };

  file = rec {
    splitLines = lib.splitString "\n";
    isNotBlank = n: lib.trim n != "";
    lines = input: builtins.filter isNotBlank (splitLines input);
  };

  list = {
    sum = builtins.foldl' builtins.add 0;
    product = builtins.foldl' builtins.mul 1;
  };

  day = rec {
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
        part1Tests,
        part2Tests,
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
