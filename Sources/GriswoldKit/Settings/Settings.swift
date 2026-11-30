import Combine
import Foundation

public enum BulbStyle: String, Codable, CaseIterable, Identifiable {
    case c9, mini, globe, icicle, star
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .c9: return "C9 经典款"
        case .mini: return "迷你"
        case .globe: return "圆球"
        case .icicle: return "冰柱"
        case .star: return "星星"
        }
    }
}

public enum LightPalette: String, Codable, CaseIterable, Identifiable {
    case classic, warmWhite, coolWhite, redGreen, candyCane, icy, gold, retro, pastel, rainbow, custom
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .classic: return "经典彩色"
        case .warmWhite: return "暖白"
        case .coolWhite: return "冷白"
        case .redGreen: return "红绿"
        case .candyCane: return "糖果棒"
        case .icy: return "冰蓝"
        case .gold: return "金色"
        case .retro: return "复古陶瓷"
        case .pastel: return "粉彩"
        case .rainbow: return "彩虹"
        case .custom: return "自定义颜色"
        }
    }
}

public enum LightPattern: String, Codable, CaseIterable, Identifiable {
    case steady, twinkle, chase, wave, breathe, alternate, sparkle, meteor, channelFade, showtime
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .steady: return "常亮"
        case .twinkle: return "闪烁"
        case .chase: return "追逐"
        case .wave: return "波浪"
        case .breathe: return "呼吸"
        case .alternate: return "交替"
        case .sparkle: return "璀璨"
        case .meteor: return "流星"
        case .channelFade: return "通道渐变"
        case .showtime: return "大联欢（全部）"
        }
    }
}

public enum Accumulation: String, Codable, CaseIterable, Identifiable {
    case off, dusting, drifts, deep
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .off: return "关闭"
        case .dusting: return "薄薄一层"
        case .drifts: return "积雪"
        case .deep: return "深雪"
        }
    }
    /// Tallest a pile on a window may grow, in points.
    public var maxHeight: Float {
        switch self {
        case .off: return 0
        case .dusting: return 7
        case .drifts: return 15
        case .deep: return 28
        }
    }
}

/// How falling snow relates to your windows.
public enum SnowLayering: String, Codable, CaseIterable, Identifiable {
    case front, mixed, behind
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .front: return "在前面"
        case .mixed: return "前后都有"
        case .behind: return "在后面"
        }
    }
}

public enum SurpriseFrequency: String, Codable, CaseIterable, Identifiable {
    case off, rare, sometimes, often
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .off: return "从不"
        case .rare: return "很少"
        case .sometimes: return "有时"
        case .often: return "经常"
        }
    }
    /// Seconds between surprises, as a range to pick from.
    public var interval: ClosedRange<Double>? {
        switch self {
        case .off: return nil
        case .rare: return 600...1200
        case .sometimes: return 210...480
        case .often: return 60...150
        }
    }
}

public enum FrameRateMode: String, Codable, CaseIterable, Identifiable {
    case auto, smooth, efficient
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .auto: return "自动"
        case .smooth: return "流畅（60 帧）"
        case .efficient: return "省电（30 帧）"
        }
    }
}

public enum SurpriseKind: String, Codable, CaseIterable, Identifiable {
    case santa, squirrel, sled, griswold, frost, shootingStar, gust, presents, aurora, snowman, snowball, fireworks
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .santa: return "圣诞老人的雪橇"
        case .squirrel: return "松鼠"
        case .sled: return "抹了油的雪橇"
        case .frost: return "玻璃上的霜"
        case .shootingStar: return "流星"
        case .gust: return "一阵风"
        case .presents: return "掉落的礼物"
        case .aurora: return "北极光"
        case .griswold: return "Griswold 时刻"
        case .snowman: return "雪人"
        case .snowball: return "雪球"
        case .fireworks: return "烟花"
        }
    }
    public var symbol: String {
        switch self {
        case .santa: return "gift"
        case .squirrel: return "hare"
        case .sled: return "flame"
        case .frost: return "thermometer.snowflake"
        case .shootingStar: return "star"
        case .gust: return "wind"
        case .presents: return "shippingbox"
        case .aurora: return "sparkles"
        case .griswold: return "bolt"
        case .snowman: return "snowflake"
        case .snowball: return "circle.fill"
        case .fireworks: return "fireworks"
        }
    }
}

