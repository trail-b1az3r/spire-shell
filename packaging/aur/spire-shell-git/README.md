# spire-shell-git (AUR)

The AUR package for Spire. It builds Whetstone and wpp from z-nd, then
`build/spire.zzz`, and installs it as `/usr/bin/spire` (added to
`/etc/shells`). `spire-update` hands updates to yay or paru when Spire was
installed this way.

Try it locally before publishing:

    cd packaging/aur/spire-shell-git && makepkg -si

Publish (needs an AUR account and SSH key):

    makepkg --printsrcinfo > .SRCINFO
    git clone ssh://aur@aur.archlinux.org/spire-shell-git.git aur
    cp PKGBUILD spire-shell.install .SRCINFO aur/ && cd aur
    git add -A && git commit -m "Initial import" && git push
