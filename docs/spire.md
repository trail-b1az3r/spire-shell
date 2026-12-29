# Spire manual

Spire is a fish-style shell written in Zsharpend. It reads fish, bash and
zsh syntax, loads your fish config, and adds a few tools of its own.

## Starting Spire

| Command | What it does |
|---|---|
| `spire` | interactive shell |
| `spire FILE [ARGS]` | run a fish, bash or zsh script |
| `spire -c 'CMD'` | run a command and exit |
| `spire -c` | open all four config files in `$EDITOR` |
| `spire -c lua` / `jsonl` / `fish` / `zxx` | open one config file |
| `spire -CC [PRESET]` | pick a color preset (see Colors) |
| `spire -D` | this manual, in `$PAGER` (or `less`) |
| `spire -h` | short help |
| `spire -v` | version |
| `spire -P` | private mode: no history is read or written |
| `spire -l` | login shell |
| `spire -N` / `-n` | no config / parse only |
| `spire -C CMD` / `--init-command=CMD` | run CMD before the first prompt |
| `spire --import-fish` | copy `~/.config/fish/config.fish` into Spire's config |

`spire` is `build/spire.zzz`, a native executable that wpp builds from the
source (`./compile-spire.sh`). It carries Spire's compiled program and the
Zsharpend engine, so it needs no Whetstone and starts without recompiling.

`spire -c` with nothing after it edits the config. With a command after it,
it runs the command, as in fish and bash.

## Config

Spire reads `~/.config/fish/config.fish` first, like fish does. Then it
reads its own config from `~/.config/spire/`, in this order:

1. `config.lua` (Lua 5.5, or the newest `lua` found on `PATH`)
2. `config.jsonl` (one JSON object per line)
3. `config.fish` (fish syntax)
4. `config.zxx` (Zsharpend, compiled once and cached in `~/.cache/spire`)

Each file is optional. Later files win when two set the same thing.

### Lua

```lua
spire.set("fish_greeting", "")
spire.env("EDITOR", "nvim")
spire.alias("ll", "ls -lh")
spire.abbr("gs", "git status")
spire.path("~/.local/bin")
spire.theme("trans")
spire.run("echo hello from fish code")
spire.source("~/.config/spire/extra.fish")
```

`spire.setx` is `set` with `-x` (exported).

### JSONL

```json
{"set": "fish_greeting", "value": ""}
{"env": "EDITOR", "value": "nvim"}
{"alias": "ll", "command": "ls -lh"}
{"abbr": "gs", "expansion": "git status"}
{"path": "~/.local/bin"}
{"theme": "pride"}
{"run": "echo hi"}
{"source": "~/.config/spire/extra.fish"}
```

Lines starting with `//` or `#` are comments.

### Zsharpend

```zxx
fn Config() {
    set("fish_greeting", [""])
    env("EDITOR", "nvim")
    alias("ll", "ls -lh")
    path("~/.local/bin")
    theme("bw")
}
```

## spit: the path table

`spit` shows `$PATH` as a table, with where each entry came from and
whether the directory exists.

| Command | What it does |
|---|---|
| `spit` | the table |
| `spit -U DIR` | add DIR for you (`~/.config/spire/paths`) |
| `spit -g DIR` | add DIR for everyone (`/etc/spire/paths`, uses sudo) |
| `spit add_from_fish` | add the directories fish puts in `$PATH` (`config.fish`, `conf.d`, `fish_user_paths`) for you; `-s` for this session, `-g` for everyone |
| `spit -r [-U\|-g] DIR` | remove DIR |
| `spit -s DIR` | add DIR for this session only |
| `spit -a` | add at the end of `$PATH` instead of the front |
| `spit -l` | plain list, one per line |
| `spit -j` | JSON lines |
| `spit -c` | only the missing and repeated entries |

Adding never replaces what is in `$PATH`. `spit DIR:DIR` adds each one, and
`export PATH=/dir:$PATH`, `PATH=/dir:$PATH` and `set PATH "/dir:$PATH"` keep
one entry per directory. A login shell adds `/etc/profile`'s directories to
the ones it was started with.

## Suggestions and completion

The grey text after the cursor comes from the history first. When nothing
there fits, it is what fish would complete: a command, a subcommand, an option
or a file, so a command needn't have run before. Right or End takes it; Enter
runs only what you typed. `set -U fish_autosuggestion_enabled 0` turns it off.

With fish installed, Tab and the suggestions use fish's completions, without
running your `config.fish`. Without it, Spire uses its own list of subcommands for
common tools (git, docker, systemctl, apt, cargo, npm and more), the options in
`CMD --help` on Tab, and `complete` rules.

