#!/usr/bin/env bash
# CYTV one-click installer for macOS / Linux
# Usage: curl -fsSL https://raw.githubusercontent.com/Ws7adc/CYTV/main/install.sh | bash
set -euo pipefail

REPO="https://github.com/Ws7adc/CYTV"
ZIP="https://codeload.github.com/Ws7adc/CYTV/zip/refs/heads/main"
INSTALL_DIR="${INSTALL_DIR:-$HOME/CYTV}"
PASSWORD="${PASSWORD:-123456}"
PORT="${PORT:-8080}"

echo "  ____ ___   ____ ______"
echo " / ___/ _ \\ / ___|_   _|"
echo "| |  | | | | |     | |"
echo "| |__| |_| | |___  | |"
echo " \\____\\___/ \\____| |_|"
echo "  Local video aggregator - one-click installer"
echo

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "[CYTV] Downloading source..."
curl -fsSL "$ZIP" -o "$TMP/src.zip"
if command -v unzip >/dev/null 2>&1; then
  unzip -q "$TMP/src.zip" -d "$TMP"
else
  python3 -m zipfile -e "$TMP/src.zip" "$TMP"
fi

if [ -d "$INSTALL_DIR" ]; then
  echo "[CYTV] Updating existing install at $INSTALL_DIR"
  for f in "$TMP/CYTV-main"/*; do
    base="$(basename "$f")"
    case "$base" in start-cytv.bat|server-run.bat|sources.json|.next) continue ;; esac
    rm -rf "$INSTALL_DIR/$base"
    cp -R "$f" "$INSTALL_DIR/$base"
  done
else
  mv "$TMP/CYTV-main" "$INSTALL_DIR"
fi

if ! command -v node >/dev/null 2>&1; then
  echo "[CYTV] Node.js 18+ is required. Install it from https://nodejs.org and re-run."
  exit 1
fi
NODE_MAJOR="$(node -v | sed 's/^v//' | cut -d. -f1)"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "[CYTV] Node.js 18+ is required (found $(node -v))."
  exit 1
fi

cd "$INSTALL_DIR"
echo "[CYTV] Installing dependencies..."
npm install --no-audit --no-fund

echo "[CYTV] Building..."
PASSWORD="$PASSWORD" PORT="$PORT" npm run build

cat > "$INSTALL_DIR/start-cytv.sh" <<EOF
#!/usr/bin/env bash
cd "\$(dirname "\$0")"
export PASSWORD="$PASSWORD"
export PORT="$PORT"
echo "Starting CYTV at http://127.0.0.1:\$PORT"
exec node "node_modules/next/dist/bin/next" start -p "\$PORT"
EOF
chmod +x "$INSTALL_DIR/start-cytv.sh"

echo
echo "========== CYTV READY =========="
echo "Start   : $INSTALL_DIR/start-cytv.sh"
echo "URL     : http://127.0.0.1:$PORT"
echo "PASSWORD: $PASSWORD"
echo "Project : $REPO"
echo
echo "First use: Settings -> Source Manager -> Add API, add your own legal source."
echo "Run: $INSTALL_DIR/start-cytv.sh"
