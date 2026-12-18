#!/usr/bin/env sh
# Install a chosen Spire version, built with the Zsharpend (Whetstone) of
# its day, so older releases build the way they did when they came out.
# `spire update -D VERSION` runs this; it also works on its own:
#
#   sh spire-downgrade.sh VERSION [LIBDIR [BINDIR]]
#
#   VERSION  0.1.10 or newer, or "latest" for the newest main branch
#   LIBDIR   where Spire lives (default ~/.local/lib/spire-shell)
#   BINDIR   where the spire launcher goes (default ~/.local/bin)
#
# For the AUR package (LIBDIR /usr/lib/spire-shell) it rebuilds
# spire-shell-git at that version with makepkg, so pacman keeps track.
set -eu
MIN=0.1.10
REPO="https://github.com/trail-b1az3r/spire-shell.git"
ZREPO="https://github.com/trail-b1az3r/z-nd.git"
AUR="https://aur.archlinux.org/cgit/aur.git/plain"

die() { echo "spire-downgrade: $*" >&2; exit "${CODE:-1}"; }
v="${1:-}"
lib="${2:-$HOME/.local/lib/spire-shell}"
bin="${3:-$HOME/.local/bin}"
v="${v#v}"
[ -n "$v" ] || { sed -n 5,11p "$0" 2>/dev/null; exit 2; }
# true when version $1 is at least $2
ver_ge() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n 1)" = "$2" ]; }
if [ "$v" != latest ]; then
  echo "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || CODE=2 die "\"$v\" isn't a version like 0.1.12"
  ver_ge "$v" "$MIN" || CODE=2 die "Spire goes back to $MIN at the oldest"
fi
for t in git cargo; do
  command -v "$t" >/dev/null 2>&1 || CODE=127 die "$t is needed to build Spire"
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

# The AUR package: rebuild it pinned to the version, so pacman owns the files.
if [ "$lib" = /usr/lib/spire-shell ]; then
  command -v makepkg >/dev/null 2>&1 || CODE=127 die "makepkg is needed to rebuild spire-shell-git"
  mkdir "$tmp/pkg"
  for f in PKGBUILD spire-shell.install; do
    (curl -fsSL --max-time 20 "$AUR/$f?h=spire-shell-git" || wget -qO- -T 20 "$AUR/$f?h=spire-shell-git") \
      > "$tmp/pkg/$f" 2>/dev/null || die "couldn't download spire-shell-git's $f from the AUR"
  done
  grep -q SPIRE_VERSION "$tmp/pkg/PKGBUILD" || die "the AUR's spire-shell-git can't build older versions yet"
  echo "Rebuilding spire-shell-git at Spire $v (pacman asks for your password)..."
  cd "$tmp/pkg"
  if [ "$v" = latest ]; then makepkg -si --cleanbuild; else SPIRE_VERSION="$v" makepkg -si --cleanbuild; fi
  [ "$v" = latest ] || echo "Your AUR helper will offer the newest spire-shell-git again; add it to IgnorePkg in /etc/pacman.conf to stay on $v."
  exit 0
fi

# build as yourself; sudo is used only to install where you can't write
parent="$(dirname "$lib")"
mkdir -p "$parent" 2>/dev/null || true
SUDO=""
if [ ! -w "$parent" ] || { [ -e "$lib" ] && [ ! -w "$lib" ]; }; then
  [ "$(id -u)" -eq 0 ] || SUDO=sudo
  command -v sudo >/dev/null 2>&1 || [ -z "$SUDO" ] || die "can't write to $parent, and sudo isn't installed"
  echo "Installing into $parent needs sudo; building first, as you."
fi

echo "Fetching Spire $v..."
if [ "$v" = latest ]; then
  git clone -q --depth 1 "$REPO" "$tmp/spire" || die "couldn't download Spire"