## spire-history

| Command | What it does |
|---|---|
| `spire-history` | the whole history |
| `spire-history --tail N` / `-n N` | last N entries |
| `spire-history --head N` | first N entries |
| `spire-history -f` | follow: print new entries as they arrive (Ctrl-C stops) |
| `spire-history TEXT` / `-s TEXT` | entries containing TEXT |
| `spire-history -p TEXT` | entries starting with TEXT |
| `spire-history -r REGEX` | entries matching REGEX |
| `spire-history -R` | newest first |
| `spire-history -N` | no entry numbers |
| `spire-history -u` | drop repeats |
| `spire-history -j` | JSON lines |
| `spire-history -d N\|TEXT` | delete entry N, or entries equal to TEXT |
| `spire-history --dedupe` | remove repeats from the file |
| `spire-history --clear` | empty the history |
| `spire-history --stats` | entry count and most used commands |
| `spire-history --path` | where the history file is |

## disnews: news for your distro

`disnews` shows the newest posts from your distro's official news feed. It
reads `/etc/os-release` to find the distro, and it notices Omarchy (its
`~/.local/share/omarchy` folder) and BlackArch (the `[blackarch]` repo in
`/etc/pacman.conf`), which keep Arch's ID. Distros built on another one also
get their parents' news: Frontline Linux shows EndeavourOS's and Arch's,
EndeavourOS, Omarchy, BlackArch, CachyOS and Garuda show Arch's, Linux Mint
shows Ubuntu's and Kali shows Debian's.

Supported: Frontline Linux, Arch, EndeavourOS, Omarchy, BlackArch, CachyOS, Garuda, Manjaro,
Debian, Ubuntu, Linux Mint, Kali, NixOS, Gentoo, Fedora and openSUSE.

```
disnews              # the newest 10 items
disnews -n 25        # more
disnews -d gentoo    # another distro's news
disnews -o 2         # open item 2 in your browser (xdg-open)
disnews --only       # leave out the parent distros
disnews -r           # fetch again now
disnews -l           # the supported distros
```

Feeds are fetched with curl (or wget) and kept for an hour in
`~/.cache/spire/disnews`. When the network is down, the last copy is shown.

## Updating and going back

| Command | What it does |
| --- | --- |
| `spire-update` | install the newest Spire from the main branch |
| `spire-update --check` | only look for a newer version |
| `spire-update -l` | list the versions `-D` can install (0.1.10 and newer) |
| `spire-update -lc [VER]` | list the versions, newest first, with what changed in each (or just VER) |
| `spire-update -D 0.1.12` | build and install Spire 0.1.12 |
| `spire-update --warning SHUT_UP` | stop the update notices at startup (capitals only; kept in `spire_update_warning`) |
| `spire-update --warning ON` | bring the update notices back (`--warning` alone says which is set) |

`spire update ...` runs the same thing from another shell. `-D` downloads
`tools/spire-downgrade.sh`, which fetches the tagged release, builds the
Zsharpend that was current when it came out, builds Spire with it and swaps
it into place (`~/.local/lib/spire-shell` for a per-user install, with sudo
for `/usr/local`). Versions before 0.2.0 have no native executable, so
`build/spire.zzz` becomes a small launcher for the bundle; a login shell that
points at it keeps working. For the AUR package it rebuilds `spire-shell-git`
at that version with `makepkg -si`; add it to `IgnorePkg` to stay there.

## Colors

`spire -CC` with no preset shows a picker. `spire -CC NAME` (or
`spire-colors NAME`) applies one and saves it as a universal variable.

| Preset | Colors |
|---|---|
| `fish` | fish's defaults |
| `config` | whatever your fish or Spire config sets |
| `trans` | transgender flag |
| `trans-fem` | transfeminine flag |
| `trans-masc` | transmasculine flag |
| `trans-ace` | trans and asexual flags together |
| `pride` | 2020 progress pride flag |
| `bw` | black and white |

## fish features

Spire supports fish's builtins, including `set -U` universal variables
(shared with fish's `fish_variables`), events (`--on-event`,
`--on-variable`, `--on-signal`, `--on-job-exit`), `funced`, `funcsave`,
`vared`, `dirh`/`prevd`/`nextd`, `pushd`/`popd`, `fg`/`bg`/`wait`/`disown`,
`ulimit`, `umask`, `realpath`, `fish_opt`, `fish_clipboard_copy`/`paste`
and `status` subcommands.

