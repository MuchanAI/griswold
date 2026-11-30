import AppKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject var settings: Settings
    @State private var tab: Int

    init(settings: Settings, initialTab: Int = 0) {
        self.settings = settings
        _tab = State(initialValue: initialTab)
    }

    var body: some View {
        TabView(selection: $tab) {
            SnowSettings(settings: settings)
                .tabItem { Label("下雪", systemImage: "snowflake") }
                .tag(0)
            LightSettings(settings: settings)
                .tabItem { Label("彩灯", systemImage: "lightbulb.max") }
                .tag(1)
            SurpriseSettings(settings: settings)
                .tabItem { Label("惊喜", systemImage: "gift") }
                .tag(2)
            GeneralSettings(settings: settings)
                .tabItem { Label("通用", systemImage: "gearshape") }
                .tag(3)
            AboutView()
                .tabItem { Label("关于", systemImage: "info.circle") }
                .tag(4)
        }
        .frame(width: 540, height: 560)
    }
}

/// A slider with a title and words at each end.
private struct RangeRow: View {
    var title: String
    @Binding var value: Double
    var range: ClosedRange<Double>
    var low: String
    var high: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
            Slider(value: $value, in: range) {
                Text(title)
            } minimumValueLabel: {
                Text(low).font(.caption).foregroundStyle(.secondary)
            } maximumValueLabel: {
                Text(high).font(.caption).foregroundStyle(.secondary)
            }
            .labelsHidden()
        }
    }
}

private struct SnowSettings: View {
    @ObservedObject var settings: Settings

