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
| `spit -r [-U\|-g] DIR` | remove DIR |
| `spit -s DIR` | add DIR for this session only |
| `spit -a` | add at the end of `$PATH` instead of the front |
| `spit -l` | plain list, one per line |
| `spit -j` | JSON lines |
| `spit -c` | only the missing and repeated entries |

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

Scripts ending in `.zsh`, or starting with a zsh shebang, run in zsh mode.
Spire understands zsh parameter flags (`${(U)x}`, `${(j:,:)arr}`,
`${(s:,:)str}`, `${(f)text}`, `${(k)map}`, `${(o)arr}`, `${(u)arr}`),
modifiers (`${x:t}`, `:h`, `:r`, `:e`, `:u`, `:l`, `:a`), `${+var}`,
`repeat N`, `foreach`, `for x (a b c) { ... }`, `setopt`/`unsetopt`,
`autoload`, `typeset`, `print`, `whence`, `zstyle`, `bindkey`,
`add-zsh-hook`, the `precmd`/`preexec`/`chpwd` hooks, and zsh plugins.

### zsh plugins

Set `spire_zsh_plugins` to plugin names. Spire looks for each in
`~/.zsh/plugins/NAME/`, `$ZSH_CUSTOM/plugins/NAME/` and
`$ZSH/plugins/NAME/` (oh-my-zsh), and sources `NAME.plugin.zsh`,
`NAME.zsh` or `init.zsh`.

```fish
set -U spire_zsh_plugins zsh-autosuggestions git
```
