# Builds the `watch` script as a package.
{
  writeShellApplication,
  watchexec,
}:
writeShellApplication {
  name = "watch";
  runtimeInputs = [ watchexec ];
  text = ''
    evalTarget="''${1:?usage: nix run .#watch -- evalTarget [nix eval options]}"
    shift
    watchexec --clear --exts nix,txt -- nix eval --json --show-trace "path:.#$evalTarget" "$@"
  '';
}
