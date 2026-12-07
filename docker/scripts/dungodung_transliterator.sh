#!/usr/bin/env bash
# transliterator.sh — clone, build and install dungodung/transliterator.
# Does NOT run the tool; installs a `transliterator` launcher at $BIN_PATH.
set -euo pipefail

REPO_URL="${TRANSLITERATOR_REPO:-https://github.com/dungodung/transliterator.git}"
BUILD_DIR="${TRANSLITERATOR_BUILD_DIR:-/tmp/transliterator-build}"
INSTALL_DIR="${TRANSLITERATOR_INSTALL_DIR:-/opt/transliterator}"
BIN_PATH="${TRANSLITERATOR_BIN:-/usr/local/bin/transliterator}"
JAR_NAME="transliterator.jar"

# ---- 1) Clone ------------------------------------------------------------
echo "==> Cloning $REPO_URL into $BUILD_DIR"
rm -rf "$BUILD_DIR"
git clone --depth 1 "$REPO_URL" "$BUILD_DIR"

# ---- 2) Build ------------------------------------------------------------
echo "==> Building (mvnw verify)"
cd "$BUILD_DIR"
./mvnw -B --no-transfer-progress verify

if [ ! -f "$BUILD_DIR/dist/$JAR_NAME" ]; then
    echo "ERROR: expected $BUILD_DIR/dist/$JAR_NAME not found" >&2
    exit 1
fi

# ---- 3) Install JAR ------------------------------------------------------
echo "==> Installing JAR into $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
install -m 0644 "$BUILD_DIR/dist/$JAR_NAME" "$INSTALL_DIR/$JAR_NAME"

# ---- 4) Install launcher -------------------------------------------------
echo "==> Creating launcher at $BIN_PATH"
cat > "$BIN_PATH" <<EOF
#!/usr/bin/env bash
exec java -jar "$INSTALL_DIR/$JAR_NAME" "\$@"
EOF
chmod +x "$BIN_PATH"

# ---- 5) Clean up build dir ----------------------------------------------
echo "==> Cleaning up $BUILD_DIR"
rm -rf "$BUILD_DIR"

echo "==> Done. 'transliterator' installed at $BIN_PATH"