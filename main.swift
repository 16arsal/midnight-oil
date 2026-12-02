// Midnight Oil: a menu bar lantern that burns while you work past bedtime.
// Each night the lamp starts full. Every minute you're at the keyboard or
// mouse after bedtime drains it. Click it for tonight's oil and the last 7 nights.

import AppKit
import CoreText
import ServiceManagement

// MARK: - Settings and history

enum Store {
    static let d = UserDefaults.standard
    static let wakeMinutes = 5 * 60      // a "night" ends at 5 AM
    static let idleLimit: Double = 120   // no input for 2 minutes = not working

    static var bedtime: Int {            // minutes after midnight
        get { d.object(forKey: "bedtime") as? Int ?? 23 * 60 }
        set { d.set(newValue, forKey: "bedtime") }
    }
    static var tank: Double {            // seconds of oil per night
        get { d.object(forKey: "tankSeconds") as? Double ?? 2 * 3600 }
        set { d.set(newValue, forKey: "tankSeconds") }
    }
    static var nights: [String: Double] { // "yyyy-MM-dd" (evening the night started) -> seconds burned
        get { d.dictionary(forKey: "nights") as? [String: Double] ?? [:] }
        set { d.set(newValue, forKey: "nights") }
    }
    static var isFirstLaunch: Bool { d.object(forKey: "firstSeen") == nil }
    static var firstSeen: Date {          // nights before this were never measured
        if let t = d.object(forKey: "firstSeen") as? Double { return Date(timeIntervalSince1970: t) }
        let now = Date()
        d.set(now.timeIntervalSince1970, forKey: "firstSeen")
        return now
    }
}

let bedtimeOptions = [21 * 60, 21 * 60 + 30, 22 * 60, 22 * 60 + 30, 23 * 60, 23 * 60 + 30, 0, 30, 60, 90, 120]
let tankOptions = [30, 60, 120, 180]     // minutes

enum Clock {
    static var cal: Calendar { .current }
    static let keyFormat: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func minuteOfDay(_ t: Date) -> Int {
        let c = cal.dateComponents([.hour, .minute], from: t)
        return (c.hour ?? 0) * 60 + (c.minute ?? 0)
    }
    static func isLate(_ t: Date) -> Bool {
        let m = minuteOfDay(t), bed = Store.bedtime, wake = Store.wakeMinutes
        return bed > wake ? (m >= bed || m < wake) : (m >= bed && m < wake)
    }
    /// 1 AM on Friday belongs to Thursday night.
    static func nightStart(_ t: Date) -> Date {
        let day = cal.startOfDay(for: t)
        return minuteOfDay(t) < Store.wakeMinutes ? cal.date(byAdding: .day, value: -1, to: day)! : day
    }
    static func key(_ day: Date) -> String { keyFormat.string(from: day) }
}

func idleSeconds() -> Double {
    let kinds: [CGEventType] = [.mouseMoved, .keyDown, .leftMouseDown, .rightMouseDown,
                                .scrollWheel, .leftMouseDragged, .flagsChanged]
    return kinds.map { CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: $0) }.min() ?? .infinity
}

func duration(_ s: Double) -> String {
    let m = Int(s / 60)
    if m < 60 { return "\(m)m" }
    return m % 60 == 0 ? "\(m / 60)h" : "\(m / 60)h \(m % 60)m"
}

func spokenDuration(_ s: Double) -> String {
    let m = Int(s / 60), h = m / 60, r = m % 60
    if m < 60 { return m == 1 ? "1 minute" : "\(m) minutes" }
    let hours = h == 1 ? "1 hour" : "\(h) hours"
    return r == 0 ? hours : "\(hours) \(r) minutes"
}

func compactDuration(_ s: Double) -> String {
    let m = Int(s / 60)
    if m < 60 { return "\(m)m" }
    return m % 60 == 0 ? "\(m / 60)h" : String(format: "%dh%02d", m / 60, m % 60)
}

func clockString(_ minutes: Int) -> String {
    let t = Clock.cal.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date())!
    let f = DateFormatter()
    f.dateStyle = .none
    f.timeStyle = .short
    return f.string(from: t)
}

// MARK: - What to show

struct Night { let label: String; let seconds: Double; let isTonight: Bool; let tracked: Bool }

struct Snapshot {
    var late: Bool
    var burning: Bool
    var tonight: Double
    var tank: Double
    var bedtime: Int
    var lastNight: Double
    var hasHistory: Bool
    var week: [Night]

    var oilLeft: Double { late ? max(0, 1 - tonight / tank) : 1 }
    var lit: Bool { late && oilLeft > 0 }
    var outOfOil: Bool { late && oilLeft <= 0 }
    var weekTotal: Double { week.filter(\.tracked).reduce(0) { $0 + $1.seconds } }

    /// Seconds shown as the big figure; nil when the lamp is empty.
    var figure: Double? { outOfOil ? nil : (late ? tank - tonight : tank) }
    var line1: String { outOfOil ? "Time for bed." : (late ? "of oil left tonight" : "of oil for tonight") }
    var line2: String { detail(duration) }
    func detail(_ d: (Double) -> String) -> String {
        let bed = clockString(bedtime)
        if !late {
            if !hasHistory { return "From \(bed), every minute you’re at the keyboard burns some." }
            return "Lights at \(bed). Last night: " + (lastNight >= 60 ? "\(d(lastNight)) burned." : "no oil burned.")
        }
        if outOfOil { return "\(d(tonight)) burned, \(d(tonight - tank)) past empty." }
        return burning ? "\(d(tonight)) burned since \(bed)." : "Past bedtime. Paused while you’re away."
    }
    var summary: String {
        if let f = figure { return "\(spokenDuration(f)) \(line1). \(detail(spokenDuration))" }
        return "Out of oil. \(line1) \(detail(spokenDuration))"
    }

