# fish features added in 0.1.10
# umask
set -l old (umask)
umask 027
umask
umask -S
umask u=rwx,g=rx,o=rx
umask
umask $old
# ulimit
ulimit -n | string match -qr '^([0-9]+|unlimited)$'; and echo ulimit ok
ulimit -a | count | string match -q 10; and echo ulimit -a lines ok
# realpath
mkdir -p /tmp/spire-ff-test/a/b
realpath /tmp/spire-ff-test/a/b/..
realpath -s /tmp/spire-ff-test/a/./b/../b
# directory history
cd /tmp/spire-ff-test
cd a
cd b
prevd
pwd
prevd
pwd
nextd 2
pwd
echo (count $dirprev) next: $dirnext
# pushd / popd / dirs
cd /tmp/spire-ff-test
pushd a > /dev/null
pushd b > /dev/null
dirs | string replace -a /tmp/spire-ff-test T
popd > /dev/null
pwd
popd > /dev/null
pwd
# jobs: wait, disown, bg
sleep 0.2 &
wait
echo waited $status
sleep 3 > /dev/null 2>&1 &
disown
jobs | count
# exec in a command substitution ends just that copy
echo (exec echo hi from exec)
# universal variables persist to the data file
set -U spire_ff_uv one two
string match -q '*SETUVAR spire_ff_uv:one\\x1etwo*' (cat ~/.local/share/spire/universal_variables | string join ' '); and echo saved universal
set -e -U spire_ff_uv
set -q spire_ff_uv; or echo erased universal
# long options to set
set --global --export SPIRE_FF_X 1
env | string match -q 'SPIRE_FF_X=1'; and echo exported
set --unexport SPIRE_FF_X
env | string match -q 'SPIRE_FF_X=*'; or echo unexported
# fish_user_paths go in front of PATH
set -g fish_user_paths /opt/spire-ff
string split : $PATH | head -n1
# function options
set greeting_word hello
function show_inherit -V greeting_word
    echo inherited $greeting_word
end
set greeting_word later
show_inherit
function noshadow -S
    set -l from_child yes
end
function outer
    noshadow
    echo child set: $from_child
end
outer
function whoami_fn
    status current-function
end
whoami_fn
# functions NAME prints the source; funcsave writes it
function saved_fn -d "a saved function"
    echo saved!
end
functions saved_fn
funcsave saved_fn | string replace $HOME '~'
cat ~/.config/fish/functions/saved_fn.fish
# fish_command_not_found
function fish_command_not_found
    echo no such thing: $argv
end
spire_ff_nonexistent_cmd a b
functions -e fish_command_not_found
# helpers
fish_status_to_signal 130 1
fish_opt -s h -l help
fish_opt -s n -l name -r
fish_opt -l only --long-only
prompt_hostname | string match -qr '^[^.]+$'; and echo hostname ok
echo $fish_pid | string match -qr '^[0-9]+$'; and echo pid ok
test $SHLVL -ge 1; and echo shlvl ok
# block holds events until block -e
function on_ping --on-event ping
    echo got ping
end
block -g
emit ping
echo blocked
block -e
rm -rf /tmp/spire-ff-test
