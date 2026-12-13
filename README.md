<p align="center">
  <img src="brand/AppIcon_1024.png" width="128" height="128" alt="元枢 AI 剪辑工作台 Logo" />
</p>

<h1 align="center">元枢 AI 剪辑工作台</h1>

<p align="center">
  <b>macOS 原生轻量 AI 视频剪辑工作台 · 简体中文界面 · 2.8x 科幻光束 AI 自动剪辑动效 · 原生 MCP 驱动</b>
</p>

<p align="center">
  <a href="https://github.com/eugenepoln5-del/Editroom-zh/releases/latest">
    <img src="https://img.shields.io/github/v/release/eugenepoln5-del/Editroom-zh?label=%E6%9C%80%E6%96%B0%E7%89%88%E6%9C%AC&color=0ea5e9" alt="Latest Release" />
  </a>
  <img src="https://img.shields.io/badge/macOS-14%2B%20Apple%20Silicon-black?logo=apple" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/License-MIT-green" alt="MIT License" />
</p>

---

**元枢 AI 剪辑工作台**基于开源 macOS 原生剪辑引擎 [robbietilton/Editroom](https://github.com/robbietilton/Editroom)（`v1.3.6`）深度定制与全中文重构，内置 **元枢智能科技** 品牌视觉与 **2.8 倍速高能科幻 AI Agent 自动剪辑动效**，可与 WorkBuddy、豆包工作 / Trae、Antigravity、Claude Code、Cursor 等支持 MCP 的 AI 助手联动，在屏幕上实时可视化自动完成剪辑。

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
2. 双击打开 DMG，将 **元枢 AI 剪辑工作台** 拖入右侧 `Applications`（应用程序）文件夹。
3. **首次打开若提示「已损坏」或「无法验证开发者」**：
   由于本版本采用本地免费签名（未购买 Apple 开发者公证），在「终端」里执行一次下面这行命令即可正常打开：
   ```bash
   xattr -cr /Applications/Editroom.app
   ```
   *(注：应用程序在系统与桌面中显示名称为「元枢 AI 剪辑工作台」，底层路径保持 `/Applications/Editroom.app` 以 100% 兼容各 AI 客户端的 MCP 协议配置。)*

---

## 🤖 AI Agent (MCP) 接入指南

先确认 **Editroom 已安装到 `/Applications/Editroom.app` 并已打开运行**。Editroom 同时支持两种本地 MCP 接入方式：
- **STDIO 模式（推荐）**：填入可执行路径 `/Applications/Editroom.app/Contents/MacOS/Editroom` 与参数 `["--mcp", "--from", "你的客户端名"]`
- **HTTP 模式（适合只填 URL 的客户端）**：直接连接 `http://127.0.0.1:47920/mcp`

> 💡 `--from` 参数会决定 Editroom 屏幕上科幻光标显示的名称（例如 `WorkBuddy`、`Doubao`、`Antigravity`、`Cursor`）。

---

### 1. WorkBuddy（腾讯）接入步骤

**图形界面配置（推荐）：**
1. 先打开 **Editroom**，让窗口保持运行。
2. 打开 **WorkBuddy** → 点击左下角/右上角 **设置（Settings）** → 进入 **MCP / 连接器（Connectors）**。
3. 点击 **添加自定义 MCP 服务器**，选择 **STDIO（命令行）** 类型并填写：
   - **名称**：`editroom`
   - **命令（Command）**：`/Applications/Editroom.app/Contents/MacOS/Editroom`
   - **参数（Args）**：`--mcp`、`--from`、`WorkBuddy`
4. 点击保存并同意/信任该本地 MCP 服务。

**或直接粘贴到 WorkBuddy 的 `mcp.json` 配置文件：**
```json
{
  "mcpServers": {
    "editroom": {
      "type": "stdio",
      "command": "/Applications/Editroom.app/Contents/MacOS/Editroom",
      "args": ["--mcp", "--from", "WorkBuddy"]
    }
  }
}
```
> 若你的 WorkBuddy 界面更偏好 URL 连接，类型选 **HTTP / Streamable HTTP**，地址填 `http://127.0.0.1:47920/mcp` 即可。

---

### 2. 豆包工作 / Trae（字节跳动）接入步骤

#### 情况 A：支持自定义 MCP 的客户端（如 Trae / 豆包工作台 MCP 版）
1. 先打开 **Editroom**。
2. 打开 **豆包工作 / Trae** → 进入 **设置 / AI 侧边栏 → MCP** → 点击 **手动添加（Manual Add）**。
3. 粘贴以下 JSON 配置并保存：
   ```json
   {
     "mcpServers": {
       "editroom": {
         "command": "/Applications/Editroom.app/Contents/MacOS/Editroom",
         "args": ["--mcp", "--from", "Doubao"]
       }
     }
   }
   ```
   - 如果配置面板要求填 **URL（HTTP/SSE）**，选择 HTTP 类型并填入：`http://127.0.0.1:47920/mcp`。

#### 情况 B：如果当前「豆包工作」版本暂未开放手动添加自定义 MCP
只要该版本支持**本地命令执行 / 自定义 Skill**，即可直接通过本机 HTTP 接口 `http://127.0.0.1:47920/mcp`（标准 JSON-RPC 2.0 MCP 协议）调用 Editroom 全部 44 个剪辑工具。

---

### 3. Antigravity / Claude Desktop / Cursor / Claude Code 接入

**Antigravity / Claude Desktop / Cursor**（写入各自的 MCP 配置文件，如 `~/.gemini/config/mcp_config.json`、`~/.cursor/mcp.json` 或 `claude_desktop_config.json`）：
```json
{
  "mcpServers": {
    "editroom": {
      "command": "/Applications/Editroom.app/Contents/MacOS/Editroom",
      "args": ["--mcp", "--from", "Antigravity"]
    }
  }
}
```

**Claude Code（终端一行接入）：**
```bash
claude mcp add editroom -- /Applications/Editroom.app/Contents/MacOS/Editroom --mcp --from "Claude Code"
```

---

### 4. 如何验证是否接入成功？

重启你的 AI 客户端后，确保 **Editroom 窗口已打开**，直接对 AI 发送这句测试指令：
> “查看当前 Editroom 的项目状态，然后在时间轴开头加一个 3 秒的测试标题「AI 连接成功」。”

只要看到 Editroom 画面里出现**电光青科幻光标自动移动并打出标题**，就说明完全打通了！接下来可以直接发真实需求：
> “帮我导入桌面的视频，自动剪掉多余停顿气口，调一下电影感色调，加上中英双语字幕和重点花字。”

---

## ❓ 常见问题（FAQ）

- **Windows 电脑能用吗？**
  不支持。Editroom 基于 macOS 原生 Swift / Metal / AVFoundation 框架开发，目前仅支持 **Apple Silicon（M1/M2/M3/M4）Mac · macOS 14+**。
- **双击打开提示「Editroom 已损坏，无法打开」？**
  这是 macOS 对非 App Store 免费签名软件的默认拦截，在终端执行一行 `xattr -cr /Applications/Editroom.app` 即可解除（用上方一键安装脚本会自动处理，无需手动操作）。
- **AI 提示连接不上 Editroom？**
  请检查：① Editroom 是否已打开运行；② 软件是否放在 `/Applications/Editroom.app`（不要留在下载目录或 DMG 里运行）；③ 可在终端运行 `curl -s http://127.0.0.1:47920/mcp` 检查本地服务是否已监听。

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