    static func now(burning: Bool, at t: Date = Date()) -> Snapshot {
        let nights = Store.nights
        let start = Clock.nightStart(t)
        let firstNight = Clock.nightStart(Store.firstSeen)
        let dayName = DateFormatter()
        dayName.setLocalizedDateFormatFromTemplate("EEE")
        let week = (0..<7).map { i -> Night in
            let day = Clock.cal.date(byAdding: .day, value: i - 6, to: start)!
            return Night(label: dayName.string(from: day), seconds: nights[Clock.key(day)] ?? 0,
                         isTonight: i == 6, tracked: day >= firstNight)
        }
        return Snapshot(late: Clock.isLate(t), burning: burning, tonight: week[6].seconds, tank: Store.tank,
                        bedtime: Store.bedtime, lastNight: week[5].seconds,
                        hasHistory: nights.values.contains { $0 >= 60 }, week: week)
    }
}

// MARK: - Tone: pure black, white and grey ink. Yellow means oil, nothing else.

enum Tone {
    static func hex(_ v: UInt32) -> NSColor {
        NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
    static let ground = hex(0x000000)
    static let track = hex(0x1C1C1C)      // empty oil
    static let raised = hex(0x2A2A2A)     // hover
    static let line = hex(0x262626)       // hairlines
    static let off = hex(0x3A3A3A)        // disabled
    static let outline = hex(0x6E6E6E)    // control outlines
    static let dim = hex(0x8C8C8C)        // secondary text
    static let ink = hex(0xFFFFFF)
    static let oil = hex(0xF5C54A)        // the only colour
}

enum Fonts {
    /// Inter ships inside the app (Resources/Inter.ttf); register it before drawing anything.
    static func register() {
        let candidates = [Bundle.main.url(forResource: "Inter", withExtension: "ttf"),
                          URL(fileURLWithPath: "fonts/Inter.ttf")]
        if let url = candidates.compactMap({ $0 }).first(where: { FileManager.default.fileExists(atPath: $0.path) }) {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        if NSFont(name: "Inter-Regular", size: 12) == nil { FileHandle.standardError.write("Inter not found: text will fall back to the system font\n".data(using: .utf8)!) }
    }

    static func inter(_ size: CGFloat, _ weight: CGFloat = 400, tabular: Bool = false) -> NSFont {
        var attrs: [NSFontDescriptor.AttributeName: Any] = [
            .name: "Inter-Regular",
            NSFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [2003265652: weight],  // 'wght'
        ]
        if tabular {
            attrs[.featureSettings] = [[NSFontDescriptor.FeatureKey.typeIdentifier: kNumberSpacingType,
                                        .selectorIdentifier: kMonospacedNumbersSelector]]
        }
        return NSFont(descriptor: NSFontDescriptor(fontAttributes: attrs), size: size) ?? .systemFont(ofSize: size, weight: .regular)
    }
}

@discardableResult
func drawText(_ s: String, _ font: NSFont, _ color: NSColor, x: CGFloat, y: CGFloat,
              align: NSTextAlignment = .left, width: CGFloat = 0) -> NSSize {
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    let size = (s as NSString).size(withAttributes: attrs)
    var px = x
    if align == .center { px = x + (width - size.width) / 2 }
    if align == .right { px = x - size.width }
    (s as NSString).draw(at: NSPoint(x: px, y: y), withAttributes: attrs)
    return size
}

/// "1h 13m" as large light numerals with small grey units.
func figureText(_ seconds: Double, size: CGFloat) -> NSAttributedString {
    let m = max(0, Int(seconds / 60)), h = m / 60, r = m % 60
    var parts: [(Int, String)] = []
    if h > 0 { parts.append((h, "h")) }
    if r > 0 || h == 0 { parts.append((r, "m")) }
    let out = NSMutableAttributedString()
    let num: [NSAttributedString.Key: Any] = [.font: Fonts.inter(size, 300, tabular: true), .foregroundColor: Tone.ink, .kern: -size * 0.04]
    let unit: [NSAttributedString.Key: Any] = [.font: Fonts.inter(size * 0.3, 400), .foregroundColor: Tone.dim]
    for (i, (n, u)) in parts.enumerated() {
        if i > 0 { out.append(NSAttributedString(string: "  ", attributes: unit)) }
        out.append(NSAttributedString(string: "\(n)", attributes: num))
        out.append(NSAttributedString(string: " " + u, attributes: unit))
    }
    return out
}

// MARK: - The lantern (20 x 22 design grid, y up, flat shapes)

struct LanternPalette {
    var frame: NSColor, oil: NSColor, light: NSColor, flame: NSColor
    var line: CGFloat = 1.3