    var body: some View {
        Form {
            Section {
                Toggle("开始下雪", isOn: $settings.config.snowEnabled)
            }
            Section("降雪量") {
                RangeRow(title: "雪量", value: $settings.config.snowIntensity, range: 0.03...1,
                         low: "毛毛雪", high: "暴风雪")
                RangeRow(title: "雪花大小", value: $settings.config.flakeSize, range: 0.6...1.6,
                         low: "细小", high: "肥大")
                RangeRow(title: "风力", value: $settings.config.wind, range: 0...1,
                         low: "无风", high: "阵风")
            }
            .disabled(!settings.config.snowEnabled)
            Section {
                Picker("窗口积雪", selection: $settings.config.accumulation) {
                    ForEach(Accumulation.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                Toggle("地面会积雪", isOn: $settings.config.groundSnow)
                    .disabled(settings.config.accumulation == .off)
            } header: {
                Text("积雪")
            } footer: {
                Text("雪会堆在窗口顶部。拖动窗口，雪就滑落；关掉窗口，雪就掉下去。")
            }
            .disabled(!settings.config.snowEnabled)
            Section {
                Picker("降雪位置", selection: $settings.config.snowLayering) {
                    ForEach(SnowLayering.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                Text(SnowSettings.layeringNote(settings.config.snowLayering))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Toggle("雪花绕着鼠标打转", isOn: $settings.config.cursorPlay)
            } header: {
                Text("窗口")
            } footer: {
                Text("Griswold 只读取窗口的位置，从不读取窗口里的内容，无需任何权限。")
            }
            .disabled(!settings.config.snowEnabled)
        }
        .formStyle(.grouped)
    }
}

extension SnowSettings {
    static func layeringNote(_ layering: SnowLayering) -> String {
        switch layering {
        case .front: return "所有雪都落在窗口前面。"
        case .mixed: return "近处的雪落在窗口前面，远处的雪落在后面。"
        case .behind: return "雪不会穿过窗口，只落在窗口后面、堆在顶部。"
        }
    }
}

private struct LightSettings: View {
    @ObservedObject var settings: Settings

    private var customColor: Binding<Color> {
        Binding(
            get: {
                let c = Palettes.color(hex: settings.config.customColorHex) ?? SIMD3(1, 0.27, 0.23)
                return Color(red: Double(c.x), green: Double(c.y), blue: Double(c.z))
            },
            set: { color in
                guard let rgb = NSColor(color).usingColorSpace(.sRGB) else { return }
                settings.config.customColorHex = String(
                    format: "%02X%02X%02X",
                    Int((rgb.redComponent * 255).rounded()),
                    Int((rgb.greenComponent * 255).rounded()),
                    Int((rgb.blueComponent * 255).rounded())
                )
            }
        )
    }

    var body: some View {
        Form {
            Section {
                Toggle("挂上彩灯", isOn: $settings.config.lightsEnabled)
                BulbStrip(palette: settings.config.palette, customHex: settings.config.customColorHex,
                          lit: settings.config.lightsEnabled)
            }
            Section("灯泡") {
                Picker("样式", selection: $settings.config.bulbStyle) {
                    ForEach(BulbStyle.allCases) { Text($0.title).tag($0) }
                }
                Picker("颜色", selection: $settings.config.palette) {
                    ForEach(LightPalette.allCases) { Text($0.title).tag($0) }
                }
                if settings.config.palette == .custom {
                    ColorPicker("自定义颜色", selection: customColor, supportsOpacity: false)
                }
                RangeRow(title: "大小", value: $settings.config.bulbScale, range: 0.7...1.6, low: "小", high: "大")
                RangeRow(title: "间距", value: $settings.config.spacing, range: 0.6...1.8, low: "紧密", high: "稀疏")
            }
            .disabled(!settings.config.lightsEnabled)
            Section("动画") {
                Picker("闪烁方式", selection: $settings.config.pattern) {
                    ForEach(LightPattern.allCases) { Text($0.title).tag($0) }
                }
                RangeRow(title: "速度", value: $settings.config.lightSpeed, range: 0...1, low: "慢", high: "快")
                RangeRow(title: "亮度", value: $settings.config.brightness, range: 0.3...1, low: "暗", high: "亮")
                RangeRow(title: "光晕", value: $settings.config.glow, range: 0...1, low: "无", high: "很强")
            }
            .disabled(!settings.config.lightsEnabled)
            Section("位置") {
                LabeledContent("边缘") {
                    HStack(spacing: 6) {
                        Toggle("上", isOn: $settings.config.edgeTop)
                        Toggle("左", isOn: $settings.config.edgeLeft)
                        Toggle("右", isOn: $settings.config.edgeRight)
                        Toggle("下", isOn: $settings.config.edgeBottom)
                    }
                    .toggleStyle(.button)
                }
                Toggle("挂在菜单栏下方", isOn: $settings.config.belowMenuBar)
                    .disabled(!settings.config.edgeTop)
            }
            .disabled(!settings.config.lightsEnabled)
        }
        .formStyle(.grouped)
    }
}

private struct SurpriseSettings: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject var settings: Settings

    private func enabled(_ kind: SurpriseKind) -> Binding<Bool> {
        Binding(
            get: { settings.config.isSurpriseEnabled(kind) },
            set: { settings.config.setSurprise(kind, enabled: $0) }
        )
    }

    var body: some View {
        Form {
            Section {
                Picker("惊喜频率", selection: $settings.config.surpriseFrequency) {
                    ForEach(SurpriseFrequency.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
            } footer: {
                Text("时不时就会发生点什么。平安夜和圣诞节那两天会更频繁。")
            }
            Section("可能发生的惊喜") {
                ForEach(SurpriseKind.allCases) { kind in
                    HStack {
                        Toggle(isOn: enabled(kind)) {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(kind.title)
                                if let note = SurpriseSettings.note(for: kind) {
                                    Text(note).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        Spacer()
                        Button("播放") { model.surprise(kind) }
                            .controlSize(.small)
                            .accessibilityLabel("Play \(kind.title)")
                    }
                }
            }
            Section("声音") {
                Toggle("播放音效", isOn: $settings.config.soundEnabled)
                if settings.config.soundEnabled {
                    RangeRow(title: "音量", value: $settings.config.volume, range: 0.05...1, low: "轻", high: "响")
                }
            }
        }
        .formStyle(.grouped)
    }

    static func note(for kind: SurpriseKind) -> String? {
        switch kind {
        case .griswold: return "灯先灭掉，再全力亮回来。"
        case .squirrel: return "沿着窗口顶部跑过去。"
        case .sled: return "三趟，一趟比一趟快得离谱。"
        case .frost: return "从屏幕边缘悄悄蔓延，用鼠标擦掉它。"
        case .gust: return "需要下雪才有效。"
        case .fireworks: return "只在跨年夜和元旦自动出现。"
        case .santa: return "飞过所有显示器。"
        default: return nil
        }
    }
}

private struct GeneralSettings: View {
    @EnvironmentObject var model: AppModel
    @ObservedObject var settings: Settings

    var body: some View {
        Form {
            Section {
                Toggle("开机自动启动 Griswold", isOn: Binding(
                    get: { model.launchAtLogin },
                    set: { model.setLaunchAtLogin($0) }
                ))
                if let error = model.loginError {
                    Text(error).font(.caption).foregroundStyle(.red)
                }
            }
            Section {
                Picker("帧率", selection: $settings.config.frameRate) {
                    ForEach(FrameRateMode.allCases) { Text($0.title).tag($0) }
                }
                Toggle("在全屏应用上层显示", isOn: $settings.config.showOverFullscreen)
                Toggle("仅主显示器", isOn: $settings.config.mainDisplayOnly)
            } header: {
                Text("性能")
            } footer: {
                Text("自动模式：插电时 60 帧，用电池或低电量模式时 30 帧。显示器休眠、锁屏或无变化时，Griswold 会停止绘制。")
            }
            Section("预设方案") {
                ForEach(Preset.all) { preset in
                    HStack {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(preset.title)
                            Text(preset.blurb).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("使用") { settings.apply(preset) }
                            .controlSize(.small)
                            .accessibilityLabel("Use \(preset.title)")
                    }
                }
            }
            Section("更新") {
                Toggle("自动检查更新", isOn: $settings.config.checkForUpdates)
                HStack {
                    Button("立即检查") { model.checkForUpdates(userInitiated: true) }
                    if let status = model.updateStatus {
                        Text(status).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if model.update != nil {
                        Button("下载") { model.openDownloadPage() }
                    }
                }
            }
            Section {
                Button("恢复全部默认设置") { settings.resetToDefaults() }
            }
        }
        .formStyle(.grouped)
    }
}

private struct AboutView: View {
    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 112, height: 112)
                .accessibilityHidden(true)
            Text("Griswold")
                .font(.system(size: 30, weight: .bold, design: .rounded))
            Text("版本 \(UpdateChecker.currentVersion)")
                .foregroundStyle(.secondary)
            Text("给你的 Mac 带来雪、彩灯和偶尔路过的雪橇。\n免费，无账号、无追踪、无需权限。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Link("chonkbase.net/griswold", destination: UpdateChecker.homepage)
            Spacer()
            Text("插线板接得太多做出来的。中文版由 Muse 翻译。")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
