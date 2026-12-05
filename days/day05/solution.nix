{ lib, utils }:
let
  apply =
    button: num:
    if lib.length button == 1 then
      lib.toInt (if num == 0 then lib.head button else "${toString num}${lib.head button}")
    else if (lib.head button) == "*" then
      num * lib.toInt (lib.elemAt button 1)
    else if (lib.head button) == "/" then
      num / lib.toInt (lib.elemAt button 1)
    else if (toString button) == "b k s p" then
      num
      |> toString
      |> lib.stringToCharacters
      |> lib.dropEnd 1
      |> lib.concatStringsSep ""
      |> (x: if x == "" then "0" else x)
      |> lib.toInt
    else if (toString button) == "o c t" then
      num |> utils.num.toOctal |> lib.toInt
    else
      num
      |> toString
      |> lib.replaceString (lib.head button) (lib.last button)
      |> lib.toInt;
  applyAllButtons = buttons: num: buttons |> map (button: apply button num |> lib.min 9999);
  findAllIterations = buttons: nums: nums |> lib.concatMap (applyAllButtons buttons) |> lib.unique;
  solve =
    stopLoop: input:
    let
      buttons = input |> utils.string.findAll "\\[([^] ]+)]" |> map lib.stringToCharacters;
      loop =
        nums: count:
        let
          newNums = nums |> findAllIterations buttons;
        in
        if stopLoop count nums newNums then nums else loop newNums (count + 1);
    in
    loop [ 0 ] 0 |> utils.list.sum;
in
{
  part1Tests.example = 4268;
  part2Tests.example = 35332647;
  part1 = solve (
    count: _: _:
    count == 3
  );
  part2 = solve (
    _: nums: newNums:
    nums == newNums
  );
}
