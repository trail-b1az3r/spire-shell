# $PATH: adding a directory never replaces the rest of it
mkdir -p ~/a ~/b ~/c ~/d ~/.config/fish/conf.d
set -gx PATH /usr/bin /bin
echo "$PATH"
export PATH=/m:$PATH
echo (count $PATH) $PATH
sh -c 'echo $PATH'
export PATH="$PATH:/n"
echo (count $PATH) $PATH
PATH=/o:$PATH
echo (count $PATH) $PATH
set PATH "/p:$PATH"
echo (count $PATH) "$PATH[1..2]"
PATH=/q:$PATH true
echo (count $PATH)
set PATH /usr/bin /bin
fish_add_path ~/a
echo (count $PATH)
# spit
set PATH /usr/bin /bin
spit ~/a:~/b
spit -l | string replace ~ HOME
spit "$HOME/c:$PATH"
spit -l | string replace ~ HOME
function local_path; set -l PATH /only; spit ~/d; end
local_path
spit -l | string replace ~ HOME
sh -c 'command -v ls >/dev/null && echo still-works'
# spit add_from_fish
set PATH /usr/bin /bin
echo 'set -gx PATH ~/a $PATH ~/missing' > ~/.config/fish/config.fish
echo 'fish_add_path -g ~/b' > ~/.config/fish/conf.d/x.fish
spit add_from_fish > ~/out
cat ~/out
spit -l | string replace ~ HOME | sort
spit add_from_fish > ~/out
tail -n 1 ~/out
string replace ~ HOME < ~/.config/spire/paths | sort
rm -r ~/.config/fish ~/.config/spire/paths ~/out ~/a ~/b ~/c ~/d
