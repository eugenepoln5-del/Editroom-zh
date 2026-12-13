#!/usr/bin/env bash
set -euo pipefail

REPO="eugenepoln5-del/Editroom-zh"
ASSET="Editroom-1.3.6-zh-arm64.zip"
URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
APP_DST="/Applications/Editroom.app"

echo "=================================================="
echo "  Editroom 中文定制版 · 一键安装程序 (macOS arm64)"
echo "=================================================="

# 1. Architecture check
ARCH="$(uname -m)"
if [ "$ARCH" != "arm64" ]; then
  echo "❌ 当前版本仅支持 Apple Silicon (M1/M2/M3/M4) Mac，检测到架构: $ARCH" >&2
  exit 1
fi

# 2. Download latest release zip
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo ">>> 正在从 GitHub Releases 下载安装包..."
curl -fL --progress-bar "$URL" -o "$TMP_DIR/$ASSET"

# 3. Extract
echo ">>> 正在解压 Editroom.app..."
ditto -x -k "$TMP_DIR/$ASSET" "$TMP_DIR/extract"
SRC_APP="$(find "$TMP_DIR/extract" -maxdepth 2 -name "Editroom.app" -type d | head -n 1)"
if [ -z "$SRC_APP" ]; then
  echo "❌ 解压失败：未找到 Editroom.app" >&2
  exit 1
fi

# 4. Quit running Editroom if active
if pgrep -x Editroom >/dev/null 2>&1; then
  echo ">>> 正在关闭运行中的 Editroom..."
  osascript -e 'tell application "Editroom" to quit' 2>/dev/null || true
  sleep 1
fi

# 5. Install into /Applications & clear quarantine flag
echo ">>> 正在安装到 /Applications/Editroom.app ..."
rm -rf "$APP_DST"
cp -R "$SRC_APP" "$APP_DST"
xattr -cr "$APP_DST" 2>/dev/null || true
touch "$APP_DST"

echo ""
echo "✅ 安装完成！正在为你启动 Editroom..."
open -a "$APP_DST"

echo ""
echo "💡 提示：如果你想接入 Antigravity / Claude Code / Cursor 等 AI Agent 自动剪辑，"
echo "   在 Editroom 启动后，MCP 本地服务会自动监听 http://127.0.0.1:47920/mcp"
echo "   详细配置请查看: https://github.com/${REPO}#-ai-agent-mcp-接入"
