{ lib, utils }:
let
  charsAreCompatible = a: b: a == b || a == "?" || b == "?";
  windowsAreCompatible =
    w1: w2:
    # Get the shorter of the lists
    lib.range 0 (lib.min ((lib.length w1) - 1) ((lib.length w2) - 1))
    # Check that every index of the shorter list is compatible with the corresponding index on the other list.
    |> lib.all (i: charsAreCompatible (lib.elemAt w1 i) (lib.elemAt w2 i));
  allWindowsMatch =
    # For every window, check that it is compatible with all windows after it.
    windows:
    windows
    |> utils.list.indexesAsRange
    |> lib.all (
      i:
      let
        thisWindow = lib.elemAt windows i;
        followingWindows = lib.sublist (i + 1) 100 windows;
      in
      followingWindows |> lib.all (windowsAreCompatible thisWindow)
    );
  findBarcodeInstructionLength =
    instr:
    let
      chars = instr |> lib.stringToCharacters;
    in
    # Grow window sizes until we find one compatible across the entire barcode
    lib.range 1 (lib.length chars)
    |> lib.findFirst (size: chars |> utils.list.window size |> allWindowsMatch) 1;
in
{
  part1Tests.example = 16;
  part2Tests.example2 = 16;
  part1 =
    input:
    input
    |> utils.file.lines
    |> map findBarcodeInstructionLength
    |> utils.list.sum;
  part2 = input: input |> lib.replaceString "\n" "" |> findBarcodeInstructionLength;
}
