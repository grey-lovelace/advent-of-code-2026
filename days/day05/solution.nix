{ lib, utils }:
let
  inherit (utils.string) findAll first last;
  inherit (utils.list) sum;
  inherit (utils.num) toOctal;
  apply =
    button: num:
    if lib.stringLength button == 1 then
      num * 10 + lib.toInt button
    else if button == "bksp" then
      num / 10
    else if button == "oct" then
      num |> toOctal |> lib.toInt
    else if lib.hasPrefix "*" button then
      num * lib.toInt (lib.removePrefix "*" button)
    else if lib.hasPrefix "/" button then
      num / lib.toInt (lib.removePrefix "/" button)
    else if lib.hasInfix "->" button then
      num
      |> toString
      |> lib.replaceString (first button) (last button)
      |> lib.toInt
    else
      throw;
  applyAllButtons = buttons: num: buttons |> map (button: apply button num |> lib.min 9999);
  solve =
    { maxDepth }:
    input:
    let
      buttons = input |> findAll "\\[([^] ]+)]";
    in
    lib.genericClosure {
      startSet = [
        {
          key = 0;
          depth = 0;
        }
      ];
      operator =
        { key, depth }:
        if maxDepth != null && depth >= maxDepth then
          [ ]
        else
          applyAllButtons buttons key
          |> map (x: {
            key = x;
            depth = depth + 1;
          });
    }
    |> map (x: x.key)
    |> sum;
in
{
  part1Tests.example = 4268;
  part2Tests.example = 35332647;
  part1 = solve { maxDepth = 3; };
  part2 = solve { maxDepth = null; };
}
