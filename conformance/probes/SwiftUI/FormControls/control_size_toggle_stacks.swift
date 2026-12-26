// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var advance: ((ControlSize) -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

private let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small), ("regular", .regular),
                                              ("large", .large), ("extraLarge", .extraLarge)]
private let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, journal: Journal,
                              use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func box(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ frames: [String: CGRect]) {
    let values = frames.mapValues(box)
    if values.isEmpty { r.record(key, values) } else { r.record(key, values, as: .geometry) }
}

// Toggles among neighbors with default spacing at each control size. Widths of texts are left out.
@MainActor
func probe_SwiftUI_FormControls_control_size_toggle_stacks(_ r: Recorder) {
    for (styleName, style) in styles {
        for (sizeName, size) in sizes {
            let journal = Journal()
            let root = VStack(spacing: 30) {
                VStack {
                    Text("Above").measured("text")
                    Toggle(isOn: .constant(true)) { Text("Label").measured("label") }.measured("toggle")
                    Color.red.frame(height: 10).measured("color")
                }
                VStack {
                    Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 10) }.measured("first")
                    Toggle(isOn: .constant(false)) { Color.blue.frame(width: 20, height: 10) }.measured("second")
                }
                HStack {
                    Text("Beside").measured("besideText")
                    Toggle(isOn: .constant(true)) { Color.red.frame(width: 20, height: 10) }.measured("besideToggle")
                }.frame(width: 300).measured("row")
            }.controlSize(size)
            present(root, style: style, journal: journal) { _ in
                let key = styleName + "_" + sizeName
                let f = journal.frames
                guard let text = f["text"], let label = f["label"], let toggle = f["toggle"], let color = f["color"],
                      let first = f["first"], let second = f["second"], let besideText = f["besideText"],
                      let besideToggle = f["besideToggle"], let row = f["row"] else {
                    r.record(key + "Missing", true)
                    return
                }
                r.record(key + "Texts", [[Double(text.minY), Double(text.height)],
                                         [Double(label.minY), Double(label.height)],
                                         [Double(besideText.minY), Double(besideText.height)]], as: .geometry)
                r.record(key + "Column", [box(toggle), box(color), box(first), box(second), box(row)], as: .geometry)
                r.record(key + "Row", [Double(besideText.minX - row.minX),
                                       Double(besideToggle.minX - besideText.maxX),
                                       Double(besideToggle.width + besideText.width),
                                       Double(besideToggle.minY), Double(besideToggle.height)], as: .geometry)
            }
        }
    }
}
