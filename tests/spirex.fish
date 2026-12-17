# spire-history, spit and spire-colors
set -l hf (spire-history --path)
mkdir -p (dirname $hf)
printf '%s\n' 'echo one' 'ls -l' 'echo one' 'git status' 'echo two' > $hf
spire-history --tail 2
echo ---
spire-history -s echo
echo ---
spire-history -u -N
echo ---
spire-history -p git
echo ---
spire-history -r '^e.*o$'
echo ---
spire-history -R --head 2
echo ---
spire-history -d 2
spire-history
echo ---
spire-history --dedupe
spire-history
echo ---
spire-history -j --tail 1
echo --- spit
set -l d /tmp/spire-spit-test
mkdir -p $d
spit -s $d
contains $d $PATH; and echo added
spit -l | string match -q $d; and echo listed
spit -r $d
contains $d $PATH; or echo removed
spit -U $d
cat ~/.config/spire/paths
spit -r -U $d
cat ~/.config/spire/paths | count
rmdir $d
echo --- colors
spire-colors-apply bw
echo $spire_theme
