warning this is ai generated

<p align="center"><img src="assets/spire-logo-256.png" alt="Spire logo" width="160"></p>

# spire

**S**yntax-**P**olyglot **I**nteractive **R**untime **E**nvironment, written in
[Zsharpend](https://github.com/trail-b1az3r/z-nd) (`.zxx`) and run by Whetstone
with the `os` script extender (the terminal, processes and files).

Spire supports only the newest Zsharpend: build Whetstone from the `main`
branch of z-nd. `compile-spire.sh` stops with a message if your Whetstone is
older than that.

The old C version of spire is kept, no longer developed, on the
[`legacy`](https://github.com/trail-b1az3r/spire-shell/tree/legacy) branch.

## Running it

You need Whetstone with the `os` extender, from the Zsharpend repository
(its `main` branch):

```sh
git clone https://github.com/trail-b1az3r/z-nd
cargo install --path z-nd/crates/whetstone      # or just: cargo build --release -p whetstone
```

Then, from this checkout:

```sh
./spire                          # interactive
./spire -c 'ls | wc -l'          # one command
./spire script.fish a b          # a script, with $argv
tests/run.sh                     # the test scripts
```

Since 0.2.0, `./spire` runs `build/spire.zzz`, a native executable that
z-nd's second compiler, wpp, builds (see below). It needs no Whetstone and
starts without recompiling. Without a `.zzz`, or when `src/` is newer than it,
`./spire` runs the source with Whetstone, which it finds as `$WHETSTONE`, on
`$PATH`, or in a `z-nd` checkout next to this one
(`../z-nd/target/release/whetstone`). `SPIRE_NO_ZZZ=1 ./spire` always runs
the source.

## Compile / build Spire itself

To compile the Spire Z# program into a Whetstone bundle (`build/spire.wsb`):

```sh
sh ./compile-spire.sh
```

Use `--run` to launch the compiled bundle after a successful build:

```sh
sh ./compile-spire.sh --run
```

If Whetstone is not installed but a neighboring `../z-nd` checkout exists, build Whetstone and compile Spire in one step:

```sh
sh ./compile-spire.sh --build-whetstone
```

You can set `WHETSTONE=/path/to/whetstone` to select a specific compiler/runtime executable.
The script checks the project, builds the bundle (`build/spire.wsb`), then runs
wpp with `spire.cps` to write `build/spire.zzz`, the executable `./spire` runs.
It finds wpp as `$WPP`, on `$PATH`, or beside Whetstone; `--build-whetstone`
builds both. `--no-wpp` skips the `.zzz`.

Spire uses maps, lambdas and the `os` plugin, which wpp's machine-code compiler
doesn't cover yet, so `spire.cps` sets `output.mode = "embed"`: the `.zzz` is a
native executable that carries Spire's compiled program and the Zsharpend
engine, and runs the program on the engine's bytecode VM. When wpp can compile
all of Spire to machine code, changing that line to `"auto"` or `"native"` is
the only step.

## What it does

- **Both syntaxes**: `if … else if … end` and `if …; then … elif … fi`; `while`/`until`, `for` (`end` or `do … done`), `switch`/`case`, `case … esac`, `function f -a x … end` and `f() { … }`, `begin … end`, `{ … }`, `cmd; and …`, `cmd; or …`, `not`/`!`, `&&`, `||`, `|`, `|&`, `&`.
- **Detached commands**: `cmd &&&&` starts `cmd` in its own session with SIGHUP ignored, so it keeps running after you close the terminal, disconnect from ssh or leave Spire, until it ends or the machine restarts. Spire prints its pid and sets `$last_pid`; its output goes to `nohup.out` in the current directory (or `~/nohup.out`). Pipelines, `&&` chains and blocks work too: they run in a fresh `spire -c`, which doesn't see this shell's functions or unexported variables.
- **Expansion**: quotes and escapes, `$var`, fish lists (`$list[1]`, `$list[-1]`, `$list[2..3]`), bash arrays (`a=(x y)`, `a+=(z)`, `${a[@]}`, `${a[1]}`, `${#a[@]}`), `${var:-default}` `:=` `:+` `:?`, `${#var}`, `${var#pat}` `##` `%` `%%`, `${var/pat/rep}` `//` `/#` `/%`, `${var:off:len}`, `${var^^}` `,,`, `${!ref}`, `$#`, `$@`, `$1`, `(cmd)` and `$(cmd)`, `$(( arithmetic ))`, `{a,b}` and `{1..5}`, `~`, `*` `?` `[…]` `**` globs.
- **Tests and arithmetic**: `[[ … ]]` with `==` globs, `=~` regexes (`BASH_REMATCH`), `<` `>`, `&&` `||` `!` and `( … )`; `(( … ))` with C operators, `++`, assignments and short-circuiting; `test` / `[`.
- **Redirection**: `>`, `>>`, `<`, `2>`, `2>>`, `&>`, `2>&1`, `>&2`, `<<<`, here-documents (`<<EOF`, `<<-EOF`, `<<'EOF'`), on commands and on blocks; `( subshells )`, process substitution `<(cmd)` / `>(cmd)`, `select`.
- **Pipelines** run all their stages at once through real pipes, builtins and functions included; a trailing builtin runs in the shell, so `… | read x` and `… | source` keep their effect.
- **Builtins**: `cd pwd echo printf set` (fish, and bash's `-e/-x/-u/-o pipefail/--`) `export unset local shift alias abbr source read type history functions status set_color ls ll la count contains string math test [ trap getopts complete commandline jobs fg return exit break continue emit fish_add_path prompt_pwd fish_vcs_prompt bind command builtin eval isatty help true false`. `trap` handles `EXIT`, `ERR` and signals; `printf` does widths, precision, `%b`, `%q`, `-v`.


## Versioned builds and system install

Versions are managed by **GitHub Actions**, not by running a local build script.

- Every successful push to `main` runs the validation build/tests, then automatically bumps the patch version in `VERSION`.
- Go to **Actions → Spire version bump → Run workflow** to manually select **major**, **minor**, or **patch**. The workflow validates/builds/tests first, then commits the chosen version bump to `main`.
- Major increments reset minor and patch to 0; minor increments reset patch to 0.
- Version-only commits are excluded from automatic push triggers, preventing bump loops.

Local build/install script does not modify `VERSION`:

```sh
sh ./build-spire.sh
sh ./build-spire.sh --run
sudo sh ./build-spire.sh --install
```

After system installation, update the system build using:

```sh
sudo spire-upgrade
```

### Updates

Spire looks for a new version once a day, in the background, and tells you
at startup when one is out. `spire-update` (or `spire update` from another
shell) installs it, and `spire-update --check` only looks. A system install
in /usr/local runs `sudo spire-upgrade`; the AUR package defers to yay or paru.

To go back to an older version, down to 0.1.10:

```sh
spire update -l          # the versions you can install
spire update -lc         # ...and what changed in each
spire update -D 0.1.12   # build and install 0.1.12
spire update             # back to the newest
```

`-D` builds that version with the Zsharpend (Whetstone) it was made with, so
it needs git and cargo. The AUR package is rebuilt at that version with
makepkg (`SPIRE_VERSION=0.1.12 makepkg -si` does the same by hand).

```fish
set -U spire_auto_update notify   # say when an update is out (default)
set -U spire_auto_update ask      # offer to install it at startup
set -U spire_auto_update off      # never check
```

To stop the update notices without changing that, run
`spire-update --warning SHUT_UP` (in capitals, exactly). It sticks across
restarts; `spire-update --warning ON` brings them back.