/// Every user-facing option. Stored as one JSON blob so presets, defaults and
/// future additions stay in a single place.
public struct Config: Codable, Equatable {
    public var enabled = true

    public var snowEnabled = true
    public var snowIntensity: Double = 0.42
    public var flakeSize: Double = 1.0
    public var wind: Double = 0.35
    public var accumulation: Accumulation = .drifts
    public var groundSnow = true
    public var snowLayering: SnowLayering = .mixed
    public var cursorPlay = true

    public var lightsEnabled = true
    public var bulbStyle: BulbStyle = .c9
    public var palette: LightPalette = .classic
    public var customColorHex = "FF453A"
    public var pattern: LightPattern = .twinkle
    public var lightSpeed: Double = 0.5
    public var brightness: Double = 0.85
    public var bulbScale: Double = 1.0
    public var spacing: Double = 1.0
    public var glow: Double = 0.7
    public var edgeTop = true
    public var edgeLeft = true
    public var edgeRight = true
    public var edgeBottom = false
    public var belowMenuBar = true

    public var surpriseFrequency: SurpriseFrequency = .sometimes
    public var disabledSurprises: [String] = []
    public var soundEnabled = false
    public var volume: Double = 0.5

    public var frameRate: FrameRateMode = .auto
    public var showOverFullscreen = false
    public var mainDisplayOnly = false
    public var checkForUpdates = true

    public init() {}

    public func isSurpriseEnabled(_ kind: SurpriseKind) -> Bool {
        !disabledSurprises.contains(kind.rawValue)
    }

    public mutating func setSurprise(_ kind: SurpriseKind, enabled: Bool) {
        disabledSurprises.removeAll { $0 == kind.rawValue }
        if !enabled { disabledSurprises.append(kind.rawValue) }
    }

    /// True when there is anything at all to draw.
    public var hasVisibleEffects: Bool {
        enabled && (snowEnabled || lightsEnabled || surpriseFrequency != .off)
    }
}

public struct Preset: Identifiable {
    public let id: String
    public let title: String
    public let blurb: String
    public let apply: (inout Config) -> Void