## zsh support

Files ending in `.zsh` (and `.zshrc`), or starting with a zsh shebang, run
in zsh mode. Functions remember the mode they were written in, so a zsh
plugin's functions keep working at the fish prompt.

- **Parameter flags:** `${(U)x}` `(L)` `(C)` `(j:,:)` `(s:,:)` `(f)` `(F)`
  `(z)` `(k)` `(v)` `(o)` `(O)` `(n)` `(i)` `(u)` `(q)` `(Q)` `(t)` `(P)`
  `(%)` `(#)` `(@)`, and nesting like `${(j:,:)${(s: :)x}}`.
- **Modifiers:** `${f:t}` `:h` `:r` `:e` `:u` `:l` `:a` `:A` `:q`, chained
  (`${f:t:r}`), and bare `$f:t`.
- **Parameters:** `${+var}` and `$+var`, `$#arr`, arrays counted from 1
  (`$arr[1]`, `${arr[2,3]}`), subscript flags `${arr[(i)pat]}` `(I)` `(r)` `(R)`
  `(e)`, `$path` tied to `$PATH`, `$fpath`, `typeset -U`, and the special arrays
  `$functions` `$commands` `$aliases` `$widgets` `$options` `$builtins`.
- **Globs:** `**/*.txt`, qualifiers `*(.)` `*(/)` `*(@)` `*(*)` `*(N)` `*(om)`
  `*([1])`, `(#q...)` inside `[[ ]]`, POSIX classes like `[[:alpha:]]`, and
  alternation `*.(txt|md)`. A pattern ending in `/` keeps the slash.
- **Syntax:** `for x (a b c) cmd`, `for x (a b) { ... }`, `foreach x (a b) ... end`,
  `repeat N cmd`, `repeat N do ... done`, `{ cmd }` without a `;`, `function f { }`,
  `f(){ ... }`, `if cond { } elif cond { } else { }`, `for a b in ...` and
  `for 1 2 3`, the `;|` case terminator, comments inside multi-line arrays, and
  `$0` set to the file being sourced.
- **Builtins:** `setopt`/`unsetopt`, `emulate`, `autoload -Uz` (from `$fpath`),
  `print` (`-n -r -l -N -P -u2`), `whence`/`where`, `zstyle`, `bindkey`, `zle -N`,
  `add-zsh-hook`, `is-at-least`, `unfunction`, `zstyle -m`, `noglob`, `rehash`, `zmodload`, `compinit`,
  `compdef`, `alias -g` and `alias -s`.
- **Hooks:** `precmd`, `preexec`, `chpwd` and `zshexit` functions, and their
  `*_functions` arrays.

### zsh plugins

Set `spire_zsh_plugins` in your config to load plugins at startup:

```fish
set -U spire_zsh_plugins zsh-autosuggestions git
```

Spire looks for each name in `~/.zsh/plugins/NAME`, `~/.config/zsh/plugins/NAME`,
`~/.local/share/zsh/plugins/NAME`, `/usr/share/zsh/plugins/NAME`,
`$ZSH_CUSTOM/plugins/NAME` and `$ZSH/plugins/NAME` (oh-my-zsh, default
`~/.oh-my-zsh`), and sources `NAME.plugin.zsh`, `NAME.zsh`, `init.zsh` or
`NAME.zsh-theme`. A full path works too.

`spire-zsh-plugin` lists them; `spire-zsh-plugin NAME` loads one now.

### spire-zsh-plug

A plugin manager that works like yay. `spire-zsh-plug TEXT` searches GitHub
and your oh-my-zsh and system plugin folders, lists the matches with the best
one numbered 1 at the bottom, and asks which to install (`1 2 3`, `1-3`, `^4`).
GitHub plugins are cloned into `~/.local/share/zsh/plugins`, added to the
universal `spire_zsh_plugins` list and loaded at once.

| Command | Does |
| --- | --- |
| `spire-zsh-plug TEXT` | search, pick by number, install |
| `spire-zsh-plug -Ss TEXT` | search only |
| `spire-zsh-plug -S NAME...` | install `owner/repo`, or an oh-my-zsh plugin by name |
| `spire-zsh-plug -R NAME...` | remove from the list and delete its clone |
| `spire-zsh-plug -Q` | list installed plugins |
| `spire-zsh-plug -Syu` | update every cloned plugin (also with no arguments) |

Plugins that draw on zsh's line editor internals (`$BUFFER`, `region_highlight`)
load without errors, but those parts don't change Spire's editor.