elif ! git clone -q --depth 1 --branch "v$v" "$REPO" "$tmp/spire" 2>/dev/null; then
  # no tag: find the commit that first set VERSION to it
  git clone -q --filter=blob:none "$REPO" "$tmp/spire" || die "couldn't download Spire"
  c=""
  for h in $(git -C "$tmp/spire" log --reverse --format=%H -- VERSION); do
    if [ "$(git -C "$tmp/spire" show "$h:VERSION" | tr -d '[:space:]')" = "$v" ]; then c="$h"; break; fi
  done
  [ -n "$c" ] || CODE=2 die "there's no Spire $v"
  git -C "$tmp/spire" checkout -q "$c"
fi
got="$(tr -d '[:space:]' < "$tmp/spire/VERSION")"
when="$(git -C "$tmp/spire" log -1 --format=%cI)"

echo "Fetching the Zsharpend that Spire $got was built with..."
git clone -q --filter=blob:none "$ZREPO" "$tmp/z-nd" || die "couldn't download z-nd"
zc="$(git -C "$tmp/z-nd" rev-list -1 --before="$when" HEAD)"
[ -n "$zc" ] || die "no Zsharpend is older than Spire $got"
git -C "$tmp/z-nd" checkout -q "$zc"
echo "Building Whetstone ($(git -C "$tmp/z-nd" rev-parse --short HEAD))..."
(cd "$tmp/z-nd" && cargo build -q --release -p whetstone) || die "Whetstone didn't build"
(cd "$tmp/z-nd" && cargo build -q --release -p wpp 2>/dev/null) || true
W="$tmp/z-nd/target/release/whetstone"
P="$tmp/z-nd/target/release/wpp"

echo "Building Spire $got..."
if [ -x "$P" ]; then
  (cd "$tmp/spire" && WHETSTONE="$W" WPP="$P" sh ./compile-spire.sh) || die "Spire $got didn't build"
else
  (cd "$tmp/spire" && WHETSTONE="$W" sh ./compile-spire.sh) || die "Spire $got didn't build"
fi
[ -f "$tmp/spire/build/spire.wsb" ] || [ -x "$tmp/spire/build/spire.zzz" ] || die "Spire $got didn't build"

# put the whole install together in $tmp, then move it into place
new="$tmp/install"
mkdir -p "$new/bin"
(cd "$tmp/spire" && tar --exclude=./.git -cf - .) | (cd "$new" && tar -xf -)
cp "$W" "$new/bin/whetstone"
[ -x "$P" ] && cp "$P" "$new/bin/wpp"
if [ ! -x "$new/build/spire.zzz" ]; then
  # versions before 0.2.0 run as a bundle; keep build/spire.zzz working
  # so a login shell or link that points at it still starts Spire
  cat > "$new/build/spire.zzz" <<LAUNCH
#!/bin/sh
SPIRE_VERSION_FILE="\${SPIRE_VERSION_FILE:-$lib/VERSION}"; export SPIRE_VERSION_FILE
exec "$lib/bin/whetstone" run "$lib/build/spire.wsb" -- "\$@"
LAUNCH
  chmod 755 "$new/build/spire.zzz"
fi
cat > "$tmp/launcher" <<LAUNCH
#!/bin/sh
SPIRE_VERSION_FILE="\${SPIRE_VERSION_FILE:-$lib/VERSION}"; export SPIRE_VERSION_FILE
exec "$lib/build/spire.zzz" "\$@"
LAUNCH
chmod 755 "$tmp/launcher" "$tmp/install"
# a running Spire keeps its old file; the swap only renames
$SUDO rm -rf "$lib.new.$$"
$SUDO cp -R "$new" "$lib.new.$$"
if [ -e "$lib" ]; then $SUDO mv "$lib" "$lib.old.$$"; fi
$SUDO mv "$lib.new.$$" "$lib"
$SUDO rm -rf "$lib.old.$$"
$SUDO mkdir -p "$bin"
$SUDO cp "$tmp/launcher" "$bin/spire.new.$$"
$SUDO mv "$bin/spire.new.$$" "$bin/spire"
echo "Installed Spire $got in $lib. Restart Spire (exec spire) to use it."
