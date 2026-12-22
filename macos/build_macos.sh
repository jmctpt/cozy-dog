#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MACOS_DIR="$ROOT_DIR/macos"
OUT_DIR="$ROOT_DIR/dist"
APP_NAME="Cãozinho Cozy.app"
APP_PATH="$OUT_DIR/$APP_NAME"
TMP_BUILD="$(mktemp -d)"

trap 'rm -rf "$TMP_BUILD"' EXIT

mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources"
mkdir -p "$TMP_BUILD/AppIcon.iconset" "$TMP_BUILD/module-cache"

echo "1/4 A compilar executável Swift..."
swiftc -O -target arm64-apple-macos12.0 \
  -module-cache-path "$TMP_BUILD/module-cache" \
  "$MACOS_DIR/main.swift" \
  -o "$APP_PATH/Contents/MacOS/CaozinhoCozy"

echo "2/4 A gerar ícone do cãozinho..."
swift -module-cache-path "$TMP_BUILD/module-cache" \
  "$MACOS_DIR/make_icon.swift" \
  "$ROOT_DIR/puppy-normal.png" \
  "$TMP_BUILD/icon_1024.png"

SRC="$TMP_BUILD/icon_1024.png"
SET="$TMP_BUILD/AppIcon.iconset"
sips -z 16 16     "$SRC" --out "$SET/icon_16x16.png" >/dev/null
sips -z 32 32     "$SRC" --out "$SET/icon_16x16@2x.png" >/dev/null
sips -z 32 32     "$SRC" --out "$SET/icon_32x32.png" >/dev/null
sips -z 64 64     "$SRC" --out "$SET/icon_32x32@2x.png" >/dev/null
sips -z 128 128   "$SRC" --out "$SET/icon_128x128.png" >/dev/null
sips -z 256 256   "$SRC" --out "$SET/icon_128x128@2x.png" >/dev/null
sips -z 256 256   "$SRC" --out "$SET/icon_256x256.png" >/dev/null
sips -z 512 512   "$SRC" --out "$SET/icon_256x256@2x.png" >/dev/null
sips -z 512 512   "$SRC" --out "$SET/icon_512x512.png" >/dev/null
cp "$SRC" "$SET/icon_512x512@2x.png"

python3 - "$SET" "$APP_PATH/Contents/Resources/AppIcon.icns" <<'PY'
import os, struct, sys
set_dir, out_path = sys.argv[1], sys.argv[2]
mapping = [
    (b"icp4", "icon_16x16.png"),
    (b"ic11", "icon_16x16@2x.png"),
    (b"icp5", "icon_32x32.png"),
    (b"ic12", "icon_32x32@2x.png"),
    (b"ic07", "icon_128x128.png"),
    (b"ic13", "icon_128x128@2x.png"),
    (b"ic08", "icon_256x256.png"),
    (b"ic14", "icon_256x256@2x.png"),
    (b"ic09", "icon_512x512.png"),
    (b"ic10", "icon_512x512@2x.png"),
]
chunks = []
for tag, fname in mapping:
    with open(os.path.join(set_dir, fname), "rb") as f:
        data = f.read()
    chunks.append(tag + struct.pack(">I", len(data) + 8) + data)
body = b"".join(chunks)
with open(out_path, "wb") as f:
    f.write(b"icns" + struct.pack(">I", len(body) + 8) + body)
PY

echo "3/4 A copiar Info.plist e recursos HTML..."
cp "$MACOS_DIR/Info.plist" "$APP_PATH/Contents/Info.plist"
cp "$ROOT_DIR/index.html" \
   "$ROOT_DIR/puppy-normal.png" \
   "$ROOT_DIR/puppy-happy.png" \
   "$ROOT_DIR/puppy-read.png" \
   "$ROOT_DIR/puppy-sleep.png" \
   "$APP_PATH/Contents/Resources/"

touch "$APP_PATH"
echo "4/4 Concluído: $APP_PATH"
