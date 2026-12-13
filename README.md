<p align="center">
  <img src="brand/AppIcon_1024.png" width="128" height="128" alt="Editroom 中文定制版 Logo" />
</p>

<h1 align="center">Editroom 中文定制版</h1>

<p align="center">
  <b>macOS 原生轻量 AI 视频剪辑器 · 简体中文界面 · 2.8x 科幻光束 AI 自动剪辑动效 · 原生 MCP 驱动</b>
</p>

<p align="center">
  <a href="https://github.com/eugenepoln5-del/Editroom-zh/releases/latest">
    <img src="https://img.shields.io/github/v/release/eugenepoln5-del/Editroom-zh?label=%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC&color=0ea5e9" alt="Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/macOS-14%2B%20Apple%20Silicon-black?logo=apple" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/License-MIT-green" alt="MIT License" />
</p>

---

本项目基于开源 macOS 原生剪辑软件 [robbietilton/Editroom](https://github.com/robbietilton/Editroom)（`v1.3.6`）深度定制与汉化，内置 **元枢智能科技** 品牌图标与 **2.8 倍速高能科幻 AI Agent 自动剪辑动效**，可与 Antigravity、Claude Code、Cursor、Codex 等支持 MCP 的 AI 助手联动，在屏幕上实时可视化自动完成剪辑。

## ✨ 核心特性

- **🇨🇳 完整简体中文界面**：汉化时间轴、素材库、检视器、调色、人声增强/均衡器、字幕、导出弹窗、快捷键与 macOS 顶部系统菜单，100% 保持原版工程文件格式与 MCP 协议兼容。
- **⚡ 2.8x 科幻 AI Agent 剪辑动效**：
  - 高速电光青（Cyber Cyan）光标与彗星光轨曳尾
  - 点击冲击波涟漪、HUD 四角锁定准星与全息扫描线
  - 剪切时触发红青激光刀片切割光束
  - 调色/修图时顶部弹出中文「AI 实时调色」能量条与浮动状态卡
  - 待命停靠时的全息声呐雷达呼吸环
- **🤖 原生 44 项 MCP 剪辑工具**：AI 可直接导入素材、提取语音转写、自动删停顿气口、切片/波纹删除、套用电影调色、Ken Burns 动态运镜推拉、人声清晰均衡、添加中文花字标题、生成并精校高亮字幕、打章节标记与导出成片。
- **🪶 Apple Silicon 原生极速**：基于 Swift / SwiftUI / Metal 构建，安装包仅 **~10 MB**，启动即用。

---

## 🚀 安装方式（仅支持 Apple Silicon M 系列芯片 · macOS 14+）

### 方式一：终端一行命令安装（最推荐，自动解决系统拦截）

打开 macOS 自带的「终端（Terminal）」，粘贴运行下面这行命令即可自动下载、安装到「应用程序」并清除首次打开限制：

```bash
curl -fsSL https://raw.githubusercontent.com/eugenepoln5-del/Editroom-zh/main/scripts/install.sh | bash
```

### 方式二：手动下载 DMG 安装包

1. 前往 [**Releases 页面**](https://github.com/eugenepoln5-del/Editroom-zh/releases/latest) 下载 `Editroom-1.3.6-zh-arm64.dmg`。
2. 双击打开 DMG，将 `Editroom.app` 拖入右侧 `Applications`（应用程序）文件夹。
3. **首次打开若提示「已损坏」或「无法验证开发者」**：
   由于本定制版采用本地免费签名（未购买 Apple 开发者公证），在「终端」里执行一次下面这行命令即可正常打开：
   ```bash
   xattr -cr /Applications/Editroom.app
   ```

---

## 🤖 AI Agent (MCP) 接入

启动 Editroom 后，应用会在本地自动提供 MCP 服务（支持 `stdio` 启动器及本地 HTTP 端点 `http://127.0.0.1:47920/mcp`）。

### Antigravity / Claude Desktop / Cursor MCP 配置示例

在你的 MCP 配置文件（如 `~/.gemini/config/mcp_config.json` 或 Cursor MCP 设置）中添加：

```json
{
  "mcpServers": {
    "editroom": {
      "command": "/Applications/Editroom.app/Contents/MacOS/Editroom",
      "args": ["--mcp", "--from", "antigravity"]
    }
  }
}
```

配置完成后重启你的 AI 客户端，即可直接对 AI 说：
> “帮我导入桌面的视频，剪掉多余停顿气口，调一下电影感色调，加上双语字幕和重点花字。”

---

## 🛠 开发者：本地从源码重新编译

本仓库提供免 Xcode（仅需 macOS Command Line Tools）的一键编译打包脚本：

```bash
chmod +x scripts/build-zh.sh
./scripts/build-zh.sh
```

> 注：首次执行 `scripts/build-zh.sh` 前，请确保 `/Applications/Editroom.app` 已安装（脚本会先自动备份其中的资源文件与内置 ffmpeg，再编译替换二进制并注入中文菜单与自定义图标）。

---

## 📄 开源协议与致谢

- 上游原项目：[robbietilton/Editroom](https://github.com/robbietilton/Editroom)（Copyright © 2026 Wonder Assembly LLC）
- 本项目遵循原项目 **MIT License** 开源，详见 [LICENSE](LICENSE)。
