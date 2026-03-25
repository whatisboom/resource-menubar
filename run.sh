#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Building..."
swift build

BINARY=".build/debug/ResourceMenubar"
APP="ResourceMenubar.app"
CONTENTS="$APP/Contents"

# Kill any existing instance
pkill -x ResourceMenubar 2>/dev/null || true
rm -rf "$APP"

# Build .app bundle structure
mkdir -p "$CONTENTS/MacOS"
cp "$BINARY" "$CONTENTS/MacOS/ResourceMenubar"
cp "ResourceMenubar/Info.plist" "$CONTENTS/Info.plist"

echo "Launching $APP..."
open "$APP"