    /// A black (light menu bar) or white (dark menu bar) lantern; only its oil and light are yellow.
    static func menuBar(dark: Bool) -> LanternPalette {
        LanternPalette(frame: dark ? Tone.ink : Tone.ground, oil: Tone.oil, light: Tone.oil, flame: Tone.ground)
    }
}

func drawLantern(in rect: NSRect, oil: Double, lit: Bool, palette p: LanternPalette) {
    let k = min(rect.width / 20, rect.height / 22)
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: rect.midX - 10 * k, yBy: rect.midY - 11 * k)
    t.scale(by: k)
    t.concat()
    func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x, y: y) }

    // Glass globe
    let globe = NSBezierPath()
    globe.move(to: P(7.0, 7.1))
    globe.curve(to: P(7.3, 15.2), controlPoint1: P(5.0, 8.4), controlPoint2: P(5.1, 13.9))
    globe.line(to: P(12.7, 15.2))
    globe.curve(to: P(13.0, 7.1), controlPoint1: P(14.9, 13.9), controlPoint2: P(15.0, 8.4))
    globe.close()
    if lit { p.light.setFill(); globe.fill() }
    globe.lineWidth = p.line * 0.85
    p.frame.setStroke()
    globe.stroke()

    // Flame, or a bare wick
    if lit {
        let f = NSBezierPath()
        f.move(to: P(10, 13.3))
        f.curve(to: P(10, 8.5), controlPoint1: P(11.9, 10.7), controlPoint2: P(11.5, 8.5))
        f.curve(to: P(10, 13.3), controlPoint1: P(8.5, 8.5), controlPoint2: P(8.1, 10.7))
        f.close()
        p.flame.setFill()
        f.fill()
    } else {
        p.frame.setFill()
        NSRect(x: 9.5, y: 7.1, width: 1, height: 1.4).fill()
    }

    // Side guards
    let guards = NSBezierPath()
    guards.move(to: P(4.9, 5.6))
    guards.curve(to: P(6.8, 16.7), controlPoint1: P(2.0, 7.0), controlPoint2: P(1.9, 15.9))
    guards.move(to: P(15.1, 5.6))
    guards.curve(to: P(13.2, 16.7), controlPoint1: P(18.0, 7.0), controlPoint2: P(18.1, 15.9))
    guards.lineWidth = p.line
    guards.lineCapStyle = .round
    guards.stroke()

    // Fuel tank, filled to tonight's oil level
    let tank = NSRect(x: 4, y: 0.6, width: 12, height: 5.4)
    let inner = tank.insetBy(dx: p.line + 0.35, dy: p.line + 0.35)
    let level = inner.height * CGFloat(max(0, min(1, oil)))
    if level > 0.1 {
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: inner, xRadius: 1.3, yRadius: 1.3).addClip()
        p.oil.setFill()
        NSRect(x: inner.minX, y: inner.minY, width: inner.width, height: level).fill()
        NSGraphicsContext.restoreGraphicsState()
    }
    let tankPath = NSBezierPath(roundedRect: tank, xRadius: 2.2, yRadius: 2.2)
    tankPath.lineWidth = p.line
    tankPath.stroke()

    // Burner collar, top band, vented cap, knob
    p.frame.setFill()
    NSBezierPath(roundedRect: NSRect(x: 6.0, y: 6.0, width: 8.0, height: 1.2), xRadius: 0.4, yRadius: 0.4).fill()
    NSBezierPath(roundedRect: NSRect(x: 6.2, y: 15.1, width: 7.6, height: 1.3), xRadius: 0.4, yRadius: 0.4).fill()
    let cap = NSBezierPath()
    cap.move(to: P(6.9, 16.4)); cap.line(to: P(13.1, 16.4)); cap.line(to: P(12.0, 18.7)); cap.line(to: P(8.0, 18.7))
    cap.close()
    cap.fill()
    NSRect(x: 9.1, y: 18.7, width: 1.8, height: 0.9).fill()
    NSGraphicsContext.restoreGraphicsState()
}

func menuBarIcon(oil: Double, lit: Bool, dark: Bool) -> NSImage {
    let palette = LanternPalette.menuBar(dark: dark)
    return NSImage(size: NSSize(width: 18, height: 20), flipped: false) { r in
        drawLantern(in: r, oil: oil, lit: lit, palette: palette)
        return true
    }
}

func drawAppIcon(size s: CGFloat) {
    let body = NSRect(x: s * 0.098, y: s * 0.098, width: s * 0.804, height: s * 0.804)
    let shape = NSBezierPath(roundedRect: body, xRadius: s * 0.18, yRadius: s * 0.18)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowOffset = NSSize(width: 0, height: -s * 0.012)
    shadow.shadowBlurRadius = s * 0.025
    shadow.shadowColor = NSColor(white: 0, alpha: 0.3)
    shadow.set()
    Tone.ground.setFill()
    shape.fill()
    NSGraphicsContext.restoreGraphicsState()
    var p = LanternPalette.menuBar(dark: true)
    let lamp = NSRect(x: s * 0.24, y: s * 0.18, width: s * 0.52, height: s * 0.64)
    p.line = max(1.0, 22 / lamp.height)   // at least 1px of stroke at the smallest sizes
    drawLantern(in: lamp, oil: 0.58, lit: true, palette: p)
}

// MARK: - The panel that opens from the menu bar

enum Hit: Hashable { case bedEarlier, bedLater, tank(Int), login, quit }
enum Stop: CaseIterable { case bedtime, lamp, login, quit }   // keyboard focus stops

final class AXItem: NSAccessibilityElement {
    var onPress: (() -> Void)?
    var onIncrement: (() -> Void)?
    var onDecrement: (() -> Void)?
    override func accessibilityPerformPress() -> Bool { onPress.map { $0(); return true } ?? false }
    override func accessibilityPerformIncrement() -> Bool { onIncrement.map { $0(); return true } ?? false }
    override func accessibilityPerformDecrement() -> Bool { onDecrement.map { $0(); return true } ?? false }
}

