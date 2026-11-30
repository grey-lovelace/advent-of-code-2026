# Advent of Code 2026

Nix repo and framework for solving [Advent of Code 2026](https://adventofcode.com/2026).

## Setup

1. Install Nix and enable flakes. The [Determinate Systems installer](https://determinate.systems/nix-installer/) turns on flakes by default.

2. Add these lines to `~/.config/nix/nix.conf`. Create the file if it does not exist.

- Turn on experimental `|>` pipe operator. (Required)
  - `extra-experimental-features = pipe-operators`
- Hide the "Git tree has uncommitted changes" warning on every run. (Optional)
  - `warn-dirty = false`
- If your installer did not turn on flake support.
  - `extra-experimental-features = nix-command flakes pipe-operators`

3. Optional editor support for VS Code:
   - Install the Nix IDE extension (`jnoortheen.nix-ide`).
   - Install the nixd language server with `nix profile add nixpkgs#nixd`.
   - Install the nixfmt formatter with `nix profile add nixpkgs#nixfmt`.
   - Add these settings to VS Code:

   ```json
   "nix.enableLanguageServer": true,
   "nix.serverPath": "nixd",
   "nix.serverSettings": {
     "nixd": { "formatting": { "command": ["nixfmt"] } }
   },
   "[nix]": { "editor.formatOnSave": true }
   ```

   May have to quite VS Code fully for changes to take effect.

## Commands

The commands use `path:.#` instead of the usual `.#`.

A `.#` reference only sees files that git tracks, and the `input.txt` files are gitignored.
A `path:.#` reference reads the folder directly, so it sees every file.

### Running a day or part

Start with `nix eval path:.#` then finish with the level at which you want to run solutions for. It is recommended to add `--json` so you can get the result printed nicely. So you can run
- every day with just `aoc`
- a specific day with `aoc.dayXX`
- or a specific part of a day with `aoc.dayXX.partX`

Example: `nix eval path:.#aoc.day02 --json` will run both parts of day02.

### Using the watcher script

We package a watcher script directly by using nixpkgs. You can use it to execute at any level whenever a .txt or .nix file changes in the repo. (You can omit the `aoc` part of the path from above when using this script.)

Example: `nix run .#watch -- day01 --json`

### Others

| Command | What it does |
|---|---|
| `nix repl` then `:lf path:.` | Loads the flake into an interactive prompt. Use `:p aoc` to print everything and `:r` to reload. |
| `nixfmt <files>` | Formats Nix files in place. |
| `nix flake update` | Updates the packages nix references to the latest. |

## Layout

```
flake.nix                    Finds every folder in days/ and exposes it as aoc.<folder>.
utils.nix                    Shared helpers. They are grouped.
days/
  day01/
    solution.nix             The puzzle logic for one day.
    inputs/
      example.txt            The example from the puzzle text.
      input.txt              The personal puzzle input. Git ignores this file.
```

## Conventions

### Writing a solution

Each `solution.nix` file is a function. It receives `lib`, `utils`, and `inputFiles`, and it returns the result of `utils.day.mkDay`:

```nix
utils.day.mkDay {
  inherit inputFiles;
  # Zero to multiple tests per part.
  # The keys are input file names. The value is the expected answer.
  # Test results equal [] in the results when they all pass.
  part1Tests = { example = 3; };  
  part2Tests = { example = 6; };
  # A function from the input text to the answer.
  # Will only run against the real input if all configured tests pass.
  part1 = input: ...;
  part2 = input: ...;
}
```

### Puzzle inputs

Advent of Code asks people not to share their puzzle inputs.
The `.gitignore` file excludes every `days/*/inputs/input.txt` file, so the inputs are never committed.
The example files are committed, because they come from the public puzzle text.
On a new machine, download your inputs from the Advent of Code site into each day's `inputs/` folder.