    public static let all: [Preset] = [
        Preset(id: "griswold", title: "经典 Griswold", blurb: "大彩灯泡，雪稳稳地落") { c in
            c.snowEnabled = true; c.snowIntensity = 0.42; c.wind = 0.35; c.accumulation = .drifts
            c.lightsEnabled = true; c.bulbStyle = .c9; c.palette = .classic; c.pattern = .twinkle
            c.brightness = 0.9; c.glow = 0.75; c.bulbScale = 1.0; c.spacing = 1.0; c.lightSpeed = 0.5
        },
        Preset(id: "silent", title: "平安夜", blurb: "暖白小灯泡，几片安静的雪花") { c in
            c.snowEnabled = true; c.snowIntensity = 0.18; c.wind = 0.15; c.accumulation = .dusting
            c.lightsEnabled = true; c.bulbStyle = .mini; c.palette = .warmWhite; c.pattern = .breathe
            c.brightness = 0.7; c.glow = 0.6; c.bulbScale = 1.0; c.spacing = 0.8; c.lightSpeed = 0.3
        },
        Preset(id: "wonderland", title: "冬日仙境", blurb: "冰柱彩灯，深深的积雪") { c in
            c.snowEnabled = true; c.snowIntensity = 0.7; c.wind = 0.4; c.accumulation = .deep
            c.lightsEnabled = true; c.bulbStyle = .icicle; c.palette = .icy; c.pattern = .sparkle
            c.brightness = 0.85; c.glow = 0.8; c.bulbScale = 1.0; c.spacing = 1.0; c.lightSpeed = 0.45
        },
        Preset(id: "candy", title: "糖果棒小巷", blurb: "红白圆球灯一路跑") { c in
            c.snowEnabled = true; c.snowIntensity = 0.35; c.wind = 0.3; c.accumulation = .drifts
            c.lightsEnabled = true; c.bulbStyle = .globe; c.palette = .candyCane; c.pattern = .chase
            c.brightness = 0.9; c.glow = 0.7; c.bulbScale = 1.0; c.spacing = 1.0; c.lightSpeed = 0.55
        },
        Preset(id: "retro", title: "复古 ’89", blurb: "陶瓷色一个通道一个通道渐隐") { c in
            c.snowEnabled = true; c.snowIntensity = 0.3; c.wind = 0.25; c.accumulation = .drifts
            c.lightsEnabled = true; c.bulbStyle = .c9; c.palette = .retro; c.pattern = .channelFade
            c.brightness = 0.85; c.glow = 0.65; c.bulbScale = 1.15; c.spacing = 1.15; c.lightSpeed = 0.4
        },
        Preset(id: "blizzard", title: "暴风雪", blurb: "灯全关，其他全开") { c in
            c.snowEnabled = true; c.snowIntensity = 1.0; c.wind = 0.95; c.accumulation = .deep
            c.lightsEnabled = false
        },
        Preset(id: "lights", title: "只有彩灯", blurb: "金色星星，没有风雪") { c in
            c.snowEnabled = false
            c.lightsEnabled = true; c.bulbStyle = .star; c.palette = .gold; c.pattern = .wave
            c.brightness = 0.85; c.glow = 0.7; c.bulbScale = 1.0; c.spacing = 1.0; c.lightSpeed = 0.45
        },
    ]
}

/// Observable wrapper that persists `Config` to UserDefaults.
public final class Settings: ObservableObject {
    public static let shared = Settings()

    private static let storageKey = "config.v1"
    private let defaults: UserDefaults
    private var saveWork: DispatchWorkItem?

    @Published public var config: Config {
        didSet {
            guard config != oldValue else { return }
            scheduleSave()
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        config = Settings.load(from: defaults)
    }

    /// Decodes stored settings on top of the defaults, so options added in a
    /// later version pick up their default instead of failing the whole decode.
    static func load(from defaults: UserDefaults) -> Config {
        guard let stored = defaults.data(forKey: storageKey) else { return Config() }
        return decode(stored) ?? Config()
    }

    static func decode(_ stored: Data) -> Config? {
        guard
            let baseData = try? JSONEncoder().encode(Config()),
            var base = (try? JSONSerialization.jsonObject(with: baseData)) as? [String: Any],
            let overlay = (try? JSONSerialization.jsonObject(with: stored)) as? [String: Any]
        else { return nil }
        for (key, value) in overlay where base[key] != nil {
            base[key] = value
        }
        guard let merged = try? JSONSerialization.data(withJSONObject: base) else { return nil }
        if let config = try? JSONDecoder().decode(Config.self, from: merged) { return config }
        // One bad value (an enum case that no longer exists) should not cost the
        // user every other setting: drop keys one at a time until it decodes.
        for key in overlay.keys {
            var trimmed = base
            if let original = (try? JSONSerialization.jsonObject(with: baseData)) as? [String: Any] {
                trimmed[key] = original[key]
            }
            if let data = try? JSONSerialization.data(withJSONObject: trimmed),
               let config = try? JSONDecoder().decode(Config.self, from: data) {
                return config
            }
        }
        return nil
    }

    private func scheduleSave() {
        saveWork?.cancel()
        let snapshot = config
        let work = DispatchWorkItem { [defaults] in
            if let data = try? JSONEncoder().encode(snapshot) {
                defaults.set(data, forKey: Settings.storageKey)
            }
        }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }

    public func apply(_ preset: Preset) {
        var next = config
        next.enabled = true
        preset.apply(&next)
        config = next
    }

    public func resetToDefaults() {
        config = Config()
    }
}
