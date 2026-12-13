#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_DST="/Applications/Editroom.app"
BACKUP_APP="$ROOT/backup/Editroom-en.app"
BUILD_DIR="$ROOT/build"
STAGE_APP="$BUILD_DIR/Editroom.app"

mkdir -p "$ROOT/backup" "$BUILD_DIR"

# 1. Back up the official English app once so resources (ffmpeg, Assets.car, AppIcon) are always preserved
if [ ! -d "$BACKUP_APP" ]; then
  if [ -d "$APP_DST" ]; then
    echo ">>> Backing up original English Editroom.app to $BACKUP_APP"
    cp -R "$APP_DST" "$BACKUP_APP"
  else
    echo "Error: $APP_DST not found and no backup exists." >&2
    exit 1
  fi
fi

# 2. Compile optimized arm64 binary with swiftc
SDK="$(xcrun --show-sdk-path)"
echo ">>> Compiling Editroom (Release -O, arm64) with SDK: $SDK"
swiftc -O -num-threads 8 -swift-version 5 \
  -target arm64-apple-macosx14.0 \
  -sdk "$SDK" \
  -parse-as-library \
  -module-name Editroom \
  -o "$BUILD_DIR/Editroom" \
  $(find Editroom -name '*.swift' | sort)

echo ">>> Compiled binary:"
ls -lh "$BUILD_DIR/Editroom"
file "$BUILD_DIR/Editroom"

# 3. Assemble .app bundle from pristine resources
echo ">>> Assembling $STAGE_APP"
rm -rf "$STAGE_APP"
cp -R "$BACKUP_APP" "$STAGE_APP"
# Remove old signature & Sparkle framework (disabled in local zh build)
rm -rf "$STAGE_APP/Contents/_CodeSignature" "$STAGE_APP/Contents/CodeResources" "$STAGE_APP/Contents/Frameworks/Sparkle.framework"
# Install compiled binary
cp "$BUILD_DIR/Editroom" "$STAGE_APP/Contents/MacOS/Editroom"
chmod +x "$STAGE_APP/Contents/MacOS/Editroom"

# 4. Install custom brand logo assets (AppIcon.icns + BrandMark.png) if present
if [ -f "$ROOT/brand/AppIcon.icns" ]; then
  echo ">>> Installing custom brand AppIcon.icns"
  cp "$ROOT/brand/AppIcon.icns" "$STAGE_APP/Contents/Resources/AppIcon.icns"
  # Remove CFBundleIconName so macOS uses our AppIcon.icns instead of Assets.car's built-in icon
  /usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || true
  /usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || \
    /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$STAGE_APP/Contents/Info.plist"
fi
if [ -f "$ROOT/brand/BrandMark.png" ]; then
  echo ">>> Installing custom BrandMark.png"
  cp "$ROOT/brand/BrandMark.png" "$STAGE_APP/Contents/Resources/BrandMark.png"
fi

# 5. Enable Simplified Chinese system menus & localized app display name ("元枢 AI 剪辑工作台")
mkdir -p "$STAGE_APP/Contents/Resources/zh-Hans.lproj" "$STAGE_APP/Contents/Resources/en.lproj"
cat > "$STAGE_APP/Contents/Resources/zh-Hans.lproj/InfoPlist.strings" <<'EOF'
"CFBundleDisplayName" = "元枢 AI 剪辑工作台";
"CFBundleName" = "元枢 AI 剪辑工作台";
EOF
cat > "$STAGE_APP/Contents/Resources/en.lproj/InfoPlist.strings" <<'EOF'
"CFBundleDisplayName" = "元枢 AI 剪辑工作台";
"CFBundleName" = "元枢 AI 剪辑工作台";
EOF

/usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName 元枢 AI 剪辑工作台" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || \
  /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string 元枢 AI 剪辑工作台" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleName 元枢 AI 剪辑工作台" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || \
  /usr/libexec/PlistBuddy -c "Add :CFBundleName string 元枢 AI 剪辑工作台" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :LSHasLocalizedDisplayName true" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || \
  /usr/libexec/PlistBuddy -c "Add :LSHasLocalizedDisplayName bool true" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleDevelopmentRegion zh_CN" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Delete :CFBundleLocalizations" "$STAGE_APP/Contents/Info.plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations array" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations:0 string zh_CN" "$STAGE_APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations:1 string en" "$STAGE_APP/Contents/Info.plist"

# 6. Re-sign cleanly (ad-hoc)
echo ">>> Ad-hoc signing $STAGE_APP"
codesign --force --deep --sign - "$STAGE_APP"
codesign --verify --deep --strict "$STAGE_APP"

# 7. Install to /Applications/Editroom.app (quit running instance first if any)
if pgrep -x Editroom >/dev/null 2>&1; then
  echo ">>> Quitting running Editroom..."
  osascript -e 'tell application "Editroom" to quit' || true
  sleep 1
fi
rm -rf "$APP_DST"
cp -R "$STAGE_APP" "$APP_DST"
xattr -dr com.apple.quarantine "$APP_DST" 2>/dev/null || true
touch "$APP_DST"

echo ">>> Installed Chinese Editroom.app to $APP_DST"
ls -ld "$APP_DST"
