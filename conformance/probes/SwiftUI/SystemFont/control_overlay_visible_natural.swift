// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                let insets = proxy.safeAreaInsets
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                    Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)
                ]])
            }
        }
    }
}

private struct MaximumWidth: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var measuredMaximum: CGFloat = 0
    var appliedMaximum: CGFloat?
}

private struct Controls: View {
    let journal: Journal
    let opacity: Double
    let usePreference: Bool
    @State private var maximum: CGFloat = 0

    private func label(_ title: String, name: String) -> some View {
        Text(verbatim: title)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: MaximumWidth.self, value: proxy.size.width)
                }
            }
            .measured(name)
    }

    var body: some View {
        let limit = usePreference && maximum > 0 ? maximum : nil
        journal.appliedMaximum = limit
        return Color.red.frame(width: 320, height: 520).measured("base")
            .overlay(
                VStack(alignment: .trailing, spacing: 8) {
                    Group {
                        Toggle(isOn: .constant(false)) {
                            label("Display options", name: "firstLabel")
                        }.measured("firstToggle")
                        Toggle(isOn: .constant(true)) {
                            label("Alternate appearance", name: "secondLabel")
                        }.measured("secondToggle")
                        Toggle(isOn: .constant(false)) {
                            label("Use defaults", name: "thirdLabel")
                        }.measured("thirdToggle")
                        Picker("Mode", selection: .constant(1)) {
                            Text("One").tag(0)
                            Text("Two").tag(1)
                        }.pickerStyle(.segmented).measured("picker")
                        Slider(value: .constant(Double(0.25)), in: 0...1).measured("slider")
                    }
                    .frame(maxWidth: limit)
                    .padding(8)
                    .opacity(opacity)
                }
                .measured("stack"), alignment: .bottomTrailing
            )
            .onPreferenceChange(MaximumWidth.self) { width in
                journal.measuredMaximum = width
                if width > maximum { maximum = width }
            }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_control_overlay_visible_natural(_ r: Recorder) {
    let journal = Journal()
    let root = Controls(journal: journal, opacity: 1, usePreference: false)
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    r.record("frames", journal.frames, as: .geometry)
    r.record("measuredMaximum", [Double(journal.measuredMaximum)], as: .geometry)
    let appliedWidths = journal.appliedMaximum.map { [Double($0)] } ?? []
    r.record("appliedMaximum", appliedWidths, as: appliedWidths.isEmpty ? .value : .geometry)
    r.snapshotCurrent("hierarchy", host.view)
}
