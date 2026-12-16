# fish builtins: string subcommands, argparse, path, list indices
string repeat -n 3 ab
string pad -w 5 x
string pad -r -w 4 -c . ab
string escape 'a b'
string escape --style=url 'a b'
string unescape --style=url 'a%20b'
string replace -r '(\w+)' '<$1>' hello
string replace -ra '\s+' _ 'a  b   c'
string match -r '(\d+)-(\d+)' 'x 12-34 y'
string match -rg '(\d+)' 'n 42'
string shorten -m 5 abcdefgh
string split -m1 = k=v=w
string split -r -m1 / a/b/c
string join0 a b | string split0
string trim -c x xxhixx
string length -q abc; and echo has-length
set l 1 2 3 4
set -e l[2]
echo $l
set l[1] one
echo $l
function f
    argparse 'v/verbose' 'n/name=' -- $argv
    or return
    echo verbose=$_flag_verbose name=$_flag_name rest=$argv
end
f -v --name=x one two
path basename /a/b/c.txt
path basename -E /a/b/c.txt
path dirname /a/b/c
path extension notes.md
path change-extension txt foo.md
path normalize a/./b/../c
