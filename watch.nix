# Builds the `watch` script as a package.
{
  writeShellApplication,
  watchexec,
}:
writeShellApplication {
  name = "watch";
  runtimeInputs = [ watchexec ];
  text = ''
    day="''${1:?usage: nix run .#watch -- dayNN [nix eval options]}"
    shift
    watchexec --clear --exts nix,txt -- nix eval "path:.#aoc.$day" "$@"
  '';
}