final class PanelView: NSView {
    static let size = NSSize(width: 320, height: 486)
    static let reservoirH: CGFloat = 180
    var snap: Snapshot
    var loginOn = false
    var onAction: ((Hit) -> Void)?
    var onClose: (() -> Void)?
    var hover: Hit?             // internal so the preview can render these states
    var focus: Stop?
    var showFocus = false
    private var hits: [(NSRect, Hit)] = []
    private var stopRects: [Stop: NSRect] = [:]
    private var axItems: [String: AXItem] = [:]
    private var axOrder: [AXItem] = []

    init(snap: Snapshot) {
        self.snap = snap
        super.init(frame: NSRect(origin: .zero, size: PanelView.size))
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }
    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    func resetFocus() { focus = nil; showFocus = false }

    // Mouse (standard arrow cursor, as macOS controls use)
    private func hit(at p: NSPoint) -> Hit? { hits.first { $0.0.contains(p) }?.1 }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: bounds, options: [.mouseMoved, .mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self, userInfo: nil))
    }
    override func mouseMoved(with e: NSEvent) {
        let h = hit(at: convert(e.locationInWindow, from: nil))
        if h != hover { hover = h; needsDisplay = true }
    }
    override func mouseExited(with e: NSEvent) { hover = nil; needsDisplay = true }
    override func mouseDown(with e: NSEvent) {
        showFocus = false
        if let h = hit(at: convert(e.locationInWindow, from: nil)) { onAction?(h) }
    }

    // Keyboard: Tab between controls, arrows adjust bedtime and lamp size, Space presses, Esc closes
    override func keyDown(with e: NSEvent) {
        let s = snap
        switch e.keyCode {
        case 53: onClose?()
        case 48: moveFocus(e.modifierFlags.contains(.shift) ? -1 : 1)
        case 123, 124, 125, 126:   // left, right, down, up
            guard showFocus, let f = focus else { return }
            let forward = e.keyCode == 124 || e.keyCode == 126
            if f == .bedtime { onAction?(forward ? .bedLater : .bedEarlier) }
            if f == .lamp, let i = tankOptions.firstIndex(where: { Double($0 * 60) == s.tank }) {
                onAction?(.tank(tankOptions[max(0, min(tankOptions.count - 1, i + (forward ? 1 : -1)))]))
            }
        case 49, 36, 76:   // space, return, enter
            guard showFocus, let f = focus else { return }
            if f == .login { onAction?(.login) }
            if f == .quit { onAction?(.quit) }
        default: super.keyDown(with: e)
        }
    }
    override func performKeyEquivalent(with e: NSEvent) -> Bool {
        if e.modifierFlags.contains(.command), e.charactersIgnoringModifiers == "q" { onAction?(.quit); return true }
        return super.performKeyEquivalent(with: e)
    }
    private func moveFocus(_ step: Int) {
        let order = Stop.allCases
        if showFocus, let f = focus, let i = order.firstIndex(of: f) {
            focus = order[(i + step + order.count) % order.count]
        } else {
            focus = step > 0 ? order.first : order.last
        }
        showFocus = true
        needsDisplay = true
    }

    // Accessibility: every drawn control is a real element VoiceOver can read and operate
    override func isAccessibilityElement() -> Bool { true }
    override func accessibilityRole() -> NSAccessibility.Role? { .group }
    override func accessibilityLabel() -> String? { "Midnight Oil" }
    override func accessibilityChildren() -> [Any]? { axOrder }

    private func ax(_ id: String, _ role: NSAccessibility.Role, _ label: String, _ frame: NSRect,
                    value: Any? = nil, parent: Any? = nil, top: Bool = true) -> AXItem {
        let e = axItems[id] ?? {
            let n = AXItem()
            axItems[id] = n
            return n
        }()
        e.setAccessibilityParent(parent ?? self)
        e.setAccessibilityRole(role)
        e.setAccessibilityLabel(label)
        e.setAccessibilityFrameInParentSpace(frame)
        e.setAccessibilityValue(value)
        e.onPress = nil; e.onIncrement = nil; e.onDecrement = nil
        if top { axOrder.append(e) }
        return e
    }
    private func send(_ h: Hit) -> () -> Void { { [weak self] in self?.onAction?(h) } }

    // Drawing
    override func draw(_ dirtyRect: NSRect) {
        hits.removeAll()
        axOrder.removeAll()
        let s = snap, W = bounds.width, pad: CGFloat = 22, resH = PanelView.reservoirH

        Tone.ground.setFill()
        bounds.fill()

        if let f = s.figure {
            figureText(f, size: 64).draw(at: NSPoint(x: pad - 3, y: 18))
        } else {
            drawText("Empty", Fonts.inter(64, 300), Tone.ink, x: pad - 3, y: 18)
        }
        drawText(s.line1, Fonts.inter(15, 500), Tone.ink, x: pad, y: 98)
        let detailAttrs: [NSAttributedString.Key: Any] = [.font: Fonts.inter(12.5), .foregroundColor: Tone.dim]
        let detailRect = (s.line2 as NSString).boundingRect(with: NSSize(width: W - pad * 2, height: 40), options: [.usesLineFragmentOrigin],
                                                            attributes: detailAttrs)
        (s.line2 as NSString).draw(with: NSRect(x: pad, y: 120, width: W - pad * 2, height: 40), options: [.usesLineFragmentOrigin],
                                   attributes: detailAttrs)
        // Tonight's oil: the one yellow line, 14pt under the text it belongs to
        let gauge = NSRect(x: pad, y: 120 + ceil(detailRect.height) + 14, width: W - pad * 2, height: 4)
        Tone.track.setFill()
        NSBezierPath(roundedRect: gauge, xRadius: 2, yRadius: 2).fill()
        if s.oilLeft > 0 {
            Tone.oil.setFill()
            NSBezierPath(roundedRect: NSRect(x: gauge.minX, y: gauge.minY, width: max(4, gauge.width * CGFloat(s.oilLeft)), height: 4),
                         xRadius: 2, yRadius: 2).fill()
        }
        _ = ax("tonight", .staticText, s.summary, NSRect(x: 0, y: 0, width: W, height: resH))

        // The last seven nights: each column filled to the oil that night had left
        drawText("Last seven nights", Fonts.inter(13, 500), Tone.ink, x: pad, y: resH + 20)
        drawText(s.hasHistory ? "\(duration(s.weekTotal)) burned" : "Nothing burned yet",
                 Fonts.inter(12, tabular: true), Tone.dim, x: W - pad, y: resH + 21, align: .right)
        let colW = (W - pad * 2) / 7, colTop = resH + 48, colH: CGFloat = 46
        var spoken: [String] = []
        for (i, n) in s.week.enumerated() {
            let cx = pad + colW * (CGFloat(i) + 0.5)
            let col = NSRect(x: cx - 4, y: colTop, width: 8, height: colH)
            let dry = n.tracked && n.seconds >= s.tank
            if n.tracked {
                Tone.track.setFill()
                NSBezierPath(roundedRect: col, xRadius: 4, yRadius: 4).fill()
                let h = (colH * CGFloat(max(0, 1 - n.seconds / s.tank))).rounded()
                if h > 0 {
                    Tone.oil.setFill()
                    NSBezierPath(roundedRect: NSRect(x: col.minX, y: col.maxY - h, width: col.width, height: h),
                                 xRadius: min(4, h / 2), yRadius: min(4, h / 2)).fill()   // true level, no minimum
                }
            } else {
                let frame = NSBezierPath(roundedRect: col.insetBy(dx: 0.5, dy: 0.5), xRadius: 3.5, yRadius: 3.5)
                frame.setLineDash([2, 2.5], count: 2, phase: 0)
                Tone.outline.setStroke()
                frame.stroke()
            }
            drawText(n.label, Fonts.inter(11, n.isTonight ? 600 : 400), n.isTonight ? Tone.ink : Tone.dim,
                     x: cx - colW / 2, y: colTop + colH + 8, align: .center, width: colW)
            if n.tracked {
                drawText(dry ? "dry" : compactDuration(s.tank - n.seconds), Fonts.inter(10.5, dry ? 600 : 400, tabular: true),
                         dry ? Tone.ink : Tone.dim, x: cx - colW / 2, y: colTop + colH + 23, align: .center, width: colW)
            }
            let name = n.isTonight ? "Tonight" : n.label
            spoken.append(!n.tracked ? "\(name), not measured"
                          : dry ? "\(name), ran dry"
                          : "\(name), \(spokenDuration(s.tank - n.seconds)) of oil left")
        }
        _ = ax("week", .staticText, "Last seven nights, oil left each night. " + spoken.joined(separator: ". "),
               NSRect(x: 0, y: resH, width: W, height: 130))

        hairline(at: resH + 136)

        // Settings
        let rowFont = Fonts.inter(13.5)
        var mid = resH + 158
        drawText("Bedtime", rowFont, Tone.ink, x: pad, y: mid - 8.5)
        let idx = bedtimeOptions.firstIndex(of: s.bedtime) ?? 4
        let later = NSRect(x: W - pad - 24, y: mid - 12, width: 24, height: 24)
        let timeW: CGFloat = 88
        let earlier = NSRect(x: later.minX - timeW - 24, y: mid - 12, width: 24, height: 24)
        stepButton(earlier, .bedEarlier, pointsLeft: true, enabled: idx > 0)
        stepButton(later, .bedLater, pointsLeft: false, enabled: idx < bedtimeOptions.count - 1)
        drawText(clockString(s.bedtime), Fonts.inter(13.5, 500, tabular: true), Tone.ink, x: earlier.maxX, y: mid - 8.5, align: .center, width: timeW)
        stopRects[.bedtime] = NSRect(x: earlier.minX, y: earlier.minY, width: later.maxX - earlier.minX, height: 24)
        let stepper = ax("bedtime", .incrementor, "Bedtime", stopRects[.bedtime]!, value: clockString(s.bedtime))
        if idx < bedtimeOptions.count - 1 { stepper.onIncrement = send(.bedLater) }
        if idx > 0 { stepper.onDecrement = send(.bedEarlier) }

        mid += 36
        drawText("Lamp holds", rowFont, Tone.ink, x: pad, y: mid - 8.5)
        let segW: CGFloat = 42, segH: CGFloat = 26
        let box = NSRect(x: W - pad - segW * CGFloat(tankOptions.count), y: mid - segH / 2,
                         width: segW * CGFloat(tankOptions.count), height: segH)
        let boxPath = NSBezierPath(roundedRect: box.insetBy(dx: 0.6, dy: 0.6), xRadius: 6, yRadius: 6)
        NSGraphicsContext.saveGraphicsState()
        boxPath.addClip()
        for (i, m) in tankOptions.enumerated() {
            let r = NSRect(x: box.minX + segW * CGFloat(i), y: box.minY, width: segW, height: segH)
            if Double(m * 60) == s.tank { Tone.ink.setFill(); r.fill() }
            else if hover == .tank(m) { Tone.raised.setFill(); r.fill() }
        }
        NSGraphicsContext.restoreGraphicsState()
        Tone.outline.setFill()
        for i in 1..<tankOptions.count { NSRect(x: box.minX + segW * CGFloat(i) - 0.5, y: box.minY, width: 1, height: segH).fill() }
        boxPath.lineWidth = 1
        Tone.outline.setStroke()
        boxPath.stroke()
        let group = ax("lamp", .radioGroup, "Lamp holds", box)
        var radios: [AXItem] = []
        for (i, m) in tankOptions.enumerated() {
            let r = NSRect(x: box.minX + segW * CGFloat(i), y: box.minY, width: segW, height: segH)
            let on = Double(m * 60) == s.tank
            drawText(m < 60 ? "\(m)m" : "\(m / 60)h", Fonts.inter(12.5, 500, tabular: true), on ? Tone.ground : Tone.ink,
                     x: r.minX, y: mid - 7.5, align: .center, width: segW)
            hits.append((r, .tank(m)))
            let radio = ax("tank\(m)", .radioButton, spokenDuration(Double(m * 60)), r, value: on ? 1 : 0, parent: group, top: false)
            radio.onPress = send(.tank(m))
            radios.append(radio)
        }
        group.setAccessibilityChildren(radios)
        stopRects[.lamp] = box

        mid += 36
        drawText("Open at login", rowFont, Tone.ink, x: pad, y: mid - 8.5)
        let track = NSRect(x: W - pad - 40, y: mid - 11, width: 40, height: 22)
        let trackPath = NSBezierPath(roundedRect: track.insetBy(dx: 0.6, dy: 0.6), xRadius: 10.4, yRadius: 10.4)
        if loginOn { Tone.ink.setFill(); trackPath.fill() }
        else if hover == .login { Tone.raised.setFill(); trackPath.fill() }
        trackPath.lineWidth = 1.2
        (loginOn ? Tone.ink : Tone.outline).setStroke()
        trackPath.stroke()
        (loginOn ? Tone.ground : Tone.dim).setFill()
        NSBezierPath(ovalIn: NSRect(x: loginOn ? track.maxX - 19 : track.minX + 3, y: track.minY + 3, width: 16, height: 16)).fill()
        hits.append((NSRect(x: pad - 6, y: mid - 15, width: W - pad * 2 + 12, height: 30), .login))
        stopRects[.login] = track
        let toggle = ax("login", .checkBox, "Open at login", track, value: loginOn ? 1 : 0)
        toggle.setAccessibilitySubrole(.switch)
        toggle.onPress = send(.login)

        hairline(at: mid + 22)

        let q = NSRect(x: pad - 8, y: mid + 27, width: W - pad * 2 + 16, height: 30)
        if hover == .quit {
            Tone.raised.setFill()
            NSBezierPath(roundedRect: q, xRadius: 6, yRadius: 6).fill()
        }
        drawText("Quit Midnight Oil", rowFont, Tone.ink, x: pad, y: q.midY - 8.5)
        drawText("⌘Q", Fonts.inter(12), Tone.dim, x: W - pad, y: q.midY - 8, align: .right)
        hits.append((q, .quit))
        stopRects[.quit] = q
        ax("quit", .button, "Quit Midnight Oil", q).onPress = send(.quit)

        // Keyboard focus ring, kept clear of the control's own outline
        if showFocus, let f = focus, let r = stopRects[f] {
            let gap: CGFloat = f == .quit ? 0 : 4
            let ringRect = r.insetBy(dx: -gap, dy: -gap)
            let radius: CGFloat = f == .quit ? 6 : (f == .lamp ? 10 : ringRect.height / 2)
            let ring = NSBezierPath(roundedRect: ringRect, xRadius: radius, yRadius: radius)
            ring.lineWidth = 1.5
            Tone.ink.setStroke()
            ring.stroke()
        }
    }

    private func hairline(at y: CGFloat) {
        Tone.line.setFill()
        NSRect(x: 22, y: y, width: bounds.width - 44, height: 1).fill()
    }

    private func stepButton(_ r: NSRect, _ h: Hit, pointsLeft: Bool, enabled: Bool) {
        let circle = NSBezierPath(ovalIn: r.insetBy(dx: 0.6, dy: 0.6))
        if enabled && hover == h { Tone.raised.setFill(); circle.fill() }
        circle.lineWidth = 1
        (enabled ? Tone.outline : Tone.off).setStroke()
        circle.stroke()
        let dx: CGFloat = pointsLeft ? 2.2 : -2.2
        let chev = NSBezierPath()
        chev.move(to: NSPoint(x: r.midX + dx, y: r.midY - 4.5))
        chev.line(to: NSPoint(x: r.midX - dx, y: r.midY))
        chev.line(to: NSPoint(x: r.midX + dx, y: r.midY + 4.5))
        chev.lineWidth = 1.5
        chev.lineCapStyle = .round
        chev.lineJoinStyle = .round
        (enabled ? Tone.ink : Tone.off).setStroke()
        chev.stroke()
        if enabled { hits.append((r, h)) }
    }
}

