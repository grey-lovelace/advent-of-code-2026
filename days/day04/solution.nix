{ lib, utils }:
let
  inherit (utils.list) chunksOf transpose sum;
  # Characters are compatible when all their letters are the same, ignoring "?".
  charsAreCompatible =
    chars:
    chars
    |> lib.remove "?"
    |> lib.unique
    |> lib.length
    |> (len: len <= 1);

  # A size works when the chunks of that size agree at every position.
  # Lining the chunks up as rows makes each position a column.
  chunksAgree =
    chars: size:
    chars
    |> chunksOf size
    |> transpose
    |> lib.all charsAreCompatible;

  # Returns the smallest chunk size where every chunk agrees.
  findBarcodeInstructionLength =
    instr:
    let
      chars = instr |> lib.stringToCharacters;
      len = lib.length chars;
    in
    lib.range 1 len |> lib.findFirst (chunksAgree chars) len # len is default result if no matches
  ;
in
{
  part1Tests.example = 16;
  part2Tests.example2 = 16;
  part1 =
    input:
    input
    |> utils.file.lines
    |> map findBarcodeInstructionLength
    |> sum;
  part2 = input: input |> lib.replaceString "\n" "" |> findBarcodeInstructionLength;
}
