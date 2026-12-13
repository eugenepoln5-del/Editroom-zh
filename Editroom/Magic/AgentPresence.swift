import AppKit
import QuartzCore

/// Connected agents' cursors while they're between edits: each hovers gently with a holographic
/// sonar pulse ring and frosted-glass brand HUD badge until the next tool call arrives.
@MainActor
final class AgentPresence {
    static let shared = AgentPresence()

    private struct Parked {
        let radarOuter = CAShapeLayer()
        let radarInner = CAShapeLayer()
        let cursor = CALayer()
        let tag = CALayer()
        let logo = CALayer()
        let dot = CALayer()
        let text = CATextLayer()
        let color: NSColor
        var at: CGPoint
        var since: Double
    }

    private var window: NSWindow?
    private weak var host: NSWindow?
    private let root = CALayer()
    private var parked: [String: Parked] = [:]
    private var timer: Timer?
    /// How long a cursor stays on standby waiting for its agent's next call.
    static let linger = 20.0

    /// Leaves an agent's cursor at a point (overlay coordinates: from the window's top-left).
    func park(_ name: String, color: NSColor, at point: CGPoint, in host: NSWindow) {
        attach(to: host)
        var p = parked.removeValue(forKey: name) ?? makeParked(name, color: color, scale: host.backingScaleFactor)
        p.at = point
        p.since = CACurrentMediaTime()
        parked[name] = p
        tick()
        if timer == nil {
            timer = Timer.scheduledTimer(withTimeInterval: 1 / 60, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.tick() }
            }
        }
    }

    /// Takes an agent's cursor back for its next edit; returns where it was, if it's still around.
    func take(_ name: String) -> CGPoint? {
        guard let p = parked.removeValue(forKey: name) else { return nil }
        p.radarOuter.removeFromSuperlayer()
        p.radarInner.removeFromSuperlayer()
        p.cursor.removeFromSuperlayer()
        p.tag.removeFromSuperlayer()
        return p.at
    }

    private func makeParked(_ name: String, color: NSColor, scale: CGFloat) -> Parked {
        let p = Parked(color: color, at: .zero, since: 0)

        // Holographic sonar pulse rings centered at cursor tip
        for ring in [p.radarOuter, p.radarInner] {
            ring.fillColor = nil
            ring.strokeColor = color.cgColor
            ring.lineWidth = ring === p.radarInner ? 1.4 : 1.0
            ring.contentsScale = scale
            root.addSublayer(ring)
        }

        // High-tech glowing cursor
        p.cursor.contents = MagicShow.cursorImage(color, scale: scale)
        p.cursor.contentsScale = scale
        p.cursor.bounds = CGRect(x: 0, y: 0, width: 24, height: 30)
        p.cursor.anchorPoint = CGPoint(x: 3 / 24, y: 3 / 30)

        // Frosted-obsidian glass HUD pill with brand medallion + live pulse LED + Chinese standby label
        let display = "\(name) · 待命中"
        p.tag.backgroundColor = NSColor(srgbRed: 0.06, green: 0.07, blue: 0.10, alpha: 0.88).cgColor
        p.tag.cornerRadius = 11
        p.tag.borderWidth = 1
        p.tag.borderColor = color.withAlphaComponent(0.7).cgColor
        p.tag.shadowColor = color.cgColor
        p.tag.shadowOpacity = 0.45
        p.tag.shadowRadius = 8
        p.tag.shadowOffset = .zero

        let hasLogo = BrandAssets.markCGImage != nil
        if let cg = BrandAssets.markCGImage {
            p.logo.contents = cg
            p.logo.contentsScale = scale
            p.logo.contentsGravity = .resizeAspect
            p.logo.frame = CGRect(x: 4, y: 3, width: 16, height: 16)
            p.tag.addSublayer(p.logo)
        }

        let dotX: CGFloat = hasLogo ? 24 : 8
        p.dot.backgroundColor = color.cgColor
        p.dot.cornerRadius = 3
        p.dot.frame = CGRect(x: dotX, y: 8, width: 6, height: 6)
        p.dot.shadowColor = color.cgColor
        p.dot.shadowOpacity = 0.9
        p.dot.shadowRadius = 4
        p.dot.shadowOffset = .zero
        p.tag.addSublayer(p.dot)

        let textX = dotX + 10
        let font = NSFont.systemFont(ofSize: 10.5, weight: .semibold)
        let textW = ceil((display as NSString).size(withAttributes: [.font: font]).width)
        p.text.contentsScale = scale
        p.text.font = font
        p.text.fontSize = 10.5
        p.text.foregroundColor = NSColor(white: 0.96, alpha: 1).cgColor
        p.text.alignmentMode = .left
        p.text.string = display
        p.text.frame = CGRect(x: textX, y: 4, width: textW + 2, height: 15)
        p.tag.addSublayer(p.text)

        let totalW = textX + textW + 9
        p.tag.bounds = CGRect(x: 0, y: 0, width: totalW, height: 22)

        root.addSublayer(p.tag)
        root.addSublayer(p.cursor)
        return p
    }

    private func attach(to host: NSWindow) {
        if window != nil, self.host === host { return }
        let w = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = false
        w.ignoresMouseEvents = true
        w.isReleasedWhenClosed = false
        let view = PresenceView(frame: NSRect(origin: .zero, size: host.frame.size))
        view.wantsLayer = true
        view.layer?.addSublayer(root)
        root.frame = view.bounds
        root.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        w.contentView = view
        host.addChildWindow(w, ordered: .above)
        window = w
        self.host = host
    }

    private func tick() {
        guard let host, let window else { return }
        if window.frame != host.frame { window.setFrame(host.frame, display: false) }
        let now = CACurrentMediaTime()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (name, p) in parked {
            let age = now - p.since
            if age > Self.linger + 0.6 {
                _ = take(name)
                continue
            }
            // Gentle floating micro-orbit so the AI cursor feels alive & ready
            let phase = now * 1.9 + Double(abs(name.hashValue % 13))
            let dx = CGFloat(sin(phase * 0.7)) * 2.5
            let dy = CGFloat(cos(phase)) * 2.5
            let pos = CGPoint(x: p.at.x + dx, y: p.at.y + dy)
            let fade = Float(max(0, min(1, (Self.linger + 0.6 - age) / 0.6)))

            p.cursor.position = pos
            p.tag.position = CGPoint(x: pos.x + 14 + p.tag.bounds.width / 2, y: pos.y + 30)
            p.cursor.opacity = fade
            p.tag.opacity = fade
            p.dot.opacity = Float(0.45 + 0.55 * (0.5 + 0.5 * sin(now * 4.5))) * fade

            // Expanding holographic radar pulse
            let cycle1 = (now * 0.65).truncatingRemainder(dividingBy: 1.0)
            let cycle2 = (now * 0.65 + 0.5).truncatingRemainder(dividingBy: 1.0)
            for (ring, cyc) in [(p.radarOuter, cycle1), (p.radarInner, cycle2)] {
                let r = CGFloat(6 + cyc * 26)
                ring.path = CGPath(ellipseIn: CGRect(x: pos.x - r, y: pos.y - r, width: r * 2, height: r * 2), transform: nil)
                ring.opacity = Float((1 - cyc) * (1 - cyc) * 0.55) * fade
            }
        }
        CATransaction.commit()
        if parked.isEmpty {
            timer?.invalidate()
            timer = nil
        }
    }
}

private final class PresenceView: NSView {
    override var isFlipped: Bool { true }
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
}
