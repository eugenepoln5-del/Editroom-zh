import Foundation

/// 界面展示用中文标签扩展（不改动原有 rawValue / label / title，确保工程文件与 MCP 协议 100% 兼容）。
extension TransitionKind {
    var zhLabel: String {
        switch self {
        case .dissolve: "叠化"
        case .dipToBlack: "闪黑"
        case .wipe: "擦除"
        }
    }
}

extension FadeCurve {
    var zhLabel: String {
        switch self {
        case .linear: "线性"
        case .easeIn: "指数"
        case .easeOut: "对数"
        case .smooth: "S 曲线"
        }
    }
}

extension HueSaturation.Range {
    var zhLabel: String {
        switch self {
        case .master: "全部颜色"
        case .reds: "红色"
        case .yellows: "黄色"
        case .greens: "绿色"
        case .cyans: "青色"
        case .blues: "蓝色"
        case .magentas: "洋红"
        }
    }
}

extension Equalizer.Preset {
    var zhTitle: String {
        switch self {
        case .clearerVoice: "人声清晰"
        case .backgroundMusic: "背景音乐"
        case .phoneCall: "电话音效"
        case .fuller: "浑厚"
        case .crisper: "清脆"
        }
    }
}

extension ExportSettings.Shape {
    var zhLabel: String {
        switch self {
        case .original: "与序列一致"
        case .vertical: "竖屏 9:16"
        case .square: "方形 1:1"
        case .portrait: "竖图 4:5"
        }
    }
}
