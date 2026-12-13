import AppKit
import CoreGraphics

/// 元枢智能科技品牌资源加载器（缓存于内存，供应用图标、空画面欢迎区与 Agent 悬浮标牌共用）。
@MainActor
enum BrandAssets {
    static let appName = "元枢 AI 剪辑工作台"
    static let brandName = "元枢智能科技"
    static let brandEnglish = "YUANSHU AI TECH"

    static let appIcon: NSImage? = {
        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        return NSImage(named: "AppIcon")
    }()

    static let markImage: NSImage? = {
        guard let url = Bundle.main.url(forResource: "BrandMark", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()

    static let markCGImage: CGImage? = {
        guard let img = markImage else { return nil }
        var rect = CGRect(origin: .zero, size: img.size)
        return img.cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }()

    /// 将英文内部动作标签映射为科技感中文状态词（不影响 MCP 协议字段）。
    static func zhAction(_ s: String) -> String {
        switch s {
        case "No captions": return "关闭字幕"
        case "Remove captions": return "移除字幕"
        case "Captions": return "生成字幕"
        case "No ramp": return "移除变速曲线"
        case "No look": return "清除风格"
        case "Color": return "智能调色"
        case "No transition": return "移除转场"
        case "Sequence": return "配置序列"
        case "Add video track": return "新建视频轨"
        case "Add audio track": return "新建音频轨"
        case "Marker": return "添加标记"
        case "Markers": return "清理标记"
        case "Clear in/out": return "清除出入点"
        case "In/out": return "设定出入点"
        case "Voice Isolation": return "人声隔离"
        case "Equalizer": return "均衡器调节"
        case "Effects": return "应用特效"
        case "Transform": return "画面变换"
        case "Title style": return "文字样式"
        case "Freeze": return "定格帧"
        case "Reverse": return "倒放"
        case "Forwards": return "正向播放"
        case "Detach": return "分离音频"
        case "Track": return "调整轨道"
        default: return s
        }
    }
}
