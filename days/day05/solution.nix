{ lib, utils }:
let
  apply =
    button: num:
    if lib.length button == 1 then
      (num * 10) + lib.toInt (lib.head button)
    else if (lib.head button) == "*" then
      num * lib.toInt (lib.elemAt button 1)
    else if (lib.head button) == "/" then
      num / lib.toInt (lib.elemAt button 1)
    else if (toString button) == "b k s p" then
      num / 10
    else if (toString button) == "o c t" then
      num |> utils.num.toOctal |> lib.toInt
    else
      num
      |> toString
      |> lib.replaceString (lib.head button) (lib.last button)
      |> lib.toInt;
  applyAllButtons = buttons: num: buttons |> map (button: apply button num |> lib.min 9999);
  solve =
    { maxDepth }:
    input:
    let
      buttons = input |> utils.string.findAll "\\[([^] ]+)]" |> map lib.stringToCharacters;
    in
    lib.genericClosure {
      startSet = [
        {
          key = 0;
          depth = 0;
        }
      ];
      operator = (
        { key, depth }:
        if maxDepth != null && depth >= maxDepth then
          [ ]
        else
          applyAllButtons buttons key
          |> map (x: {
            key = x;
            depth = depth + 1;
          })
      );
    }
    |> map (x: x.key)
    |> utils.list.sum;
in
{
  part1Tests.example = 4268;
  part2Tests.example = 35332647;
  part1 = solve { maxDepth = 3; };
  part2 = solve { maxDepth = null; };
}
