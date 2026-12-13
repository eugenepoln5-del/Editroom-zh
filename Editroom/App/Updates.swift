import AppKit
import Combine
#if canImport(Sparkle)
import Sparkle

/// Software updates through Sparkle, the same as Compositor's: the feed is appcast.xml on main (SUFeedURL in
/// Info.plist), each update is signed with the key whose public half is SUPublicEDKey, and an update found is
/// offered in UpdateDriver's alert with what's new listed under it. scripts/release.sh and publish.sh make them.
@MainActor
final class Updates: ObservableObject {
    static let shared = Updates()

    /// False while a check is already running.
    @Published private(set) var canCheck = false
    private let driver = UpdateDriver()
    private let delegate = UpdaterDelegate()
    private var updater: SPUUpdater?

    /// Test and helper launches (`--open`, `--magic-local`, …) never check: an update alert would stop them.
    private var active: Bool { !CommandLine.arguments.dropFirst().contains { $0.hasPrefix("--") } }

    /// Started a moment after launch, so a first-run prompt never holds up the editor window.
    func start() {
        guard active, updater == nil else { return }
        let u = SPUUpdater(hostBundle: .main, applicationBundle: .main, userDriver: driver, delegate: delegate)
        driver.updater = u
        do { try u.start() } catch { NSLog("Sparkle didn't start: \(error)"); return }
        updater = u
        u.publisher(for: \.canCheckForUpdates).receive(on: RunLoop.main).assign(to: &$canCheck)
        #if DEBUG
        // Trying an update against a local feed: check straight away.
        if UserDefaults.standard.string(forKey: "UpdateFeedURL") != nil { u.checkForUpdates() }
        #endif
    }

    func check() { updater?.checkForUpdates() }

    var automatic: Bool {
        get { updater?.automaticallyChecksForUpdates ?? false }
        set { objectWillChange.send(); updater?.automaticallyChecksForUpdates = newValue }
    }

    var lastCheck: Date? { updater?.lastUpdateCheckDate }
    var running: Bool { updater != nil }
}
#else
/// 本地汉化版禁用 Sparkle 自动覆盖升级，避免官方英文包覆盖中文界面。
@MainActor
final class Updates: ObservableObject {
    static let shared = Updates()
    @Published private(set) var canCheck = true

    func start() {}

    func check() {
        let alert = EditroomAlert()
        alert.icon = NSApp.applicationIconImage
        alert.messageText = "当前为 Editroom 中文汉化版"
        alert.informativeText = "为避免自动更新覆盖回英文版，已关闭在线自动升级。如需同步官方新版本，可在 GitHub Releases 查看更新并用本地汉化脚本重新构建。"
        alert.addButton(withTitle: "打开 GitHub Releases")
        alert.addButton(withTitle: "好")
        NSApp.activate()
        if alert.runModal() == .alertFirstButtonReturn,
           let url = URL(string: "https://github.com/robbietilton/Editroom/releases/latest") {
            NSWorkspace.shared.open(url)
        }
    }

    var automatic: Bool {
        get { false }
        set {}
    }

    var lastCheck: Date? { nil }
    var running: Bool { false }
}
#endif