final class LanternWindow: NSPanel {
    init(view: NSView) {
        super.init(contentRect: view.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        level = .popUpMenu
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        let box = NSView(frame: view.frame)
        box.wantsLayer = true
        box.layer?.cornerRadius = 12
        box.layer?.cornerCurve = .continuous
        box.layer?.masksToBounds = true
        box.layer?.borderWidth = 1
        box.layer?.borderColor = Tone.line.cgColor
        box.addSubview(view)
        contentView = box
    }
    override var canBecomeKey: Bool { true }
}

// MARK: - App

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var panel: PanelView!
    var window: LanternWindow!
    var burning = false
    var lastTick = Date()
    var lastHidden = Date.distantPast
    var timer: Timer?
    var outsideClicks: Any?
    var appearanceWatch: NSKeyValueObservation?

    func applicationDidFinishLaunching(_ note: Notification) {
        let firstLaunch = Store.isFirstLaunch
        _ = Store.firstSeen
        panel = PanelView(snap: .now(burning: false))
        panel.onAction = { [weak self] h in self?.handle(h) }
        panel.onClose = { [weak self] in self?.hidePanel() }
        window = LanternWindow(view: panel)

        if let b = item.button {
            b.target = self
            b.action = #selector(togglePanel)
            b.imagePosition = .imageLeft
            appearanceWatch = b.observe(\.effectiveAppearance) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
        NotificationCenter.default.addObserver(self, selector: #selector(hidePanel),
                                               name: NSWindow.didResignKeyNotification, object: window)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(hidePanel),
                                                          name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)

        let t = Timer(timeInterval: 15, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
        tick()
        // A menu bar app has no window, so on first launch show where it lives and what it does.
        if firstLaunch { perform(#selector(togglePanel), with: nil, afterDelay: 0.6) }
    }

    @objc func tick() {
        let now = Date()
        let dt = min(now.timeIntervalSince(lastTick), 30)   // don't count time the Mac was asleep
        lastTick = now
        burning = Clock.isLate(now) && idleSeconds() < Store.idleLimit
        if burning && dt > 0 {
            var n = Store.nights
            n[Clock.key(Clock.nightStart(now)), default: 0] += dt
            let cutoff = Clock.key(Clock.cal.date(byAdding: .day, value: -35, to: now)!)
            Store.nights = n.filter { $0.key >= cutoff }
        }
        refresh()
    }

    func refresh() {
        let s = Snapshot.now(burning: burning)
        panel.snap = s
        panel.needsDisplay = true
        guard let b = item.button else { return }
        let dark = b.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        b.image = menuBarIcon(oil: s.oilLeft, lit: s.lit, dark: dark)
        if s.lit {
            b.attributedTitle = NSAttributedString(string: " " + duration(s.tank - s.tonight) + " left",
                attributes: [.font: Fonts.inter(12.5, 500, tabular: true)])
        } else {
            b.title = ""
        }
        b.toolTip = s.summary
        b.setAccessibilityLabel("Midnight Oil")
        b.setAccessibilityValue(s.summary)
    }

    // Panel

    @objc func togglePanel() {
        if window.isVisible { hidePanel(); return }
        // Clicking the icon to close also resigns the panel's key status first; don't reopen on that same click.
        if Date().timeIntervalSince(lastHidden) < 0.3 { return }
        showPanel()
    }

    func showPanel() {
        guard let b = item.button, let bw = b.window else { return }
        panel.loginOn = SMAppService.mainApp.status == .enabled
        panel.resetFocus()
        tick()
        let r = bw.convertToScreen(b.convert(b.bounds, to: nil))
        let size = window.frame.size
        var x = r.midX - size.width / 2
        if let vf = (bw.screen ?? NSScreen.main)?.visibleFrame {
            x = min(max(x, vf.minX + 8), vf.maxX - size.width - 8)
        }
        window.setFrameOrigin(NSPoint(x: x, y: r.minY - size.height - 6))
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(panel)
        window.display()
        window.invalidateShadow()
        perform(#selector(highlightButton), with: nil, afterDelay: 0)
        outsideClicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.hidePanel() }
        }
    }

    @objc func highlightButton() { item.button?.highlight(true) }

    @objc func hidePanel() {
        guard window.isVisible else { return }
        window.orderOut(nil)
        lastHidden = Date()
        item.button?.highlight(false)
        if let m = outsideClicks { NSEvent.removeMonitor(m); outsideClicks = nil }
    }

    func handle(_ h: Hit) {
        switch h {
        case .bedEarlier, .bedLater:
            let i = bedtimeOptions.firstIndex(of: Store.bedtime) ?? 4
            Store.bedtime = bedtimeOptions[h == .bedEarlier ? max(0, i - 1) : min(bedtimeOptions.count - 1, i + 1)]
        case .tank(let m): Store.tank = Double(m * 60)
        case .login: toggleLogin()
        case .quit: NSApp.terminate(nil)
        }
        refresh()
    }

    func toggleLogin() {
        let svc = SMAppService.mainApp
        if svc.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
            panel.loginOn = false
            return
        }
        do {
            if svc.status == .enabled { try svc.unregister() } else { try svc.register() }
            if svc.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        } catch {
            hidePanel()
            NSApp.activate(ignoringOtherApps: true)
            let a = NSAlert()
            a.messageText = "Couldn’t change Open at Login"
            a.informativeText = error.localizedDescription + "\n\nMove Midnight Oil to your Applications folder and try again."
            a.runModal()
        }
        panel.loginOn = svc.status == .enabled
    }
}

// MARK: - Offscreen renders: --preview <dir> for design checks, --iconset <dir> for the app icon

@MainActor
enum Render {
    static func bitmap(_ w: CGFloat, _ h: CGFloat, scale: CGFloat = 2) -> NSBitmapImageRep {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(w * scale), pixelsHigh: Int(h * scale),
                                   bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = NSSize(width: w, height: h)
        return rep
    }

