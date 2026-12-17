#!/usr/bin/env sh
# Build the Spire Z# program into a Whetstone bundle (.wsb).
# Usage: ./compile-spire.sh [--run] [--build-whetstone] [project-dir]
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
RUN_AFTER=0
BUILD_WHETSTONE=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --run) RUN_AFTER=1; shift ;;
    --build-whetstone|--release-whetstone) BUILD_WHETSTONE=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--run] [--build-whetstone] [project-dir]"
      echo "  --run               run the built bundle after compiling"
      echo "  --build-whetstone    build Whetstone from a neighboring z-nd checkout"
      exit 0 ;;
    *) PROJECT_DIR="$(CDPATH= cd -- "$1" && pwd)"; shift ;;
  esac
done

WHT="${WHETSTONE:-}"
if [ -z "$WHT" ]; then
  WHT="$(command -v whetstone 2>/dev/null || true)"
fi

if [ -z "$WHT" ] && [ "$BUILD_WHETSTONE" -eq 1 ]; then
  ZND_DIR="$SCRIPT_DIR/../z-nd"
  if [ ! -d "$ZND_DIR" ]; then
    echo "compile-spire: neighboring z-nd checkout not found at $ZND_DIR" >&2
    echo "Set WHETSTONE=/path/to/whetstone or clone z-nd beside spire-shell." >&2
    exit 127
  fi
  # Spire supports only the newest Zsharpend: bring the checkout up to date
  if [ -d "$ZND_DIR/.git" ]; then
    git -C "$ZND_DIR" pull --ff-only --quiet || echo "compile-spire: could not update $ZND_DIR; building it as it is" >&2
  fi
  (cd "$ZND_DIR" && cargo build --release -p whetstone)
  WHT="$ZND_DIR/target/release/whetstone"
fi

if [ -z "$WHT" ] || [ ! -x "$WHT" ]; then
  echo "compile-spire: Whetstone executable not found." >&2
  echo "Install/build Whetstone or set WHETSTONE=/path/to/whetstone." >&2
  echo "Optional: $0 --build-whetstone" >&2
  exit 127
fi

# Spire supports only the newest Zsharpend. An older Whetstone fails this
# check on syntax that only the newest one has (`~~~` rounding, `^` powers).
PROBE="$(mktemp -d)"
trap 'rm -rf "$PROBE"' EXIT
mkdir -p "$PROBE/src"
printf '[project]\nname = "probe"\nentry = "src/main.zxx"\nhost = "standalone"\n' > "$PROBE/probe.wtf"
printf 'fn Main() {\n    let x = ~~~(2 ^ 3 + 0.4)\n}\n' > "$PROBE/src/main.zxx"
if ! "$WHT" check "$PROBE" >/dev/null 2>&1; then
  echo "compile-spire: $WHT is too old. Spire needs the newest Zsharpend." >&2
  echo "Rebuild Whetstone from the main branch of https://github.com/trail-b1az3r/z-nd" >&2
  echo "(git pull, then cargo build --release -p whetstone), or run: $0 --build-whetstone" >&2
  exit 1
fi

"$WHT" check "$PROJECT_DIR"
"$WHT" build "$PROJECT_DIR"

BUNDLE="$PROJECT_DIR/build/spire.wsb"
if [ ! -f "$BUNDLE" ]; then
  echo "compile-spire: expected output bundle missing: $BUNDLE" >&2
  exit 1
fi

echo "Built Spire bundle: $BUNDLE"
if [ "$RUN_AFTER" -eq 1 ]; then
  exec "$WHT" run "$BUNDLE"
fi
