#!/usr/bin/env sh
# Upgrade the system installation to the latest main branch and rebuild.
# Usage: sudo spire-upgrade [--force] [--check]
#   --check   only say whether a newer version is out
#   --force   rebuild even when the installed version is already the newest
set -eu
SPIRE_REPO="https://github.com/trail-b1az3r/spire-shell.git"
WHT_REPO="https://github.com/trail-b1az3r/z-nd.git"
BRANCH="main"
WHT_BRANCH="${SPIRE_WHETSTONE_BRANCH:-main}"
VERSION_URL="https://raw.githubusercontent.com/trail-b1az3r/spire-shell/main/VERSION"
force=0
check=0
for a in "$@"; do
 case "$a" in
  --force|-f) force=1 ;;
  --check|-c) check=1 ;;
  -h|--help) sed -n 2,5p "$0"; exit 0 ;;
  *) echo "spire-upgrade: unknown option: $a" >&2; exit 2 ;;
 esac
done
installed="$(cat /usr/local/lib/spire-shell/VERSION 2>/dev/null | tr -d '\r\n' || true)"
latest="$( (curl -fsSL --max-time 10 "$VERSION_URL" || wget -qO- -T 10 "$VERSION_URL") 2>/dev/null | head -n 1 | tr -cd '0-9.' || true)"
if [ "$check" -eq 1 ]; then
 if [ -z "$latest" ]; then echo "spire-upgrade: couldn't reach GitHub" >&2; exit 1; fi
 if [ "$latest" = "$installed" ]; then echo "Spire $installed is up to date."
 else echo "Spire $latest is out (installed: ${installed:-none})."; fi
 exit 0
fi
if [ "$(id -u)" -ne 0 ]; then
 echo "spire-upgrade: run with sudo (sudo spire-upgrade)" >&2
 exit 1
fi
if [ "$force" -eq 0 ] && [ -n "$latest" ] && [ "$latest" = "$installed" ]; then
 echo "Spire $installed is already the newest version (use --force to rebuild)."
 exit 0
fi
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
echo "Fetching Spire source..."
git clone --depth 1 --branch "$BRANCH" "$SPIRE_REPO" "$TMP/spire"
echo "Fetching Whetstone..."
git clone --depth 1 --branch "$WHT_BRANCH" "$WHT_REPO" "$TMP/z-nd"
(cd "$TMP/z-nd" && cargo build --release -p whetstone -p wpp)
export WHETSTONE="$TMP/z-nd/target/release/whetstone"
export WPP="$TMP/z-nd/target/release/wpp"
echo "Building Spire bundle..."
sh "$TMP/spire/compile-spire.sh"
version="$(cat "$TMP/spire/VERSION" 2>/dev/null || echo unknown)"
install -d /usr/local/lib/spire-shell /usr/local/bin
install -m 755 "$WHETSTONE" /usr/local/bin/whetstone
install -m 755 "$WPP" /usr/local/bin/wpp
cp -R "$TMP/spire"/. /usr/local/lib/spire-shell/
cat > /usr/local/bin/spire <<'LAUNCH'
#!/usr/bin/env sh
SPIRE_VERSION_FILE="${SPIRE_VERSION_FILE:-/usr/local/lib/spire-shell/VERSION}"; export SPIRE_VERSION_FILE
[ -x /usr/local/lib/spire-shell/build/spire.zzz ] && exec /usr/local/lib/spire-shell/build/spire.zzz "$@"
exec whetstone run /usr/local/lib/spire-shell/build/spire.wsb -- "$@"
LAUNCH
chmod 755 /usr/local/bin/spire
install -m 755 "$TMP/spire/upgrade-spire.sh" /usr/local/bin/spire-upgrade
echo "Updated Spire to $version."