    static func drawing(into rep: NSBitmapImageRep, _ body: () -> Void) {
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        NSColor.clear.set()
        NSRect(origin: .zero, size: rep.size).fill(using: .copy)
        body()
        NSGraphicsContext.restoreGraphicsState()
    }

    static func iconset(to dir: String) {
        let url = URL(fileURLWithPath: dir)
        try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        for (name, px) in [("16x16", 16), ("16x16@2x", 32), ("32x32", 32), ("32x32@2x", 64), ("128x128", 128),
                           ("128x128@2x", 256), ("256x256", 256), ("256x256@2x", 512), ("512x512", 512), ("512x512@2x", 1024)] {
            let rep = bitmap(CGFloat(px), CGFloat(px), scale: 1)
            drawing(into: rep) { drawAppIcon(size: CGFloat(px)) }
            try! rep.representation(using: .png, properties: [:])!.write(to: url.appendingPathComponent("icon_\(name).png"))
        }
    }

    static func preview(to dir: String) {
        let labels = ["Sat", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri"]
        func week(_ secs: [Double], trackedFrom: Int = 0) -> [Night] {
            (0..<7).map { Night(label: labels[$0], seconds: secs[$0], isTonight: $0 == 6, tracked: $0 >= trackedFrom) }
        }
        let burning = Snapshot(late: true, burning: true, tonight: 2820, tank: 7200, bedtime: 23 * 60, lastNight: 1500,
                               hasHistory: true, week: week([2700, 0, 600, 5400, 8100, 1500, 2820]))
        var empty = burning
        empty.tonight = 8100
        empty.week = week([2700, 0, 600, 5400, 8100, 1500, 8100])
        var day = burning
        day.late = false; day.burning = false; day.tonight = 0
        day.week = week([2700, 0, 600, 5400, 8100, 1500, 0])
        let firstRun = Snapshot(late: false, burning: false, tonight: 0, tank: 7200, bedtime: 23 * 60, lastNight: 0,
                                hasHistory: false, week: week([0, 0, 0, 0, 0, 0, 0], trackedFrom: 6))
        var controls = burning   // keyboard focus, hover, login on, earliest bedtime
        controls.bedtime = 21 * 60
        let states = [burning, empty, day, firstRun, controls]

        let pw = PanelView.size.width, ph = PanelView.size.height, gap: CGFloat = 16, stripH: CGFloat = 26, zoomH: CGFloat = 120
        let W = pw * CGFloat(states.count) + gap * CGFloat(states.count + 1), H = gap + (stripH + 4) * 2 + 4 + ph + gap + zoomH + gap
        let canvas = bitmap(W, H)
        drawing(into: canvas) {
            NSColor(white: 0.42, alpha: 1).setFill()
            NSRect(x: 0, y: 0, width: W, height: H).fill()
            for (col, snap) in states.enumerated() {
                let x = gap + CGFloat(col) * (pw + gap)
                var top = H - gap
                for dark in [false, true] {   // menu bars, light and dark
                    let bar = NSRect(x: x, y: top - stripH, width: pw, height: stripH)
                    (dark ? NSColor(white: 0.13, alpha: 1) : NSColor(white: 0.94, alpha: 1)).setFill()
                    bar.fill()
                    drawLantern(in: NSRect(x: bar.maxX - 112, y: bar.minY + 3, width: 18, height: 20),
                                oil: snap.oilLeft, lit: snap.lit, palette: .menuBar(dark: dark))
                    if snap.lit {
                        (duration(snap.tank - snap.tonight) + " left" as NSString).draw(at: NSPoint(x: bar.maxX - 90, y: bar.minY + 5), withAttributes: [
                            .font: Fonts.inter(12.5, 500, tabular: true), .foregroundColor: dark ? NSColor.white : .black])
                    }
                    top -= stripH + 4
                }
                let v = PanelView(snap: snap)
                if col == 4 { v.loginOn = true; v.focus = .lamp; v.showFocus = true; v.hover = .bedLater }
                let rep = bitmap(pw, ph)
                v.cacheDisplay(in: v.bounds, to: rep)
                let pr = NSRect(x: x, y: top - 4 - ph, width: pw, height: ph)
                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(roundedRect: pr, xRadius: 12, yRadius: 12).addClip()
                rep.draw(in: pr)
                NSGraphicsContext.restoreGraphicsState()
            }
            var zx = gap   // menu bar icons at 4x, then the app icon
            for dark in [false, true] {
                let bg = NSRect(x: zx, y: gap, width: 3 * 84 + 4 * 14, height: zoomH)
                (dark ? NSColor(white: 0.13, alpha: 1) : NSColor(white: 0.94, alpha: 1)).setFill()
                bg.fill()
                for (i, snap) in [burning, empty, day].enumerated() {
                    drawLantern(in: NSRect(x: bg.minX + 14 + CGFloat(i) * (84 + 14), y: gap + 10, width: 84, height: 100),
                                oil: snap.oilLeft, lit: snap.lit, palette: .menuBar(dark: dark))
                }
                zx += bg.width + gap
            }
            NSGraphicsContext.saveGraphicsState()
            let t = NSAffineTransform()
            t.translateX(by: zx, yBy: gap)
            t.concat()
            drawAppIcon(size: zoomH)
            NSGraphicsContext.restoreGraphicsState()
        }
        let out = URL(fileURLWithPath: dir).appendingPathComponent("preview.png")
        try! canvas.representation(using: .png, properties: [:])!.write(to: out)
        print("Wrote \(out.path)")
    }
}

// MARK: - Entry point

Fonts.register()
let args = CommandLine.arguments
if let i = args.firstIndex(of: "--preview"), i + 1 < args.count {
    MainActor.assumeIsolated { Render.preview(to: args[i + 1]) }
    exit(0)
}
if let i = args.firstIndex(of: "--iconset"), i + 1 < args.count {
    MainActor.assumeIsolated { Render.iconset(to: args[i + 1]) }
    exit(0)
}

let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
